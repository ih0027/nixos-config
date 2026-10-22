{ config, pkgs, ... }: {
  services.swayosd = {
    enable = false;
    # OSD Margin from the top edge (0.5 is screen center, 0.0 to 1.0)
    topMargin = 0.9;
    # Optional custom stylesheet path:
    # stylePath = "/etc/xdg/swayosd/style.css";
  };
}