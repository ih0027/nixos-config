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
      
      # Correct format key name for Disk
      disk = {
        display_type = "Fraction";
      };

      # Set Memory to display using the GiB amount format
      memory = {
        display_type = "Amount";
      };
    };

    workspaces = {
      visibility_mode = "MonitorSpecific";
    };
  };
}
