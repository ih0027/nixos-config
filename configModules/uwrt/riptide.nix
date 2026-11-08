{ inputs, riptide }:

{
  # Prebuilt ROS packages substantially reduce rebuild time.
  nix.settings = {
    extra-substituters = [
      "https://ros.cachix.org"
      "https://attic.iid.ciirc.cvut.cz/ros"
    ];
    extra-trusted-public-keys = [
      "ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo="
      "ros:JR95vUYsShSqfA1VTYoFt1Nz6uXasm5QrcOsGry9f6Q="
    ];
  };

  # Prefer fast compressed RAM, then spill large parallel ROS builds to disk.
  zramSwap = {
    memoryPercent = 100;
    priority = 100;
  };

  swapDevices = [
    {
      device = "/var/lib/nixos-swapfile";
      size = 32 * 1024;
      priority = 0;
    }
  ];

  networking.hosts = {
    "192.168.1.69" = [ "xavier" ];
    "192.168.1.23" = [ "orin" ];
    "192.168.1.212" = [ "uwrt-dvl" ];
  };

  users.groups.uwrt = { };
  users.users.atk.extraGroups = [
    "uwrt"
    "video"
    "dialout"
  ];

  services.udev.extraRules =
    builtins.readFile "${inputs.riptide-setup}/setup_scripts/hardware/riptide.rules"
    + "\n"
    + builtins.readFile "${inputs.riptide-setup}/setup_scripts/hardware/rp2040.rules";

  environment.systemPackages = [
    riptide.riptideClion
    riptide.riptideClionDesktop
    riptide.riptideInit
    riptide.riptideShell
  ];
}
