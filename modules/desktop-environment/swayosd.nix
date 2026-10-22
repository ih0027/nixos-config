{ config, pkgs, ... }: {
  services.swayosd = {
  enable = true;
  # OSD Margin from the top edge, 0.5 would be the screen center. May be from 0.0 - 1.0.
  topMargin = 0.9;
  # For a custom stylesheet file.
  #stylePath = "/etc/xdg/swayosd/style.css";
};
}