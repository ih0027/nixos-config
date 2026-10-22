{ pkgs, ... }:
let
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
  jq = "${pkgs.jq}/bin/jq";

  watcher = pkgs.writeShellScript "panel-watcher" ''
  sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

  update() {
    externals=$(timeout 2 ${hyprctl} monitors -j 2>/dev/null \
      | ${jq} '[.[] | select(.name | startswith("eDP") | not)] | length')
    if [ "''${externals:-0}" -gt 0 ]; then
      echo "docked: disabling eDP-1"
      timeout 5 ${hyprctl} eval "hl.monitor({ output = 'eDP-1', disabled = true })"
    else
      echo "undocked: enabling eDP-1"
      timeout 5 ${hyprctl} eval "hl.monitor({ output = 'eDP-1', mode = 'preferred', position = 'auto', scale = '1' })"
    fi
  }

  update

  ${pkgs.socat}/bin/socat -U - "UNIX-CONNECT:$sock" | while read -r line; do
    case "$line" in
      "monitoradded>>"*|"monitorremoved>>"*) update ;;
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