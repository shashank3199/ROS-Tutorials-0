FROM osrf/ros:humble-desktop-full

# Host identity (passed by docker_build.sh via .env) so files created in the
# container are owned by you on the host.
ARG HOST_USER
ARG HOST_UID=1000
ARG HOST_GID=1000

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=UTC \
    USER=${HOST_USER}

# Lets docker_build.sh prune only this distro's old images
LABEL ros2.distro=humble

# Base tools (ros-dev-tools already ships colcon, rosdep and vcstool)
RUN apt-get update && apt-get install -y \
    git wget curl python3-pip software-properties-common \
    nano less xterm ros-dev-tools sudo \
    && rm -rf /var/lib/apt/lists/*

# Extra ROS 2 packages on top of desktop-full. The control/moveit/nav2 globs
# are expanded with apt-cache so we can drop:
#  - *-dbgsym debug-symbol packages (large, not needed for development)
#  - moveit-task-constructor: on Humble it ships the same moveit/__init__.py
#    as moveit-py, so dpkg aborts the install (upstream packaging conflict)
RUN apt-get update && apt-get install -y \
    $(apt-cache search --names-only '^ros-humble-(control|ros2-control|moveit|nav2-)' | cut -d' ' -f1 \
      | grep -vE -- '-dbgsym$|^ros-humble-moveit-task-constructor') \
    ros-humble-joint-state-publisher-gui \
    ros-humble-kinematics-interface-kdl \
    ros-humble-rqt-joint-trajectory-controller \
    && rm -rf /var/lib/apt/lists/*

# Create the user with the host's UID/GID. Any existing user holding that UID
# or name (e.g. "ubuntu" in 24.04+ base images) is removed first; an existing
# group with the GID is reused.
RUN for u in "$(getent passwd ${HOST_UID} | cut -d: -f1)" "$(getent passwd ${HOST_USER} | cut -d: -f1)"; do \
        if [ -n "$u" ]; then userdel -r "$u" 2>/dev/null || userdel "$u"; fi; \
    done && \
    (getent group ${HOST_GID} >/dev/null || groupadd -g ${HOST_GID} ${HOST_USER}) && \
    useradd -m -s /bin/bash -u ${HOST_UID} -g ${HOST_GID} ${HOST_USER} && \
    for g in sudo video dialout plugdev; do getent group $g >/dev/null && usermod -aG $g ${HOST_USER}; done; \
    echo "${HOST_USER} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${HOST_USER} && \
    chmod 0440 /etc/sudoers.d/${HOST_USER}

COPY --chmod=755 ./entrypoint.sh /entrypoint.sh
COPY --chown=${HOST_UID}:${HOST_GID} ./.bashrc /home/${HOST_USER}/.bashrc

USER ${HOST_USER}
WORKDIR /home/${HOST_USER}

ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
