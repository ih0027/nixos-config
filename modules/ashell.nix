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
      
      memory = {
        format = "Fraction";
      };

      disk = {
        format = "Fraction";
      };
    };

    workspaces = {
      visibility_mode = "MonitorSpecific";
    };
  };
}
