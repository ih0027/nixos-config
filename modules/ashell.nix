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

    modules = {
      center = [ "Window Title" ];
      left = [ "Workspaces" ];
      right = [
        "SystemInfo"
        "MediaPlayer"
        [ "Tray" "Tempo" "Privacy" "Settings" ]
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