# syntax=docker/dockerfile:1
# Data-only image with the cell description (URDF, meshes), the MoveIt config (SRDF) and the
# description packages they depend on, as one ament prefix in /opt/robot_descriptions. Other containers mount it read-only
# (docker image mount), e.g. revised_planning_server, so they need no rebuild to switch robots.
# The image cannot run: it contains nothing else.
FROM osrf/ros:jazzy-desktop AS build

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    openssh-client \
    python3-colcon-common-extensions \
    python3-vcstool \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ros2_ws

# Import franka_description and the table.
# example_table_description uses a git@ URL: forward the host SSH agent (compose: build.ssh).
COPY dependencies.repos /ros2_ws/src/dual_fr3_cell/dependencies.repos
RUN --mount=type=ssh \
    mkdir -p -m 700 /root/.ssh \
    && GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=accept-new" \
       vcs import /ros2_ws/src < /ros2_ws/src/dual_fr3_cell/dependencies.repos

# System dependencies of the description (the MoveIt config is only needed for its SRDF, so its
# dependencies are not installed). Only the package.xml is copied, so code changes keep this
# layer cached.
COPY dual_fr3_cell_description/package.xml /ros2_ws/src/dual_fr3_cell/dual_fr3_cell_description/
RUN apt-get update && rosdep update --rosdistro jazzy \
    && rosdep install -y --rosdistro jazzy --ignore-src \
       --from-paths $(colcon list --packages-up-to dual_fr3_cell_description --paths-only) \
    && rm -rf /var/lib/apt/lists/*

COPY . /ros2_ws/src/dual_fr3_cell

ARG PREFIX=/opt/robot_descriptions

RUN source /opt/ros/jazzy/setup.bash \
    && colcon build --merge-install --install-base "${PREFIX}" \
       --packages-up-to dual_fr3_cell_description dual_fr3_cell_moveit_config \
       --cmake-args -DBUILD_TESTING=OFF

# Add the apt-installed packages the descriptions declare to the same prefix: their share
# directory and ament index entry, no libraries. Containers mounting the image append the prefix
# to AMENT_PREFIX_PATH, so their own packages take precedence.
RUN index=share/ament_index/resource_index/packages \
    && for key in $(rosdep keys --ignore-src \
         --from-paths $(colcon list --packages-up-to dual_fr3_cell_description --paths-only)); do \
         if [[ -f "/opt/ros/jazzy/${index}/${key}" && -d "/opt/ros/jazzy/share/${key}" ]]; then \
           cp -a "/opt/ros/jazzy/share/${key}" "${PREFIX}/share/" \
           && cp "/opt/ros/jazzy/${index}/${key}" "${PREFIX}/${index}/"; \
         fi; \
       done

# How to load the robot from this image (URDF, SRDF, kinematics)
COPY docker/robot.env ${PREFIX}/robot.env

FROM scratch
ARG PREFIX=/opt/robot_descriptions
COPY --from=build ${PREFIX} ${PREFIX}
