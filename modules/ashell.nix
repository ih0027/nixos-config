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
      
      # Set Memory format to display used/total GB
      memory = {
        format = "Fraction";
      };

      # Set Disk format to display used/total GB
      disk = {
        format = "Fraction";
      };
    };

    workspaces = {
      visibility_mode = "MonitorSpecific";
    };
  };
}
