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
          "Tempo"
          "Privacy"
          "Settings"
        ]
      ];
    };
    
    # Configure SystemInfo properties separately here
    system_info = {
      indicators = [ "Cpu" "Memory" "Disk" "Temperature" ];
    };

    workspaces = {
      visibility_mode = "MonitorSpecific";
    };
  };
}
