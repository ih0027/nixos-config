{ pkgs, ... }:

{
  # 1. Install Dolphin and supporting KDE framework packages
  home.packages = with pkgs; [
    # Always use kdePackages for the modern Qt6 / Plasma 6 stack
    kdePackages.dolphin
    kdePackages.kio-extras                 # Enables network shares, MTP, and advanced protocols
    kdePackages.kdegraphics-thumbnailers   # Image thumbnails (PNG, JPEG, etc.)
    kdePackages.ffmpegthumbs               # Video thumbnails
    
    # Optional but highly recommended additions:
    kdePackages.ark                      # Extraction / compression integration
    kdePackages.gwenview                 # Native KDE image viewer
    pipewire
    kdePackages.konsole
    kdePackages.breeze-icons             # Provided here, but explicitly selected via session variables below
    
    # REQUIRED: Install Kvantum package so the qt theme backend exists
    kdePackages.qtstyleplugin-kvantum    
  ];

  # 2. Set environment variables so Qt6 apps scale, style, and find icons correctly in Hyprland
  home.sessionVariables = {
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_AUTO_SCREEN_SCALE_FACTOR = "1";
    
    # FORCE Dolphin to look for the breeze icon pack
    XDG_DATA_DIRS = "$XDG_DATA_DIRS:${pkgs.kdePackages.breeze-icons}/share";
  };

  # 3. Handle file associations and XDG settings
  xdg = {
    enable = true;
    
    # Set Dolphin as your default file manager
    mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = [ "org.kde.dolphin.desktop" ];
      };
    };

    # Symlink the application menu so Dolphin can find your installed apps outside of Plasma
    configFile."menus/applications.menu".source = 
      "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
  };

  # 4. Configure Qt styling so Dolphin doesn't look completely unstyled
  qt = {
    enable = true;
    platformTheme.name = "kvantum"; # Now works since kdePackages.qtstyleplugin-kvantum is in home.packages
    style.name = "kvantum";
  };
}
