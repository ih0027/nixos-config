{ config, pkgs, lib, ... }:
{
  programs.ashell.enable = true;

  programs.ashell.systemd.enable = true;
  programs.ashell.systemd.target = "hyprland-session.target";

  programs.ashell.package = pkgs.ashell.overrideAttrs (old: rec {
    version = "0.10.0";

    src = pkgs.fetchFromGitHub {
      owner = "MalpenZibo";
      repo = "ashell";
      rev = version;
      hash = "sha256-1ci09G9qQCAmYnERtd1Pm2hZPEL0AMuYF7B9AlnnfbE=";
    };

    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit src;
      hash = "sha256-yuj74sMsL1c0vLEb0iyXTJYUw0rH7bJdxJRVVpPCkf0=";
    };
  });

  programs.ashell.settings = {
    enable_esc_key = true;

    osd = {
      enable = true;
    };

    appearance = {
      primary_color = "#8da2fb";
      success_color = "#6ee7a8";
      warning_color = "#f5c46b";
      danger_color = "#f87171";
      text_color = "#d4d8e0";

      workspace_colors = [ "#8da2fb" "#c8a2f8" ];

      background_color = {
        base = "#0f1115";
        weakest = "#13151a";
        weaker = "#171a20";
        weak = "#1c2027";
        neutral = "#232831";
        strong = "#2b313c";
        stronger = "#353c49";
        strongest = "#424a59";
        text = "#e6e8ec";
      };

      bar = {
        surface = "solid";
        radius = "none";
      };

      opacity = {
        default = 0.9;
        bar = 0.88;
        menu = 0.95;
        osd = 0.9;
        notifications = 0.95;
      };

      blur = "auto";

      menu.backdrop = 0.25;
    };

    modules = {
      center = [ "Window Title" ];
      left = [ "Workspaces" ];
      right = [
        "SystemInfo"
        "MediaPlayer"
        [ "Tray" "Tempo" "Privacy" "Settings" "Notifications" ]
      ];
    };

    system_info = {
      indicators = [
        "Cpu"
        "Memory"
        { Disk = "/"; }
        "Temperature"
        "DownloadSpeed"
        "UploadSpeed"
      ];

      memory.format = "Fraction";
      disk.format = "Fraction";
    };

    settings = {
      indicators = [ "Battery" "Bluetooth" "Network" "Audio" ];
      battery_format = "Percentage";
      hibernate_cmd = "systemctl hibernate";
      lock_cmd = "hyprlock";
    };

    workspaces.visibility_mode = "MonitorSpecific";
  };
}