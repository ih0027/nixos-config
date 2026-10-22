{ pkgs, ... }:
{
  #Manages monitor switching when docked
  services.kanshi = {
    enable = true;
    systemdTarget = "hyprland-session.target";

    settings = [
      # External monitor connected: turn the laptop panel off
      {
        profile = {
          name = "docked";
          outputs = [
            { criteria = "eDP-1"; status = "disable"; }
            { criteria = "*"; status = "enable"; }
          ];
        };
      }
      # Laptop panel only: turn it on
      {
        profile = {
          name = "undocked";
          outputs = [
            { criteria = "eDP-1"; status = "enable"; }
          ];
          exec = [ "${pkgs.hyprland}/bin/hyprctl reload" ];
        };
      }
    ];
  };
}