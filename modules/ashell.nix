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

    custom_modules = [
      {
        name = "CustomRAM";
        # Emits a compact JSON string line every 5 seconds
        listen_cmd = ''
          while true; do 
            free -g | awk '/Mem:/ {printf "{\"text\": \"   %.1f/%.1f GiB\"}\n", \$3, \$2}'; 
            sleep 5; 
          done
        '';
      }
      {
        name = "CustomDisk";
        # Emits a compact JSON string line every 30 seconds
        listen_cmd = ''
          while true; do 
            df -h / | awk '/\// {printf "{\"text\": \"   %s/%s\"}\n", \$3, \$2}'; 
            sleep 30; 
          done
        '';
      }
    ];
  };
}
