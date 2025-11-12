FROM osrf/ros:jazzy-desktop-full

# Set ARG for the username from the host system
ARG HOST_USER

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC
ENV USER=${HOST_USER}

# Clean any pre-existing ubuntu user (added by base image)
RUN if id ubuntu &>/dev/null; then \
        deluser --remove-home ubuntu; \
    fi

# Install dependencies and tools
RUN apt-get update && apt-get install -y \
    git wget curl python3-pip software-properties-common \
    nano less xterm ros-dev-tools sudo \
    && rm -rf /var/lib/apt/lists/*

# Install Python packages
RUN python3 -m pip install --no-cache-dir --break-system-packages \
    setuptools colcon-common-extensions

# Add Gazebo repository
RUN wget https://packages.osrfoundation.org/gazebo.gpg -O /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] \
    http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" \
    > /etc/apt/sources.list.d/gazebo-stable.list

# Install ROS2 packages
RUN apt-get update && apt-get install -y \
    ros-jazzy-desktop \
    ros-jazzy-control* \
    ros-jazzy-ros2-control* \
    ros-jazzy-moveit* \
    ros-jazzy-ros-gz* \
    ros-jazzy-joint-state-publisher-gui \
    ros-jazzy-kinematics-interface-kdl \
    ros-jazzy-rqt-joint-trajectory-controller \
    ros-jazzy-ur-description \
    ros-jazzy-aruco-ros \
    ros-jazzy-ur-moveit-config \
    ros-jazzy-ur-robot-driver \
    ros-jazzy-clearpath* \
    ros-jazzy-nav2-* \
    ros-jazzy-realsense2-* \
    ros-jazzy-librealsense2-* \
    && rm -rf /var/lib/apt/lists/*

RUN rosdep update

# Create and configure the non-root user
RUN useradd -m -s /bin/bash ${USER} && \
    echo "${USER} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USER} && \
    chown -R ${USER}:${USER} /home/${USER}

# Set up the user's environment
COPY ./.bashrc /home/${USER}/.bashrc
RUN chown ${USER}:${USER} /home/${USER}/.bashrc

# Switch to the new user and set working directory
USER ${USER}
WORKDIR /home/${USER}

# Entrypoint setup
COPY ./entrypoint.sh /entrypoint.sh
RUN sudo chmod 755 /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
