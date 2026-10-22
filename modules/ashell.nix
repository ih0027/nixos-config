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
        {
          indicators = [ "Cpu" "Memory" "Disk" "Temperature" ];
        }
        "Tempo"
        "Privacy"
        "Settings"
      ];
    };
    workspaces = {
      visibility_mode = "MonitorSpecific";
    };
  };
}
