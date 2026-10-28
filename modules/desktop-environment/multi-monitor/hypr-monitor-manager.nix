{ config, pkgs, ... }:

{
  home.packages = [
    (pkgs.writeShellScriptBin "hypr-monitor-manager" ''
      #!/usr/bin/env bash
      set -e

      # 1. Fix environment context for execution via shortcuts or systemd
      if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
          export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t /tmp/hypr/ 2>/dev/null | head -n 1)
      fi

      HYPRCTL="${pkgs.hyprland}/bin/hyprctl"
      JQ="${pkgs.jq}/bin/jq"

      monitors_json=$($HYPRCTL monitors -j)
      ids=($(echo "$monitors_json" | $JQ -r '. | sort_by(.x) | .[].id'))

      function get_current_workspace() {
          current_workspace=$($HYPRCTL monitors -j | $JQ ".[] | select(.id == $1 ) | .activeWorkspace.id")
          echo "$current_workspace"
      }

      function get_list_of_workspaces() {
          # Use raw format to avoid inner brackets breaking array reads
          workspaces=($($HYPRCTL workspaces -j | $JQ -r ".[] | select(.monitorID == $1 ) | .id"))
          echo "''${workspaces[@]}"
      }

      function findIndex() {
          local target=$1
          shift
          local arr=("''$@")
          local index=-1 

          for i in "''${!arr[@]}"; do
              if [[ "''${arr[$i]}" == "$target" ]]; then
                  index=$i
                  break
              fi
          done
          echo $index
      }

      function findNextWorkspace() {
          local monitor=$1
          local workspaces=($(get_list_of_workspaces "''${monitor}"))
          local current_workspace=$(get_current_workspace "''${monitor}")
          local index=$(findIndex "$current_workspace" "''${workspaces[@]}")

          if [[ $index -eq -1 ]]; then
              echo "$current_workspace" # Fallback to current if missing
              return 0
          else
              if [[ $index -eq $(( ''${#workspaces[@]} - 1 )) ]]; then
                  local next_index=''${index}
              else
                  local next_index=$((index + 1))
              fi
              echo "''${workspaces[$next_index]}"
              return 0
          fi
      }

      function findPreviousWorkspace() {
          local monitor=$1
          local workspaces=($(get_list_of_workspaces "''${monitor}"))
          local current_workspace=$(get_current_workspace "''${monitor}")
          local index=$(findIndex "$current_workspace" "''${workspaces[@]}")

          if [[ $index -eq -1 ]]; then
              echo "$current_workspace"
              return 0
          else
              if [[ $index -eq 0 ]]; then
                  local prev_index=''${index}
              else
                  local prev_index=$((index - 1))
              fi
              echo "''${workspaces[$prev_index]}"
              return 0
          fi
      }

      function findFirstWorkspace() {
          local monitor=$1
          local workspaces=($(get_list_of_workspaces "''${monitor}"))
          echo "''${workspaces[0]}"
      }

      function findLastWorkspace() {
          local monitor=$1
          local workspaces=($(get_list_of_workspaces "''${monitor}"))
          # --- FIXED: Corrected original bug here changing 'arr' to 'workspaces' ---
          local last_idx=$(( ''${#workspaces[@]} - 1 ))
          echo "''${workspaces[$last_idx]}"
      }

      function moveAllWorkspaces() {
          local direction=$1

          case "''${direction}" in
            prev)  func=findPreviousWorkspace ;;
            next)  func=findNextWorkspace ;;
            last)  func=findLastWorkspace ;;
            first) func=findFirstWorkspace ;;
            *)     return 1 ;;
          esac

          for m in "''${ids[@]}"; do
              local workspace=$(''${func} "$m")
              if [ ! -z "$workspace" ]; then
                  $HYPRCTL dispatch workspace "''${workspace}" > /dev/null
              fi
          done
      }

      case "$1" in
          prev)  moveAllWorkspaces prev ;;
          next)  moveAllWorkspaces next ;;
          last)  moveAllWorkspaces last ;;
          first) moveAllWorkspaces first ;;
          *)     echo "Usage: hypr-monitor-manager [prev|next|first|last]"; exit 1 ;;
      esac
    '')
  ];
}
