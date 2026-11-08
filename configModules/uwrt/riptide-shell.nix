{ pkgs, riptideSetup, sources }:

let
  ros = pkgs.rosPackages.humble;
  robotPackages = import ./riptide-packages.nix { inherit pkgs sources; };

  colconRiptide = pkgs.python3Packages.buildPythonPackage {
    pname = "colcon-riptide";
    version = "0-unstable";
    src = "${riptideSetup}/colcon_riptide";

    pyproject = true;
    build-system = [ pkgs.python3Packages.setuptools ];
    dependencies = with pkgs.python3Packages; [
      colcon-core
      fabric
      scantree
    ];

    # The upstream extension does not ship tests in riptide_setup.
    doCheck = false;
    pythonImportsCheck = [ "colcon_riptide" ];
  };

  colcon = pkgs.colcon.withExtensions [
    pkgs.python3Packages.colcon-clean
    colconRiptide
  ];

  riptideInit = pkgs.writeShellApplication {
    name = "riptide-init";
    runtimeInputs = with pkgs; [
      coreutils
      findutils
      git
      vcs2l
    ];
    text = ''
      workspace="''${RIPTIDE_WORKSPACE:-$HOME/osu-uwrt/development}"

      if [ -e "$workspace" ] && [ -n "$(find "$workspace" -mindepth 1 -maxdepth 1 -print -quit)" ]; then
        echo "Refusing to import over non-empty workspace: $workspace" >&2
        echo "Set RIPTIDE_WORKSPACE to a new directory or move the existing directory first." >&2
        exit 1
      fi

      mkdir -p "$workspace"
      vcs import "$workspace" --recursive \
        < "${riptideSetup}/setup_scripts/dev_install/riptide.repos"

      # Firmware is developed separately and is not a colcon package.
      touch "$workspace/titan_firmware/COLCON_IGNORE"

      # The ZED wrapper needs Stereolabs' proprietary SDK, which is not
      # packaged by nix-ros-overlay. Keep the default workspace buildable.
      while IFS= read -r package; do
        touch "$package/COLCON_IGNORE"
      done < <(find "$workspace/dependencies/src/zed_ros2_wrapper" \
        -name package.xml -printf '%h\n')

      echo
      echo "Riptide sources imported into $workspace"
      echo "Run: riptide-shell"
      echo "Then: riptide-build"
    '';
  };

  riptideBuild = pkgs.writeShellScriptBin "riptide-build" ''
    set -eo pipefail
    workspace="''${RIPTIDE_WORKSPACE:-$HOME/osu-uwrt/development}"

    if [[ ! -d "$workspace/dependencies" || ! -d "$workspace/software" ]]; then
      echo "No Riptide workspace found at $workspace; run riptide-init first." >&2
      exit 1
    fi

    echo "Building Riptide dependencies..."
    (
      cd "$workspace/dependencies"
      colcon build --symlink-install
    )

    # Chain the dependency workspace before building the main software.
    source "$workspace/dependencies/install/setup.bash"

    echo "Building Riptide software..."
    (
      cd "$workspace/software"
      colcon build --symlink-install
    )
  '';

  riptideShell = pkgs.writeShellApplication {
    name = "riptide-shell";
    runtimeInputs = [
      pkgs.bashInteractive
      pkgs.nix
    ];
    text = ''
      if (( $# > 0 )); then
        command=( "$@" )
      else
        command=( "''${SHELL:-${pkgs.bashInteractive}/bin/bash}" )
      fi

      # Colcon does not generate a Fish setup script. Source its Bash overlay
      # in an intermediate process, then let the requested shell inherit it.
      # shellcheck disable=SC2016
      exec nix develop /etc/nixos#riptide \
        -c ${pkgs.bashInteractive}/bin/bash -c '
          if [[ -f "$PWD/install/setup.bash" ]]; then
            source "$PWD/install/setup.bash"
            echo "Workspace overlay: $PWD/install"
          fi
          exec "$@"
        ' riptide-overlay "''${command[@]}"
    '';
  };

  riptideClion = pkgs.writeShellApplication {
    name = "riptide-clion";
    runtimeInputs = [ pkgs.nix ];
    text = ''
      exec nix develop /etc/nixos#riptide -c clion "$@"
    '';
  };

  riptideClionDesktop = pkgs.makeDesktopItem {
    name = "riptide-clion";
    desktopName = "CLion (Riptide ROS)";
    comment = "Launch CLion in the Riptide ROS 2 Humble environment";
    exec = "${riptideClion}/bin/riptide-clion %F";
    icon = "clion";
    categories = [
      "Development"
      "IDE"
    ];
    startupNotify = true;
  };

  rosEnvironment = ros.buildEnv {
    underlay = true;
    paths = [
      colcon
      ros.ament-cmake-core
      ros.python-cmake-module
      ros.desktop

      # Riptide dependencies that are not guaranteed by the desktop entrypoint.
      ros.backward-ros
      ros.behaviortree-cpp-v3
      ros.control-toolbox
      ros.diagnostic-aggregator
      ros.image-transport-plugins
      ros.joy
      ros.nmea-msgs
      ros.robot-localization
      ros.tf-transformations
      ros.vision-msgs
    ] ++ builtins.attrValues robotPackages;
  };
in
{
  inherit
    colcon
    colconRiptide
    robotPackages
    rosEnvironment
    riptideBuild
    riptideClion
    riptideClionDesktop
    riptideInit
    riptideShell
    ;

  shell = pkgs.mkShell {
    name = "riptide-humble";
    packages = with pkgs; [
      rosEnvironment
      riptideBuild
      riptideInit

      ros.apriltag
      cmake
      dfu-util
      fmt
      gcc13
      gcc-arm-embedded
      git
      gnumake
      libgpiod
      ninja
      openocd
      picotool
      pkg-config
      spdlog
      usbutils
      vcs2l
      wget
    ];

    ROS_DISTRO = "humble";
    RIPTIDE_SETUP = toString riptideSetup;

    # Mercury's bundled VectorNav SDK predates CMake 3.5.  CMake 4 removed
    # compatibility for it, so initialize the supported compatibility floor
    # for new colcon build directories without modifying vendor sources.
    CMAKE_POLICY_VERSION_MINIMUM = "3.5";

    # CLion defaults to its bundled, unwrapped CMake. Unlike Nix's CMake
    # wrapper, it cannot infer native dependency prefixes from build inputs.
    # Export dependencies needed by rcl_logging_spdlog and apriltag_ros.
    CMAKE_PREFIX_PATH = pkgs.lib.makeSearchPath "" [
      ros.apriltag
      pkgs.fmt.dev
      pkgs.spdlog.dev
    ];

    shellHook = ''
      # The legacy C-only thruster test does not compile with GCC 15, while
      # the prebuilt ROS C++ libraries require GCC 15's C++ ABI.
      export CC=${pkgs.gcc13}/bin/gcc
      export CXX=${pkgs.stdenv.cc}/bin/g++
      echo "Riptide ROS 2 Humble environment"
      echo "Workspace: ''${RIPTIDE_WORKSPACE:-$HOME/osu-uwrt/development}"
      echo "Commands: riptide-init, riptide-build, colcon, ros2, vcs"
    '';
  };
}
