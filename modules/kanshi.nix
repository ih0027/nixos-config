{ pkgs, ... }:
let
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
  moveAll = mon: pkgs.writeShellScript "move-workspaces-${mon}" ''
    for i in $(seq 1 10); do
      ${hyprctl} dispatch moveworkspacetomonitor "$i" ${mon}
    done
  '';
in
{
  services.kanshi = {
    enable = true;
    systemdTarget = "hyprland-session.target";
    settings = [
      {
        profile = {
          name = "docked";
          outputs = [
            { criteria = "DP-1"; status = "enable"; position = "0,0"; }
            { criteria = "eDP-1"; status = "enable"; position = "5000,0"; }
          ];
          exec = [
            "${hyprctl} dispatch dpms off eDP-1"
            "${moveAll "DP-1"}"
          ];
        };
      }
      {
        profile = {
          name = "undocked";
          outputs = [
            { criteria = "eDP-1"; status = "enable"; }
          ];
          exec = [
            "${hyprctl} dispatch dpms on eDP-1"
            "${moveAll "eDP-1"}"
          ];
        };
      }
    ];
  };
}