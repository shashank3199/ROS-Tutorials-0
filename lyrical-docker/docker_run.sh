#!/usr/bin/env bash
# Starts a new interactive ros2-lyrical container. It is removed on exit
# (compose run --rm), so nothing is left behind on disk.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

DISTRO=lyrical
WS=../ros_workspace

ask() { local reply; read -rp "$1 [y/N] " reply; [[ $reply =~ ^[Yy]$ ]]; }

[[ -f .env ]] || { echo "No .env found - run ./docker_build.sh first."; exit 1; }

# Create these on the host (as you) so Docker doesn't create them as root.
mkdir -p "$WS/src"
touch ../.bash_history

# Build artifacts record the /opt/ros/<distro> they were built against
# (CMake caches and colcon's per-package environment scripts).
other=$(grep -hoE '/opt/ros/[a-z]+' "$WS"/build/*/CMakeCache.txt "$WS"/build/*/colcon_command_prefix_*.sh 2>/dev/null \
        | sed 's#/opt/ros/##' | sort -u | grep -vx "$DISTRO" | paste -sd, || true)
if [[ -n $other ]]; then
    echo "ros_workspace was built with ROS 2 '$other', but this container is '$DISTRO'."
    if ask "Delete ros_workspace/build, install and log?"; then
        rm -rf "$WS"/{build,install,log}
        echo "Deleted."
    else
        echo "Kept. Expect build/sourcing errors until you clean the workspace."
    fi
fi

# First free name: ros2-lyrical-1, -2, ...
i=1
while docker container inspect "ros2-$DISTRO-$i" >/dev/null 2>&1; do ((i++)); done
NAME=ros2-$DISTRO-$i

# Per-container X11 cookie, removed when the container exits.
export XAUTH=/tmp/.docker.xauth_${DISTRO}_$i
touch "$XAUTH"
trap 'rm -f "$XAUTH"' EXIT
if [[ -n ${DISPLAY:-} ]] && command -v xauth >/dev/null; then
    xauth nlist "$DISPLAY" | sed -e 's/^..../ffff/' | xauth -f "$XAUTH" nmerge - || true
fi

echo "Starting $NAME (GPU: $(grep -q '^NVIDIA_ENABLED=1' .env && echo on || echo off))"
docker compose run --rm --name "$NAME" ros2
echo "Container $NAME exited."
