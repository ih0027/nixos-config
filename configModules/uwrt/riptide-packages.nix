{ pkgs, sources }:

let
  ros = pkgs.rosPackages.humble;
  py = pkgs.python3Packages;

  # Build each ROS package separately so changing one source only rebuilds
  # that package and its dependents. Keep all packages on Humble's toolchain.
  mkPackage = { name, source, directory ? ".", deps ? [ ], python ? false, extra ? { } }:
    ros.buildRosPackage ({
      pname = "ros-humble-${builtins.replaceStrings [ "_" ] [ "-" ] name}";
      version = "0-unstable-${builtins.substring 0 8 (source.lastModifiedDate or "19700101")}";
      src = source;
      sourceRoot = "source/${directory}";
      buildType = if python then "ament_python" else "ament_cmake";
      nativeBuildInputs = [ ros.ament-cmake ros.ament-cmake-python ros.rosidl-default-generators pkgs.pkg-config ];
      propagatedBuildInputs = deps;
      cmakeFlags = [ "-DBUILD_TESTING=OFF" "-DCMAKE_POLICY_VERSION_MINIMUM=3.5" ];
      postPatch = ''
        patchShebangs .
      '';
    } // extra);

  messages = [ ros.action-msgs ros.geometry-msgs ros.std-msgs ros.sensor-msgs ros.rosidl-default-runtime ];
  cpp = [ ros.rclcpp ros.rclcpp-action ];
  tf = [ ros.tf2 ros.tf2-ros ros.tf2-geometry-msgs ];
  pythonRuntime = [ ros.rclpy ros.ament-index-python py.numpy py.pyyaml ];

  packages = rec {
    riptide-msgs2 = mkPackage {
      name = "riptide_msgs2";
      source = sources.riptide-core;
      directory = "riptide_msgs";
      deps = messages;
    };
    nortek-dvl-msgs = mkPackage {
      name = "nortek_dvl_msgs";
      source = sources.nortek-dvl;
      directory = "nortek_dvl_msgs";
      deps = messages;
    };
    nortek-dvl = mkPackage {
      name = "nortek_dvl";
      source = sources.nortek-dvl;
      directory = "nortek_dvl";
      deps = cpp ++ messages ++ [ nortek-dvl-msgs ];
    };
    chameleon-tf-msgs = mkPackage {
      name = "chameleon_tf_msgs";
      source = sources.chameleon-tf;
      directory = "chameleon_tf_msgs";
      deps = messages;
    };
    chameleon-tf = mkPackage {
      name = "chameleon_tf";
      source = sources.chameleon-tf;
      directory = "chameleon_tf";
      deps = cpp ++ tf ++ [ chameleon-tf-msgs ];
    };
    riptide-acoustics = mkPackage {
      name = "riptide_acoustics";
      source = sources.riptide-core;
      directory = "riptide_acoustics";
      deps = cpp ++ pythonRuntime ++ [ ros.std-msgs ros.std-srvs py.pyserial ];
    };
    riptide-descriptions2 = mkPackage {
      name = "riptide_descriptions2";
      source = sources.riptide-core;
      directory = "riptide_descriptions";
      deps = [ ros.xacro ];
    };
    riptide-gyro = mkPackage {
      name = "riptide_gyro";
      source = sources.riptide-core;
      directory = "riptide_gyro";
      deps = cpp ++ [ riptide-msgs2 ros.geometry-msgs ros.diagnostic-msgs ros.diagnostic-updater ];
    };
    riptide-imu = mkPackage {
      name = "riptide_imu";
      source = sources.riptide-core;
      directory = "riptide_imu";
      deps = cpp ++ tf ++ messages ++ [ riptide-msgs2 ros.ros2launch ];
    };
    riptide-hardware2 = mkPackage {
      name = "riptide_hardware2";
      source = sources.riptide-core;
      directory = "riptide_hardware";
      deps = cpp ++ tf ++ pythonRuntime ++ [
        riptide-msgs2 nortek-dvl nortek-dvl-msgs ros.std-srvs
        ros.diagnostic-updater ros.diagnostic-aggregator ros.sensor-msgs
        ros.joint-state-publisher ros.robot-localization ros.cv-bridge ros.pluginlib
        pkgs.eigen py.scipy py.psutil py.gpiod
      ];
    };
    riptide-controllers2 = mkPackage {
      name = "riptide_controllers2";
      source = sources.riptide-control;
      directory = "riptide_controllers";
      extra.postPatch = ''
        patchShebangs .
        # C23 no longer treats an empty parameter list as unspecified.
        substituteInPlace models/complete_system/send_thruster_cmd_canbus.c \
          --replace-fail 'void stop_handler () {' 'void stop_handler (int signum) { (void)signum;'
      '';
      deps = cpp ++ tf ++ pythonRuntime ++ messages ++ [
        riptide-msgs2 ros.control-toolbox ros.tf-transformations
      ];
    };
    riptide-teleop2 = mkPackage {
      name = "riptide_teleop2";
      source = sources.riptide-control;
      directory = "riptide_teleop";
      python = true;
      deps = pythonRuntime ++ tf ++ [
        riptide-msgs2 ros.joy ros.nav-msgs ros.sensor-msgs ros.launch-ros
        py.pynput py.transforms3d
      ];
    };
    launch-msgs = mkPackage {
      name = "launch_msgs";
      source = sources.riptide-launch;
      directory = "launch_msgs";
      deps = messages;
    };
    remote-launch = mkPackage {
      name = "remote_launch";
      source = sources.riptide-launch;
      directory = "remote_launch";
      python = true;
      deps = pythonRuntime ++ [ launch-msgs ros.launch-ros py.websockets ];
    };
    riptide-bringup2 = mkPackage {
      name = "riptide_bringup2";
      source = sources.riptide-launch;
      directory = "riptide_bringup";
      python = true;
      deps = pythonRuntime ++ [ ros.launch-ros ];
    };
    riptide-autonomy2 = mkPackage {
      name = "riptide_autonomy2";
      source = sources.riptide-autonomy;
      extra.postPatch = ''
        patchShebangs .
        # Archives are named "source", not "riptide_autonomy". Locate the
        # generator's source root relative to the script during the build.
        substituteInPlace src/riptide_autonomy/assistant/btassistant.py \
          --replace-fail 'AUTONOMY_ROOT_LOCATION = os.path.join(FILE_LOC[0 : FILE_LOC.find("/riptide_autonomy/")], "riptide_autonomy")' \
            'AUTONOMY_ROOT_LOCATION = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))'
        # The sandbox has no lsb_release. Empty results must remain valid
        # CMake string arguments; Nix provides the compatible tinyxml library.
        substituteInPlace CMakeLists.txt \
          --replace-fail 'EQUAL ''${OS_NAME}' 'EQUAL "''${OS_NAME}"' \
          --replace-fail 'EQUAL ''${OS_VERSION}' 'EQUAL "''${OS_VERSION}"'
      '';
      deps = cpp ++ tf ++ pythonRuntime ++ messages ++ [
        riptide-msgs2 chameleon-tf-msgs nortek-dvl-msgs ros.vision-msgs
        ros.nav-msgs ros.std-srvs ros.behaviortree-cpp-v3 ros.ament-index-cpp
        ros.tinyxml2-vendor ros.robot-localization ros.ros2launch
      ];
    };
    riptide-mapping2 = mkPackage {
      name = "riptide_mapping2";
      source = sources.riptide-perception;
      directory = "riptide_mapping";
      deps = cpp ++ tf ++ pythonRuntime ++ [ ros.ros2launch ros.vision-msgs py.scipy ];
    };
    tensor-detector = mkPackage {
      name = "tensor_detector";
      source = sources.riptide-perception;
      directory = "tensor_detector";
      deps = pythonRuntime ++ [
        ros.vision-msgs ros.visualization-msgs ros.sensor-msgs ros.geometry-msgs
        ros.cv-bridge ros.ros2launch py.scipy py.ultralytics
        # torch has split outputs; ROS buildEnv needs the Python runtime,
        # not the development output selected for ordinary build inputs.
        py.torch.out py.torchvision
      ];
    };
    riptide-meshes = mkPackage {
      name = "riptide_meshes";
      source = sources.riptide-gui;
      directory = "riptide_meshes";
    };
    riptide-rviz = mkPackage {
      name = "riptide_rviz";
      source = sources.riptide-gui;
      directory = "riptide_rviz/riptide_rviz";
      deps = cpp ++ tf ++ messages ++ [
        riptide-msgs2 launch-msgs chameleon-tf-msgs riptide-meshes
        ros.ament-index-cpp ros.nav-msgs ros.std-srvs ros.diagnostic-msgs
        ros.interactive-markers ros.rviz-common ros.rviz-rendering ros.rviz-ogre-vendor
        ros.pluginlib ros.resource-retriever ros.robot-localization
        ros.tinyxml2-vendor pkgs.yaml-cpp pkgs.qt5.qtbase
      ];
    };
  };
in
packages
