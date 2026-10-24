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
    kdePackages.breeze-icons
  ];

  # 2. Set environment variables so Qt6 apps scale and style correctly in Hyprland
  home.sessionVariables = {
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_AUTO_SCREEN_SCALE_FACTOR = "1";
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
    platformTheme.name = "kvantum"; # Or use "qtct" if you manage styling via qt6ct
    style.name = "kvantum";
  };
}
