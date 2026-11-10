from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import Command, LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    robot_type = LaunchConfiguration("robot_type")
    hand = LaunchConfiguration("hand")
    ee_id = LaunchConfiguration("ee_id")

    package_share = FindPackageShare("dual_fr3_cell_description")
    description_file = PathJoinSubstitution([package_share, "urdf", "dual_fr3_cell.urdf.xacro"])
    rviz_config = PathJoinSubstitution([package_share, "rviz", "dual_fr3_cell.rviz"])

    robot_description = ParameterValue(
        Command(
            [
                "xacro ",
                description_file,
                " robot_type:=",
                robot_type,
                " hand:=",
                hand,
                " ee_id:=",
                ee_id,
            ]
        ),
        value_type=str,
    )

    declared_arguments = [
        DeclareLaunchArgument(
            "robot_type",
            default_value="fr3",
            choices=["fr3", "fr3v2", "fr3v2_1"],
            description="FR3 variant of both arms (Desk: Arm3R, Arm3Rv2, Arm3Rv2.1).",
        ),
        DeclareLaunchArgument(
            "hand",
            default_value="true",
            choices=["true", "false"],
            description="Mount an end effector on both flanges.",
        ),
        DeclareLaunchArgument(
            "ee_id",
            default_value="franka_hand",
            choices=["franka_hand", "cobot_pump"],
            description="End effector mounted on both flanges.",
        ),
    ]

    nodes = [
        Node(
            package="joint_state_publisher_gui",
            executable="joint_state_publisher_gui",
            parameters=[{"robot_description": robot_description}],
        ),
        Node(
            package="robot_state_publisher",
            executable="robot_state_publisher",
            parameters=[{"robot_description": robot_description}],
        ),
        Node(
            package="rviz2",
            executable="rviz2",
            name="rviz2",
            output="screen",
            arguments=["-d", rviz_config],
        ),
    ]

    return LaunchDescription(declared_arguments + nodes)
