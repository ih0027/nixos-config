{ pkgs, ... }:
let
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
in
{
  services.kanshi = {
    enable = false;
    systemdTarget = "hyprland-session.target";

    settings = [
      {
        profile = {
          name = "docked";
          outputs = [
            { criteria = "eDP-1"; status = "enable"; scale = 1.0; position = "5000,0"; }
            { criteria = "DP-1"; status = "enable"; scale = 1.0; position = "0,0"; }
          ];
          #exec = [ "${hyprctl} dispatch dpms off eDP-1" ];
        };
      }
      {
        profile = {
          name = "undocked";
          outputs = [
            { criteria = "eDP-1"; status = "enable"; scale = 1.0; }
          ];
          #exec = [ "${hyprctl} dispatch dpms on eDP-1" ];
        };
      }
    ];
  };
}