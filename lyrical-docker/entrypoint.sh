#!/bin/bash

# Source ROS installation
source /opt/ros/lyrical/setup.bash

# Source the workspace if it exists
if [ -f "/home/${USER}/ros_workspace/install/setup.bash" ]; then
    source "/home/${USER}/ros_workspace/install/setup.bash"
fi

# Execute the command passed to the script
exec "$@"
