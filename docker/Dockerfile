# syntax=docker/dockerfile:1
# Dual FR3 cell bringup: robot_state_publisher, ros2_control (mock hardware) and controllers. No MoveIt.
FROM ros:jazzy-ros-base

SHELL ["/bin/bash", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    openssh-client \
    python3-colcon-common-extensions \
    python3-vcstool \
    ros-jazzy-rmw-cyclonedds-cpp \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ros2_ws

# Import franka_description and the table.
# example_table_description uses a git@ URL: forward the host SSH agent (compose: build.ssh).
COPY dependencies.repos /ros2_ws/src/dual_fr3_cell/dependencies.repos
RUN --mount=type=ssh \
    mkdir -p -m 700 /root/.ssh \
    && GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=accept-new" \
       vcs import /ros2_ws/src < /ros2_ws/src/dual_fr3_cell/dependencies.repos

# System dependencies of the description and the bringup. The MoveIt config is only needed for its
# config files (controlled URDF, ros2_controllers.yaml), so its MoveIt dependencies are not installed.
COPY dual_fr3_cell_description/package.xml /ros2_ws/src/dual_fr3_cell/dual_fr3_cell_description/
COPY dual_fr3_cell_bringup/package.xml /ros2_ws/src/dual_fr3_cell/dual_fr3_cell_bringup/
RUN apt-get update && rosdep update --rosdistro jazzy \
    && rosdep install -y --rosdistro jazzy --ignore-src \
       --from-paths $(colcon list --packages-up-to dual_fr3_cell_description --paths-only) \
                    src/dual_fr3_cell/dual_fr3_cell_bringup \
       --skip-keys "dual_fr3_cell_moveit_config" \
    && rm -rf /var/lib/apt/lists/*

COPY . /ros2_ws/src/dual_fr3_cell

RUN source /opt/ros/jazzy/setup.bash && \
    colcon build --symlink-install --packages-up-to dual_fr3_cell_bringup \
      --cmake-args -DBUILD_TESTING=OFF

COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["ros2", "launch", "dual_fr3_cell_bringup", "bringup.launch.py"]
