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

    # Force explicit top-level TOML array table name: [[custom_module]]
    "custom_module" = [
      {
        name = "CustomRAM";
        # Standard one-line terminal stream with string escaped quotes
        listen_cmd = "while true; do free -g | awk '/Mem:/ {printf \"{\\\"text\\\": \\\"   %.1f/%.1f GiB\\\"}\\n\", \\$3, \\$2}'; sleep 5; done";
      }
      {
        name = "CustomDisk";
        # Standard one-line terminal stream with string escaped quotes
        listen_cmd = "while true; do df -h / | awk '/\\// {printf \"{\\\"text\\\": \\\"   %s/%s\\\"}\\n\", \\$3, \\$2}'; sleep 30; done";
      }
    ];
  };
}
