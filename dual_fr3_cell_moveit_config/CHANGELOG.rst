^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
Changelog for package dual_fr3_cell_moveit_config
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

Forthcoming
-----------
Fixes on top of the MoveIt Setup Assistant output, following the ROS-Industrial training
(https://ros-industrial.github.io/ros2_i_training/_source/manipulation/example_agilex_robots.html)
and Franka's own franka_fr3_moveit_config (franka_ros2).

* ``joint_limits.yaml``: all limits as floats. Velocities from franka_description
  (``robots/fr3/joint_limits.yaml``), acceleration limits enabled with the values of
  franka_fr3_moveit_config (3.75, 1.875, 2.5, 3.125, 3.75, 5.0, 5.0 rad/s²; 1.0 m/s² for the
  fingers). Finger joints added (0.2 m/s from the URDF).
* ``initial_positions.yaml``: Franka's ready pose for both arms and closed hands, as floats. All
  zeros was outside the FR3 limits of joint4 and joint6.
* SRDF: hand groups ``left_hand`` and ``right_hand`` with the links of franka_description
  (``franka_hand.srdf.xacro``, ``finger_joint2`` is a mimic joint). End effectors attached to
  ``*_fr3_hand_tcp`` with the arm as parent group; they pointed at ``world`` with the arm as
  gripper group. Group states ``ready`` (arms) and ``open`` / ``close`` (hands).
* SRDF: group ``both_arms`` (the chains of ``left_arm`` and ``right_arm``) with group state
  ``ready``, for planning both arms in one motion. No kinematics solver of its own: MoveIt uses
  the solvers of the two arm groups, which is exact because the arms share no joints.
* SRDF readable by Tesseract, which allows one element type per group and no subgroups: hand
  groups with links only, ``both_arms`` as two chains.
* ``tesseract_kinematics_plugins.yaml``: KDL kinematics of ``left_arm`` and ``right_arm`` for the
  Tesseract planning server.
* ros2_control: finger joints (``finger_joint1`` commanded, ``finger_joint2`` mimic).
* Controllers: ``left_hand_controller`` and ``right_hand_controller``
  (``position_controllers/GripperActionController``, MoveIt ``GripperCommand`` on ``gripper_cmd``).
  Arm controllers with ``default: true`` and ``action_ns: follow_joint_trajectory``.
* ``kinematics.yaml``: search resolution and timeout written as ``0.005``.
* ``package.xml``: controller dependencies (``joint_trajectory_controller``,
  ``gripper_controllers``, ``joint_state_broadcaster``), duplicate entries removed.

0.3.0
-----
* Generated with the MoveIt Setup Assistant: groups ``left_arm`` and ``right_arm``
  (chain ``*_base`` to ``*_fr3_hand_tcp``, KDL), collision matrix, mock ros2_control system,
  trajectory controllers, launch files.
