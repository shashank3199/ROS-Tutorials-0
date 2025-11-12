#!/usr/bin/bash

echo "Building ROS2-Humble container"
HOST_USER=$(whoami)
docker build --build-arg HOST_USER=${HOST_USER} --rm -t ros2-humble:latest .
