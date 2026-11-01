# /etc/nixos/home.nix
{ pkgs, lib, ... }: {
  imports = [
    #Shell imports
    ./modules/desktop-environment/shell/starship.nix
    ./modules/desktop-environment/shell/fish.nix

    #Util software imports
    ./modules/desktop-environment/utils/dolphin.nix

    #Imports to manage multi-monitor setups
    ./modules/desktop-environment/multi-monitor/kanshi.nix # Handles monitor switching when docked
    #./modules/desktop-environment/multi-monitor/panel-watcher.nix
    ./modules/desktop-environment/multi-monitor/hypr-monitor-manager.nix

    #Imports for desktop
    ./modules/desktop-environment/hyprpaper.nix
    ./modules/desktop-environment/ashell.nix
    ./modules/desktop-environment/rofi.nix
    ./modules/desktop-environment/swayosd.nix
    ./modules/desktop-environment/hyprland.nix
  ];
  
  home.stateVersion = "25.11";

  home.packages = with pkgs; [ 
    font-awesome
    nerd-fonts.jetbrains-mono 
   ];


  fonts.fontconfig.enable = true;

  #Cursor config
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    name = "Bibata-Modern-Classic";
    package = lib.mkForce pkgs.bibata-cursors; # Installs the package automatically
    size = 24;
  };

  #Usb drive config
  services.udiskie = {
    enable = true;
    settings = {
        # workaround for
        # https://github.com/nix-community/home-manager/issues/632
        program_options = {
            # replace with your favorite file manager
            file_manager = "${pkgs.kdePackages.dolphin}/bin/dolphin";
        };
    };
};


  # programs.git = {
  #   enable = true;
  #   userName = "Alex Developer";
  #   userEmail = "alex@example.com";
  # };

} 
