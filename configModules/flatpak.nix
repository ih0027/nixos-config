{ config, pkgs, ... }:
{
  services.flatpak = {
    enable = true;
    packages = [
      "io.gitlab.librewolf-community"
    ];
  };
}
