#Unused (replaced by ashell)
{ config, pkgs, ... }: 
let
  # 1. Declaratively define the image download
  airpodsIcon = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/sanjar-xolmatov/hyprland-dotfiles/refs/heads/main/waybar/airpods.png"; 
    hash = "sha256-7AqrY8D7QWEIdL0ApL5WW/ZtujgSY4QuRA+vxvQuYu8=";   };
in
{
  programs.waybar = {
    enable = true;
    systemd = {
        enable = true;
        targets = ["hyprland-session.target"];
    };

    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        exclusive = true;
        modules-left = [
          "hyprland/workspaces"
        ];
        modules-center = [
          "hyprland/window"
        ];
        modules-right = [
          "group/expand"
          "tray"
          "custom/airpods"
          "pulseaudio#source"
          "battery"
          "memory"
          "disk"
          "clock"
        ];
        reload_style_on_change = true;

        "hyprland/window" = {
          format = "{class}  {title}";
          icon = false;
          max-length = 50;
          separate-outputs = true;
          tooltip = false;
        };

        "hyprland/workspaces" = {
          format = "{icon}";
          tooltip = false;
          all-outputs = false;
          sort-by-number = true;
          disable-scroll = false;
          on-scroll-up = "hyprctl dispatch workspace +1";
          on-scroll-down = "hyprctl dispatch workspace -1";
          active-only = false;
          show-special = false;
        };

        "tray" = {
          format = "{icon}";
          tooltip = true;
          icon-size = 14; /* Reduced from 18 to match thinner profile */
          spacing = 0;
        };

        "pulseaudio#source" = {
          format = "{icon} {volume}%";
          format-muted = "  ";
          tooltip = true;
          tooltip-format = "Volume: {volume}%";
          format-icons = {
            headphone = "";
            default = [
              ""
              ""
              ""
            ];
          };
          scroll-step = 5;
          on-click = "pavucontrol";
        };

        "battery" = {
          interval = 60;
          states = {
            warning = 15;
            critical = 5;
          };
          events = {
            on-discharging-warning = "notify-send -u normal 'Low Battery'";
            on-discharging-critical = "notify-send -u critical 'Very Low Battery'";
            on-charging-100 = "notify-send -u normal 'Battery Full!'";
            on-discharging = "notify-send -u normal 'Power Switch' Discharging";
            on-charging = "notify-send -u normal 'Power Switch' Charging'";
          };
          format = "{icon} {capacity}%";
          format-charging = " {capacity}%";
          format-plugged = " {capacity}%";
          format-alt = "{icon} {time}";
          format-icons = ["" "" "" "" ""];
          max-length = 25;
        };

        "memory" = {
          format = "mem: {used:0.1f}G";
          tooltip = true;
          tooltip-format = "RAM: Used {used:0.1f}G / Free {total:0.1f}G";
          interval = 4;
        };

        "disk" = {
          interval = 30;
          unit = "GB";
          format = "disk: {specific_used:0.2f}G";
          path = "/";
          tooltip = true;
          tooltip-format = "Root: Used {specific_used:0.2f}G / free {specific_free:0.2f}G";
        };

        "clock" = {
          format = "{:%H:%M}";
          format-alt = "{:%A, %B %d, %Y (%R)}    ";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            weeks-pos = "right";
            first-day-of-week = 1;
            on-scroll = 1;
            on-click-right = "mode";
            format = {
              months = "<span color='#ffead3'><b>{}</b></span>";
              days = "<span color='#ecc6d9'><b>{}</b></span>";
              weeks = "<span color='#99ffdd'><b>W{}</b></span>";
              weekdays = "<span color='#ffcc66'><b>{}</b></span>";
              today = "<span color='#ff6699'><b><u>{}</u></b></span>";
            };
          };
        };

        "custom/airpods" = {
          exec = "airpods-tui --waybar-watch";
          return-type = "json";
          format = " {}";
          on-click = "kitty --class airpods-tui-float -e airpods-tui";
        };
      };
    };

    style = ''
      /* Catppuccin Mocha — waybar style
       * Clean, minimal, consistent module pills
       */

      @define-color base     #1e1e2e;
      @define-color mantle    #181825;
      @define-color crust     #11111b;

      @define-color text      #cdd6f4;
      @define-color subtext0  #a6adc8;
      @define-color subtext1  #bac2de;
      @define-color overlay0  #6c7086;

      @define-color surface0  #313244;
      @define-color surface1  #45475a;

      @define-color mauve     #cba6f7;
      @define-color lavender  #b4befe;
      @define-color blue      #89b4fa;
      @define-color teal      #94e2d5;
      @define-color green     #a6e3a1;
      @define-color yellow    #f9e2af;
      @define-color peach     #fab387;
      @define-color red       #f38ba8;

      * {
          all: unset;
          font-family: "JetBrainsMono Nerd Font";
          font-size: 13px; /* Changed from 15px to 13px */
      }

      window#waybar {
          background-color: @base;
          border-bottom: 1px solid @teal;
      }

      tooltip {
          background-color: @mantle;
          border: 1px solid @surface0;
          border-radius: 8px;
          padding: 6px 10px;
      }

      tooltip label {
          color: @text;
      }

      menu {
          background-color: @mantle;
          border: 1px solid @surface0;
          border-radius: 8px;
          padding: 4px;
      }

      menu menuitem {
          padding: 6px 10px;
          border-radius: 6px;
          color: @subtext1;
      }

      menu menuitem:hover {
          background-color: @surface1;
          color: @subtext0;
      }

      /* ---------- shared module pill ---------- */

      #workspaces,
      #clock,
      #pulseaudio,
      #battery,
      #network,
      #cpu,
      #memory,
      #disk,
      #custom-airpods,
      #tray {
          color: @text;
          padding: 0px 8px;   /* Reduced vertical padding to 0px */
          margin: 1px 3px;    /* Reduced vertical margin to 1px */
          border-radius: 6px; /* Sharper corners to better look with thin dimensions */
      }

      /* ---------- workspaces ---------- */

      #workspaces {
          padding: 0px 4px;
      }

      #workspaces button {
          padding: 0px 4px;
          margin: 1px;
          border-radius: 4px;
          color: @subtext1;
          font-size: 13px; /* Drastically reduced from 20px to 13px to stop bar vertical stretch */
          transition: all 0.2s ease-in-out;
      }

      #workspaces button.empty {
          color: @overlay0;
          }

      #workspaces button.active {
          color: @mauve;
          font-weight: bold;
      }

      #workspaces button.urgent {
          background-color: @red;
          color: @crust;
      }

      /* ---------- clock ---------- */

      #clock {
          color: @blue;
          font-weight: bold;
      }

      /* ---------- pulseaudio ---------- */

      #pulseaudio {
          color: @green;
      }

      #pulseaudio.muted {
          color: @overlay0;
      }

      /* ---------- battery ---------- */

      #battery {
          color: @green;
      }

      #battery.charging {
          color: @teal;
      }

      #battery.warning:not(.charging) {
          color: @yellow;
      }

      #battery.critical:not(.charging) {
          color: @red;
      }

      /* ---------- network ---------- */

      #network {
          color: @peach;
      }

      #network.disconnected {
          color: @red;
      }

      /* ---------- cpu / memory ---------- */

      #cpu {
          color: @mauve;
      }

      #memory {
          color: @lavender;
      }

      /* ---------- tray ---------- */

      #tray {
          padding: 0px 6px;
      }

      #tray > .passive {
          -gtk-icon-effect: dim;
      }

      #tray > .needs-attention {
          background-color: @red;
          border-radius: 4px;
      }

      #custom-airpods {
        background-image: url("${airpodsIcon}"); 
        background-repeat: no-repeat;
        background-position: left center;
        background-size: 14px 14px; /* Reduced from 18px to fit the 13px tall line height */
      }
    '';
  };
}
