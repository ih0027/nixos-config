{ pkgs, ... }:
let
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
  jq = "${pkgs.jq}/bin/jq";

  watcher = pkgs.writeShellScript "panel-watcher" ''
    sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

    ${pkgs.socat}/bin/socat -U - "UNIX-CONNECT:$sock" | while read -r line; do
      case "$line" in
        monitorremoved*)
          # Count outputs that aren't the laptop panel
          externals=$(timeout 2 ${hyprctl} monitors -j 2>/dev/null \
            | ${jq} '[.[] | select(.name | startswith("eDP") | not)] | length')
          if [ "''${externals:-0}" -eq 0 ]; then
            echo "external gone, re-enabling eDP-1"
            timeout 5 ${hyprctl} keyword monitor "eDP-1,preferred,auto,1"
            timeout 5 ${hyprctl} dispatch dpms on eDP-1
          fi
          ;;
      esac
    done
  '';
in
{
  systemd.user.services.panel-watcher = {
    Unit = {
      Description = "Re-enable laptop panel when the external monitor is removed";
      After = [ "hyprland-session.target" ];
      PartOf = [ "hyprland-session.target" ];
    };
    Service = {
      ExecStart = "${watcher}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "hyprland-session.target" ];
  };
}