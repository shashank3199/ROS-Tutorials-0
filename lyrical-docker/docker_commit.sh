#!/usr/bin/env bash
# Pick a running ros2-lyrical container and commit it to ros2-lyrical:latest.
# The previous :latest is kept as ros2-lyrical:backup-<timestamp>, and the
# changes (apt commands, deb/pip package diff, filesystem summary) are
# appended to CHANGELOG.md.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

DISTRO=lyrical
REPO=ros2-$DISTRO
IMAGE=$REPO:latest
CHANGELOG=CHANGELOG.md

# Arrow-key menu drawn on stderr: menu "title" item... -> sets CHOICE (index, -1 = quit)
menu() {
    local title=$1; shift
    local -a items=("$@")
    local n=${#items[@]} sel=0 key i
    echo "$title  (↑/↓ move, Enter select, q quit)" >&2
    tput civis >&2
    while true; do
        for i in "${!items[@]}"; do
            if ((i == sel)); then printf '\e[K\e[7m > %s \e[0m\n' "${items[i]}" >&2
            else printf '\e[K   %s\n' "${items[i]}" >&2; fi
        done
        IFS= read -rsn1 key
        case $key in
            $'\e') read -rsn2 -t 0.05 key || true      # arrow keys arrive as ESC [ A/B
                   case $key in
                       '[A') sel=$(( (sel - 1 + n) % n )) ;;
                       '[B') sel=$(( (sel + 1) % n )) ;;
                   esac ;;
            '') break ;;                               # Enter
            q)  sel=-1; break ;;
        esac
        printf '\e[%dA' "$n" >&2                       # cursor back up, redraw in place
    done
    tput cnorm >&2
    CHOICE=$sel
}

tmp=$(mktemp -d)
trap 'tput cnorm 2>/dev/null; rm -rf "$tmp"' EXIT

# --- choose the container -------------------------------------------------
names=() labels=()
while IFS=$'\t' read -r name status; do
    [[ $name =~ ^ros2-${DISTRO}-[0-9]+$ ]] || continue
    names+=("$name"); labels+=("$name   ($status)")
done < <(docker ps --format '{{.Names}}\t{{.Status}}' | sort -V)

if ((${#names[@]} == 0)); then
    echo "No running ros2-$DISTRO containers to commit."
    exit 1
fi
menu "Select the ros2-$DISTRO container to commit:" "${labels[@]}"
((CHOICE >= 0)) || exit 0
target=${names[CHOICE]}

# --- collect changes against the image the container was started from ----
base=$(docker container inspect -f '{{.Image}}' "$target")
in_base() { docker run --rm --network none --entrypoint "$1" "$base" "${@:2}"; }
in_ctr()  { docker exec "$target" "$@"; }

dpkg_fmt='${Package}=${Version}\n'
in_base dpkg-query -W -f="$dpkg_fmt" | sort > "$tmp/base.deb"
in_ctr  dpkg-query -W -f="$dpkg_fmt" | sort > "$tmp/ctr.deb"
in_base python3 -m pip list --format=freeze 2>/dev/null | sort > "$tmp/base.pip" || true
in_ctr  python3 -m pip list --format=freeze 2>/dev/null | sort > "$tmp/ctr.pip"  || true

# "name<sep>version" lists -> markdown bullets of added/upgraded/removed
pkg_diff() {
    awk -F"$1" 'NR==FNR { old[$1]=$2; next } { new[$1]=$2 }
        END {
            for (p in new) if (!(p in old)) printf "- added `%s` %s\n", p, new[p];
                           else if (old[p] != new[p]) printf "- upgraded `%s` %s -> %s\n", p, old[p], new[p];
            for (p in old) if (!(p in new)) printf "- removed `%s` %s\n", p, old[p];
        }' "$2" "$3" | sort -k3
}
deb_changes=$(pkg_diff '=' "$tmp/base.deb" "$tmp/ctr.deb")
pip_changes=$(pkg_diff '==' "$tmp/base.pip" "$tmp/ctr.pip")

# apt history.log is append-only: lines past the base image's length are new.
base_lines=$( { in_base cat /var/log/apt/history.log 2>/dev/null || true; } | wc -l)
apt_cmds=$(in_ctr cat /var/log/apt/history.log 2>/dev/null | tail -n +"$((base_lines + 1))" \
           | sed -n 's/^Commandline: //p' || true)

# Filesystem changes, ignoring caches/logs/temp files
docker diff "$target" | grep -vE ' /(tmp|run|proc|dev|root/\.cache|var/(cache|log|tmp|lib/apt/lists))(/|$)' > "$tmp/fs" || true
fs_summary=$(awk '{ c[$1]++ } END { printf "%d added, %d changed, %d deleted", c["A"], c["C"], c["D"] }' "$tmp/fs")
fs_dirs=$(awk '$1 != "C" { split($2, p, "/"); print "/" p[2] "/" p[3] "/" p[4] }' "$tmp/fs" \
          | sed 's#/*$##' | sort | uniq -c | sort -rn | head -n 15 | awk '{ printf "- `%s` (%d)\n", $2, $1 }')

if [[ -z $deb_changes$pip_changes$apt_cmds ]] && [[ ! -s $tmp/fs ]]; then
    echo "No changes detected in $target - nothing to commit."
    exit 0
fi

echo "Changes in $target: $(grep -c . <<<"$deb_changes") deb, $(grep -c . <<<"$pip_changes") pip, filesystem: $fs_summary"
read -rp "Short description for the CHANGELOG (optional): " note
read -rp "Commit $target to $IMAGE? [y/N] " reply
[[ $reply =~ ^[Yy]$ ]] || exit 0

# --- commit ---------------------------------------------------------------
ts=$(date +%Y%m%d-%H%M%S)
backup=""
if docker image inspect "$IMAGE" >/dev/null 2>&1; then
    backup=$REPO:backup-$ts
    docker tag "$IMAGE" "$backup"
fi
docker commit --change "LABEL ros2.committed=$ts" -m "${note:-commit from $target}" "$target" "$IMAGE" >/dev/null

[[ -f $CHANGELOG ]] || printf '# CHANGELOG - %s\n\nChanges committed into `%s` by docker_commit.sh. Port them into the Dockerfile to make them permanent.\n' "$REPO" "$IMAGE" > "$CHANGELOG"
# section "title" body -> markdown section, skipped when body is empty
section() { if [[ -n $2 ]]; then printf '\n### %s\n\n%s\n' "$1" "$2"; fi; }
{
    printf '\n## %s - `%s` -> `%s`\n\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$target" "$IMAGE"
    if [[ -n $note ]]; then printf '%s\n\n' "$note"; fi
    echo "- Base image: \`${base:7:12}\`"
    if [[ -n $backup ]]; then echo "- Previous image kept as: \`$backup\`"; fi
    echo "- Filesystem: $fs_summary"
    section "apt commands" "${apt_cmds:+$(printf '```bash\n%s\n```' "$apt_cmds")}"
    section "Debian packages" "$deb_changes"
    section "pip packages" "$pip_changes"
    section "Most-touched paths (added/deleted files)" "$fs_dirs"
} >> "$CHANGELOG"

echo "Committed $target -> $IMAGE${backup:+ (backup: $backup)}. Logged in $CHANGELOG."
