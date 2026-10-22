{ config, pkgs, ... }: 
{
  programs.ashell.enable = true;
  programs.ashell.settings = {
    modules = {
        center = [
          "Window Title"
        ];
        left = [
          "Workspaces"
        ];
        right = [
          "SystemInfo"
          [
            "Clock"
            "Privacy"
            "Settings"
          ]
        ];
      };
      workspaces = {
        visibility_mode = "MonitorSpecific";
    };
  };
}