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
        # Replaced "SystemInfo" with your two new custom modules
        "CustomRAM"
        "CustomDisk"
        [
          "Tempo"
          "Privacy"
          "Settings"
        ]
      ];
    };

    workspaces = {
      visibility_mode = "MonitorSpecific";
    };

    # Define custom modules inside the `custom_modules` array block
    custom_modules = [
      {
        name = "CustomRAM";
        # Periodically grabs used/total GiB every 5 seconds
        listen_cmd = ''
          while true; do 
            free -g | awk '/Mem:/ {printf "   %.1f/%.1f GiB\n", \$3, \$2}'; 
            sleep 5; 
          done
        '';
      }
      {
        name = "CustomDisk";
        # Periodically grabs used/total GB for root every 30 seconds
        listen_cmd = ''
          while true; do 
            df -h / | awk '/\// {printf "   %s/%s\n", \$3, \$2}'; 
            sleep 30; 
          done
        '';
      }
    ];
  };
}
