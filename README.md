# Dual FR3 Cell

ROS 2 Jazzy workcell description with two **Franka FR3** arms side by side on `example_table`, both facing +x and 0.8 m apart. The arms and end effectors come from [`franka_description`](https://github.com/frankarobotics/franka_description) (pinned in `dependencies.repos`).

This repository was tested on ROS 2 humble and ROS 2 Jazzy.

## Packages

| Package | Purpose |
| --- | --- |
| `dual_fr3_cell_description` | Cell URDF (`urdf/dual_fr3_cell.urdf.xacro`, macro `dual_fr3_cell`) and RViz view launch file. |
| `dual_fr3_cell_bringup` | Mock hardware bringup without MoveIt: `robot_state_publisher`, `ros2_control_node`, controllers (`bringup.launch.py`). |
| `dual_fr3_cell_moveit_config` | MoveIt config: groups `left_arm` / `right_arm` (chain `*_base` → `*_fr3_hand_tcp`, KDL) and `left_hand` / `right_hand`, poses `ready`, `open`, `close`, mock ros2_control with trajectory and gripper controllers. See its `CHANGELOG.rst` for the fixes on top of the Setup Assistant output. |

Links and joints are prefixed by `franka_description` with the arm prefix and the robot type, e.g. `left_fr3_link0` … `left_fr3_link8`, `left_fr3_joint1` … `left_fr3_joint7`, `left_fr3_hand_tcp`, and the same for `right_`.

Xacro arguments of `dual_fr3_cell.urdf.xacro`:

| Argument | Default | Description |
| --- | --- | --- |
| `robot_type` | `fr3` | FR3 variant of both arms: `fr3`, `fr3v2`, `fr3v2_1` (Desk: Arm3R, Arm3Rv2, Arm3Rv2.1) |
| `hand` | `true` | Mount an end effector on both flanges |
| `ee_id` | `franka_hand` | End effector: `franka_hand` or `cobot_pump` |
| `left_xyz`, `left_rpy` | `0 0.4 0`, `0 0 0` | Left arm base, relative to the center of the tabletop |
| `right_xyz`, `right_rpy` | `0 -0.4 0`, `0 0 0` | Right arm base, relative to the center of the tabletop |

## Build

From the workspace root:

```bash
vcs import src < src/dual_fr3_cell/dependencies.repos
rosdep install --from-paths src --ignore-src -y
colcon build --symlink-install --packages-up-to dual_fr3_cell_description dual_fr3_cell_moveit_config
source install/setup.bash
```

## View

```bash
ros2 launch dual_fr3_cell_description view_cell.launch.py
ros2 launch dual_fr3_cell_description view_cell.launch.py robot_type:=fr3v2 ee_id:=cobot_pump
```

## MoveIt demo (mock hardware)

```bash
ros2 launch dual_fr3_cell_moveit_config demo.launch.py
```

## Descriptions image

`dual_fr3_cell_descriptions:jazzy` is a data-only image (`FROM scratch`) with the description as one ament prefix in `/opt/robot_descriptions`: the cell package, the MoveIt config (SRDF), `franka_description`, `example_table_description`, and the apt packages they declare. Other containers mount it read-only instead of building the descriptions themselves, e.g. `revised_planning_server` (`ROBOT_DESCRIPTIONS_IMAGE` in its `docker/.env`). [`docker/robot.env`](docker/robot.env), installed as `/opt/robot_descriptions/robot.env`, tells those containers how to load the robot: URDF, SRDF and the Tesseract kinematics (`dual_fr3_cell_moveit_config/config/tesseract_kinematics_plugins.yaml`; Cartesian goals need `TrajOptPipeline`):

```bash
cd docker
docker compose --profile descriptions build dual_fr3_cell_descriptions   # forwards the SSH agent (ssh-add first)
```

## Bringup with mock hardware (no MoveIt)

`dual_fr3_cell_bringup` starts only the robot side: `robot_state_publisher`, `ros2_control_node` with mock hardware and the controllers of both arms and hands. `move_group` runs separately, e.g. in the generic `move_group_server` container with the descriptions image of this repository:

```bash
ros2 launch dual_fr3_cell_bringup bringup.launch.py
ros2 launch dual_fr3_cell_moveit_config move_group.launch.py   # or the move_group_server container
```

With Docker:

```bash
cd docker
docker compose up dual_fr3_cell_mock                                    # forwards the SSH agent (ssh-add first)
docker compose --profile descriptions build dual_fr3_cell_descriptions
# in move_group_server/
ROBOT_DESCRIPTIONS_IMAGE=dual_fr3_cell_descriptions:jazzy docker compose --profile rviz up
```
