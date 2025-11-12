# ROS2 Tutorial - Docker Development Environment Setup

[![ROS2 Humble](https://img.shields.io/badge/ROS2-Humble-blue)](https://docs.ros.org/en/humble/)
[![ROS2 Jazzy](https://img.shields.io/badge/ROS2-Jazzy-blue)](https://docs.ros.org/en/jazzy/)
[![Developer](https://img.shields.io/badge/Developer-shashank3199-green)](https://github.com/shashank3199)

This repository provides a complete Docker-based development environment for ROS2, supporting both Humble and Jazzy distributions. It demonstrates best practices for containerized ROS2 development with GPU support, GUI applications, and proper workspace management. This tutorial serves as the foundation for setting up your ROS2 development environment before diving into the communication patterns and robotics applications covered in subsequent tutorials.

## Table of Contents

- [Overview](#overview)
- [Repository Structure](#repository-structure)
- [Docker Configuration Details](#docker-configuration-details)
  - [Humble Docker Environment](#humble-docker-environment)
  - [Jazzy Docker Environment](#jazzy-docker-environment)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Workspace Structure](#workspace-structure)
- [Docker Scripts Explained](#docker-scripts-explained)
- [Usage Examples](#usage-examples)
- [Troubleshooting](#troubleshooting)

## Overview

This tutorial provides a robust Docker-based development environment for ROS2 that includes:

- **Multi-Distribution Support**: Pre-configured environments for both ROS2 Humble and Jazzy
- **GPU Acceleration**: NVIDIA GPU support for visualization and computation
- **GUI Application Support**: X11 forwarding for running graphical applications (RViz, Gazebo, rqt tools)
- **Device Access**: Full access to host devices for hardware interaction
- **Persistent Workspace**: Mounted workspace that persists across container sessions
- **Bash History Preservation**: Maintains command history between sessions

This setup eliminates dependency conflicts, ensures reproducible builds, and provides a consistent development environment across different host systems.

## Repository Structure

```plaintext
📦 ROS-Tutorials-0
 ┣ 📂 humble-docker           # ROS2 Humble Docker environment
 ┃ ┣ 📜 docker_build.sh         # Script to build Humble Docker image
 ┃ ┣ 📜 Dockerfile              # Humble Docker image definition
 ┃ ┣ 📜 docker_run.sh           # Script to run Humble container
 ┃ ┣ 📜 entrypoint.sh           # Container startup script for Humble
 ┃ ┗ 📜 .bashrc                 # Bash configuration for Humble container
 ┣ 📂 jazzy-docker            # ROS2 Jazzy Docker environment
 ┃ ┣ 📜 docker_build.sh         # Script to build Jazzy Docker image
 ┃ ┣ 📜 Dockerfile              # Jazzy Docker image definition
 ┃ ┣ 📜 docker_run.sh           # Script to run Jazzy container
 ┃ ┣ 📜 entrypoint.sh           # Container startup script for Jazzy
 ┃ ┗ 📜 .bashrc                 # Bash configuration for Jazzy container
 ┣ 📂 ros_workspace           # ROS2 workspace (shared across distributions)
 ┃ ┣ 📂 build                   # Build artifacts (auto-generated)
 ┃ ┣ 📂 install                 # Installed packages (auto-generated)
 ┃ ┣ 📂 log                     # Build logs (auto-generated)
 ┃ ┗ 📂 src                     # Source code for ROS2 packages
 ┃   ┣ 📂 Package_1
 ┃   ┣ 📂 Package_2
 ┃   ┗ 📂 Package_3
 ┗ 📜 README.md
```

## Docker Configuration Details

### Humble Docker Environment

**Location**: `humble-docker/`

The Humble environment is based on ROS2 Humble Hawksbill, the LTS (Long Term Support) release for Ubuntu 22.04.

**Key Features**:

- Ubuntu 22.04 base image
- ROS2 Humble Hawksbill
- Pre-configured for stability and long-term support
- Ideal for production and deployment scenarios

### Jazzy Docker Environment

**Location**: `jazzy-docker/`

The Jazzy environment uses ROS2 Jazzy Jalisco, the latest release with cutting-edge features. This is recommended for production systems and long-term projects.

**Key Features**:

- Ubuntu 24.04 base image
- ROS2 Jazzy Jalisco
- Latest ROS2 features and improvements
- Ideal for development and testing new capabilities

## Features

### 1. **NVIDIA GPU Support**

- Full GPU acceleration enabled via `--runtime=nvidia`
- Support for visualization tools (RViz, Gazebo)
- GPU-accelerated computation for perception and planning

### 2. **X11 GUI Support**

- X11 socket mounting for GUI applications
- Xauthority configuration for secure display access
- Run RViz, rqt tools, and Gazebo seamlessly

### 3. **Device Access**

- Complete access to host devices (`/dev/*`)
- Enables USB devices, cameras, LiDAR, and other sensors
- Network host mode for ROS2 communication

### 4. **Persistent Configuration**

- Bash history preserved across sessions
- Custom `.bashrc` configuration
- Workspace mounted from host filesystem

### 5. **User Permissions**

- Container runs with host user ID/GID
- No permission issues with created files
- Seamless file access between host and container

## Prerequisites

Before using this Docker environment, ensure you have:

1. **Docker Engine** (version 20.10 or later)

   ```bash
   # Install Docker on Ubuntu
   sudo apt-get update
   sudo apt-get install docker.io
   sudo systemctl start docker
   sudo systemctl enable docker
   ```

2. **X11 Server** (for GUI applications)

   ```bash
   # Allow X server connections
   xhost +local:docker
   ```

3. **User Permissions**

   ```bash
   # Add your user to the docker group
   sudo usermod -aG docker $USER
   # Log out and back in for changes to take effect
   ```

## Quick Start

### Step 1: Clone the Repository

```bash
git clone <repository-url>
cd ROS-Tutorials-0
```

### Step 2: Choose Your ROS2 Distribution

**For ROS2 Humble:**

```bash
cd humble-docker
```

**For ROS2 Jazzy (Stable):**

```bash
cd jazzy-docker
```

### Step 3: Build the Docker Image

```bash
chmod +x docker_build.sh
./docker_build.sh
```

This will:

- Build a Docker image based on the official ROS2 base image
- Install necessary dependencies
- Configure the environment for your user
- Tag the image as `ros2-humble:latest` or `ros2-jazzy:latest`

### Step 4: Run the Docker Container

```bash
chmod +x docker_run.sh
./docker_run.sh
```

This will:

- Create and start a new container
- Mount your workspace
- Set up X11 forwarding
- Configure device access
- Drop you into an interactive bash shell

### Step 5: Verify Installation

Inside the container, verify your ROS2 installation:

```bash
# Check ROS2 environment
printenv | grep ROS

# List available ROS2 commands
ros2 --help

# Test with a simple publisher-subscriber
ros2 run demo_nodes_cpp talker &
ros2 run demo_nodes_cpp listener
```

## Workspace Structure

The `ros_workspace` directory follows the standard ROS2 workspace structure:

### Directory Layout

```plaintext
ros_workspace/
├── build/      # Build artifacts and intermediate files
├── install/    # Installed packages and setup scripts
├── log/        # Build and runtime logs
└── src/        # Your ROS2 packages go here
    ├── Package_1/
    ├── Package_2/
    └── Package_3/
```

### Working with the Workspace

1. **Create a new package**:

   ```bash
   cd ~/ros_workspace/src
   ros2 pkg create --build-type ament_cmake my_package
   # Or for Python packages
   ros2 pkg create --build-type ament_python my_python_package
   ```

2. **Build the workspace**:

   ```bash
   cd ~/ros_workspace
   colcon build
   ```

3. **Source the workspace**:

   ```bash
   source ~/ros_workspace/install/setup.bash
   ```

4. **Build specific packages**:

   ```bash
   colcon build --packages-select my_package
   ```

5. **Clean build**:

   ```bash
   rm -rf build/ install/ log/
   colcon build
   ```

## Docker Scripts Explained

### docker_build.sh

Builds the Docker image for the specified ROS2 distribution.

```bash
#!/usr/bin/bash

echo "Building ROS2-Humble container"
HOST_USER=$(whoami)
docker build --build-arg HOST_USER=${HOST_USER} --rm -t ros2-humble:latest .
```

**Parameters**:

- `HOST_USER`: Passes your username to the Dockerfile for user configuration
- `--rm`: Removes intermediate containers after build
- `-t ros2-humble:latest`: Tags the image with a name and version

### docker_run.sh

Launches a new container with all necessary configurations.

**Key Configuration Options**:

- `--user $(id -u):$(id -g)`: Run container with host user permissions
- `--volume="${PWD%/*}:/home/${USER}"`: Mount parent directory as home
- `--volume="$BASH_HISTORY_FILE:/home/${USER}/.bash_history"`: Preserve bash history
- `--volume="/tmp/.X11-unix:/tmp/.X11-unix:rw"`: Enable GUI applications
- `--env="DISPLAY"`: Pass display variable for X11
- `--runtime=nvidia`: Enable NVIDIA GPU support
- `--net=host`: Use host networking for ROS2 communication
- `--privileged`: Grant extended privileges for device access
- `--gpus all`: Expose all GPUs to the container

### entrypoint.sh

Automatically executed when the container starts.

```bash
#!/bin/bash

# Source ROS installation
source /opt/ros/humble/setup.bash

# Source the workspace if it exists
if [ -f "/home/${USER}/ros_workspace/install/setup.bash" ]; then
    source "/home/${USER}/ros_workspace/install/setup.bash"
fi

# Execute the command passed to the script
exec "$@"
```

**Functionality**:

- Automatically sources ROS2 environment
- Sources your workspace if built
- Ensures ROS2 commands are available immediately

## Usage Examples

### Example 1: Running Multiple Containers

You can run multiple containers simultaneously (e.g., for distributed ROS2 systems):

```bash
# Terminal 1
cd humble-docker
./docker_run.sh

# Terminal 2 (in another terminal window)
cd humble-docker
./docker_run.sh
```

Each container gets a unique name (`ros2-humble-1`, `ros2-humble-2`, etc.)

### Example 2: Testing GUI Applications

Inside the container:

```bash
# Launch RViz
rviz2

# Launch rqt tools
rqt

# Run Gazebo
gazebo
```

### Example 3: Working with Hardware Devices

```bash
# List available devices
ls /dev/

# Test camera access
ros2 run usb_cam usb_cam_node_exe

# Test serial devices
ros2 run rosserial_python serial_node.py /dev/ttyUSB0
```

### Example 4: Building and Testing Packages

```bash
# Navigate to workspace
cd ~/ros_workspace/src

# Clone a ROS2 package
git clone https://github.com/ros2/examples.git

# Build the workspace
cd ~/ros_workspace
colcon build

# Source and test
source install/setup.bash
ros2 run examples_rclcpp_minimal_publisher publisher_member_function
```

### Example 5: Switching Between Distributions

```bash
# Exit current container
exit

# Switch to Jazzy
cd ../jazzy-docker
./docker_run.sh

# Your workspace is still available and shared!
cd ~/ros_workspace
```

## Troubleshooting

### Issue 1: Permission Denied for Docker Commands

**Solution**:

```bash
sudo usermod -aG docker $USER
# Log out and back in
```

### Issue 2: GUI Applications Not Displaying

**Solution**:

```bash
# On host machine
xhost +local:docker

# Verify DISPLAY variable in container
echo $DISPLAY
```

### Issue 3: Build Artifacts Owned by Root

This should not happen with the current configuration, but if it does:

**Solution**:

```bash
# The container runs as your user, so files should have correct ownership
# If not, check that docker_run.sh includes --user $(id -u):$(id -g)
```

### Issue 4: ROS2 Commands Not Found

**Solution**:

```bash
# Manually source ROS2
source /opt/ros/humble/setup.bash  # or jazzy

# Check entrypoint.sh is executable
ls -l /entrypoint.sh
```

### Issue 5: Network Communication Issues Between Nodes

**Solution**:

```bash
# Verify host networking is enabled
# Check docker_run.sh includes --net=host

# Check ROS_DOMAIN_ID if running multiple systems
export ROS_DOMAIN_ID=0
```

### Issue 6: Container Name Conflicts

**Solution**:

```bash
# Remove stopped containers
docker rm ros2-humble-1

# Or remove all stopped containers
docker container prune
```

## Additional Resources

- [ROS2 Humble Documentation](https://docs.ros.org/en/humble/)
- [ROS2 Jazzy Documentation](https://docs.ros.org/en/jazzy/)
- [Docker Documentation](https://docs.docker.com/)
- [NVIDIA Container Toolkit](https://github.com/NVIDIA/nvidia-container-toolkit)
- [ROS2 Tutorials](https://docs.ros.org/en/jazzy/Tutorials.html)

---

**Note**: This Docker setup is designed for development purposes. For production deployments, consider implementing additional security measures and resource limitations.
