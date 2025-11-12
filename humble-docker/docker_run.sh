#!/usr/bin/env bash

BASH_HISTORY_FILE=${PWD%/*}/.bash_history

if [ ! -f "$BASH_HISTORY_FILE" ]; then
    touch "$BASH_HISTORY_FILE"
fi

BASH_RC_FILE=${PWD%/*}/humble-docker/.bashrc

docker_count=$(docker ps -a | grep ros2-humble | wc -l)
((docker_count=docker_count+1))

XAUTH=/tmp/.docker.xauth_humble_$docker_count
sleep 0.1
touch $XAUTH
xauth nlist $DISPLAY | sed -e 's/^..../ffff/' | xauth -f $XAUTH nmerge -

# Create a string with all --device options for each device in /dev/
device_options=""
for device in /dev/*; do
    if [ -e "$device" ]; then
        device_options+="--device=$device "
    fi
done

docker run -it --rm \
    --name ros2-humble-$docker_count \
    --user $(id -u):$(id -g) \
    --volume="${PWD%/*}:/home/${USER}" \
    --volume="$BASH_HISTORY_FILE:/home/${USER}/.bash_history" \
    --volume="$BASH_RC_FILE:/home/${USER}/.bashrc" \
    --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
    --volume="$XAUTH:$XAUTH" \
    --env="XAUTHORITY=$XAUTH" \
    --env="DISPLAY" \
    --env="QT_X11_NO_MITSHM=1" \
    --env="NVIDIA_DRIVER_CAPABILITIES=all" \
    --workdir="/home/${USER}" \
    $device_options \
    --net=host \
    --runtime=nvidia \
    --privileged \
    --gpus all \
    ros2-humble:latest

echo "Docker container exited."
