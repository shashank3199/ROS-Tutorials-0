#!/usr/bin/env bash
# Pick a running ros2-lyrical container with the arrow keys and open a new
# shell in it.
set -euo pipefail

DISTRO=lyrical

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
trap 'tput cnorm 2>/dev/null' EXIT

names=() labels=()
while IFS=$'\t' read -r name status; do
    [[ $name =~ ^ros2-${DISTRO}-[0-9]+$ ]] || continue
    names+=("$name"); labels+=("$name   ($status)")
done < <(docker ps --format '{{.Names}}\t{{.Status}}' | sort -V)

if ((${#names[@]} == 0)); then
    echo "No running ros2-$DISTRO containers. Start one with ./docker_run.sh"
    exit 1
elif ((${#names[@]} == 1)); then
    CHOICE=0
    echo "Only one running container: ${names[0]}"
else
    menu "Select a ros2-$DISTRO container:" "${labels[@]}"
    ((CHOICE >= 0)) || exit 0
fi

exec docker exec -it "${names[CHOICE]}" bash
