#!/usr/bin/bash

echo "Building ROS2-Jazzy container"
HOST_USER=$(whoami)
docker build --build-arg HOST_USER=${HOST_USER} --rm -t ros2-jazzy:latest .
