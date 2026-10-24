{ pkgs, ... }:

{
  # 1. Install Dolphin and supporting KDE framework packages
  home.packages = with pkgs; [
    # Always use kdePackages for the modern Qt6 / Plasma 6 stack
    kdePackages.dolphin
    kdePackages.kio-extras                 
    kdePackages.kdegraphics-thumbnailers   
    kdePackages.ffmpegthumbs               
    
    # Core additions
    kdePackages.ark                      
    kdePackages.gwenview                 
    pipewire
    kdePackages.konsole
    
    # 🌟 CRITICAL FOR ICONS IN WAYLAND: Explicitly install the icon assets 
    # alongside qt6ct styling packages
    kdePackages.breeze-icons
    kdePackages.qt6ct
    libsForQt5.qt5ct
  ];

  # 2. Set environment variables so Qt6 apps scale, style, and track fallback binaries
  home.sessionVariables = {
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_AUTO_SCREEN_SCALE_FACTOR = "1";
    
    # 🌟 TELL QT WHERE TO LOOK FOR THE THEME AND ICONS
    QT_QPA_PLATFORMTHEME = "qt6ct";
    
    # 🌟 NIXOS FIX: Direct Dolphin directly to the nix-profile icon paths
    XDG_DATA_DIRS = "$HOME/.nix-profile/share:$XDG_DATA_DIRS";
  };

  # 3. Handle file associations and XDG settings (Keep this section exactly as you had it)
  xdg = {
    enable = true;
    mimeApps = {
      enable = true;
      defaultApplications = { "inode/directory" = [ "org.kde.dolphin.desktop" ]; };
    };
    configFile."menus/applications.menu".source = 
      "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
  };

  # 4. Configure Qt styling so Dolphin maps themes via qt6ct
  qt = {
    enable = true;
    platformTheme.name = "qt6ct"; 
  };
}
