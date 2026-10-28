{ config, pkgs, ... }:

{
  home.packages = [
    (pkgs.writeShellScriptBin "hypr-monitor-manager" ''
      #!/usr/bin/env bash
      set -e

      # Fallback for Hyprland signature socket access
      if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
          export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t /tmp/hypr/ 2>/dev/null | head -n 1)
      fi

      HYPRCTL="${pkgs.hyprland}/bin/hyprctl"
      JQ="${pkgs.jq}/bin/jq"

      # 1. Detect where the user is looking right now (Active Monitor)
      active_monitor_id=$($HYPRCTL monitors -j | $JQ -r '.[] | select(.focused == true) | .id')
      current_workspace_id=$($HYPRCTL monitors -j | $JQ -r '.[] | select(.focused == true) | .activeWorkspace.id')

      # 2. Get a unified, sorted unique list of ALL existing workspaces across ALL monitors
      global_workspaces=($($HYPRCTL workspaces -j | $JQ -r '[.[] | .id] | unique | sort | .[]'))

      # Find index of the currently active workspace in our unified global array
      target_idx=-1
      for i in "''${!global_workspaces[@]}"; do
          if [[ "''${global_workspaces[$i]}" == "$current_workspace_id" ]]; then
              target_idx=$i
              break
          fi
      done

      # If current workspace isn't in the list for some reason, fallback to first
      if [[ $target_idx -eq -1 ]]; then
          target_idx=0
      fi

      # 3. Calculate destination index based on argument
      total_workspaces=''${#global_workspaces[@]}
      
      case "$1" in
          next)
              if [[ $target_idx -lt $((total_workspaces - 1)) ]]; then
                  dest_idx=$((target_idx + 1))
              else
                  dest_idx=$target_idx # Clamp to upper bound
              fi
              ;;
          prev)
              if [[ $target_idx -gt 0 ]]; then
                  dest_idx=$((target_idx - 1))
              else
                  dest_idx=0 # Clamp to lower bound
              fi
              ;;
          first)
              dest_idx=0
              ;;
          last)
              dest_idx=$((total_workspaces - 1))
              ;;
          *)
              echo "Usage: hypr-monitor-manager [prev|next|first|last]"
              exit 1
              ;;
      esac

      dest_workspace=''${global_workspaces[$dest_idx]}

      # 4. Dispatcher routine: Pull the workspace onto the active screen and focus it
      if [ ! -z "$dest_workspace" ]; then
          # Move the targeted workspace to the monitor you are currently viewing
          $HYPRCTL dispatch moveworkspacetomonitor "$dest_workspace" "$active_monitor_id" > /dev/null
          # Pull view focus onto it
          $HYPRCTL dispatch workspace "$dest_workspace" > /dev/null
      fi
    '')
  ];
}
