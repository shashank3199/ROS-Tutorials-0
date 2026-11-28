# .bashrc

# Source ROS setup files
source /opt/ros/lyrical/setup.bash

if [ -f "/home/${USER}/ros_workspace/install/setup.bash" ]; then
    source "/home/${USER}/ros_workspace/install/setup.bash"
fi

# Set the prompt
PS1='\[\033[01;32m\]\u@docker-lyrical:\[\033[01;34m\]\w\[\033[00m\]\$ '

# Enable color support for ls and add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# Some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# ROS2 aliases
alias cb='colcon build && source install/setup.bash'
alias cbp='colcon build --symlink-install --packages-select'
alias run='ros2 run'
alias launch='ros2 launch'
alias topic='ros2 topic'
alias node='ros2 node'
alias param='ros2 param'

# rosdep's cache lives in $HOME (the mounted repo root), so it persists after one update
[ -d ~/.ros/rosdep/sources.cache ] || echo "Tip: run 'rosdep update' once to enable rosdep."

# CD to the workspace (created if missing)
mkdir -p ~/ros_workspace/src && cd ~/ros_workspace
