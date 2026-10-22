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
    
    system_info = {
      indicators = [ 
        "Cpu" 
        "Memory" 
        { Disk = "/"; } 
        "Temperature" 
      ];
      
      # Configure the Disk indicator format explicitly to percentage
      disk = {
        format = "Percentage";
      };
    };

    workspaces = {
      visibility_mode = "MonitorSpecific";
    };
  };
}
