# Edit this gonfiguration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{ config, pkgs, lib, ... }:
#Configure secure boot
let
  sources = import ./lon.nix;
  lanzaboote = import sources.lanzaboote {
    inherit pkgs;
  };
in

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix

      #Include config file modules
      ./configModules/dnscrypt.nix
      
      
	#<home-manager/nixos>
	lanzaboote.nixosModules.lanzaboote
    ];

    # Overrides testing to allow building
  nixpkgs.overlays = [
    (final: prev: {
      udiskie = prev.udiskie.overrideAttrs (oldAttrs: {
        doCheck = false;
      });
    })
  ];

  boot.loader.systemd-boot.enable = lib.mkForce false;

boot.lanzaboote = {
  enable = true;
  pkiBundle = "/var/lib/sbctl";
};

  # Use the systemd-boot EFI boot loader.
#  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  #Enable hardware network acceleration
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true; # Required for 32-bit Steam and Proton games

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  #Enable bluetooth
  hardware.bluetooth.enable = true; 
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  #Pipewire audio stuff
  services.pipewire = {
  enable = true;
  alsa.enable = true;
  pulse.enable = true;
};

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."ihershhorn" = {
    isNormalUser = true;
    description = "Isaac Hershhorn";
    extraGroups = [ "networkmanager" "wheel" "input" "video" ];
    packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  
  #Enable nix command and flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  #Set up hyprland twm
programs.hyprland = {
    enable = true;

   #Enable xwayland support
    xwayland.enable = true;
    withUWSM = true; #TODO possibly re-enable if I can figure it out 
 };

environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
};

#Enable fish
programs.fish.enable = true;
users.users.ihershhorn.shell = pkgs.fish;

#home manager config
#home-manager.useGlobalPkgs = true;
#home-manager.useUserPackages = true;

#home-manager.users.ihershhorn = import ./home.nix;

environment.systemPackages = with pkgs; [
    sbctl #Used for secure boot config    
    lon
    eza #ls replacement
    dig
    jq # Used for multi monitor script

    #Used to configure hyprland from configuration.nix
    home-manager

   #Packages for desktop environment
    kitty
    nemo
    hyprlauncher
    swayosd

    grim   #Screen capture tool
    slurp    #Region selector for screenshots
    swappy # Editor for screenshots
    wl-clipboard  #Terminal clipboard manager
    libnotify  #Sends notifications to mako

    playerctl  #Audio manager
    pavucontrol #More audio management
    brightnessctl #Brightness manager
    hyprpaper   #Wallpaper
    hyprlock # Manages lock screen

    #Web
    librewolf
    chromium

    #Development
    git
    vscode
    nixfmt
    openssl
    (pkgs.python3.withPackages (python-pkgs: with python-pkgs; [
      # select Python packages here
      dbus-python
      openssl

      #Pkgs for uwrt
      opencv
      numpy
      torch
      ultralytics
      pyyaml
    ]))
    direnv
    gnumake
    gdb
    just
    tree

    #School
    libreoffice
    gcc
    hunspell
    hunspellDicts.en-us

    #Fun
    steam
    ryubing #ryujinx
    asciiquarium
    fastfetch

    #Command to automate rebuilding
    (writeShellScriptBin "nix-switch" ''
    # Navigate to your config directory
    cd "$HOME/nixos-config" || exit 1

    echo "Running NixOS Rebuild..."
    if sudo nixos-rebuild switch --flake ./; then
      echo "Committing changes..."
      
      # Extract the active generation number (e.g., "generation 42")
      current_gen=$(nixos-rebuild list-generations | grep current | awk '{print "Gen " $1}')
      timestamp=$(date '+%Y-%m-%d %H:%M')
      
      git add .

      # Check argument for stability status
      case "$1" in
        stable|--stable|-s)
          git commit --allow-empty -m "[STABLE] - $current_gen ($timestamp)"
          ;;
        *)
          if ! git diff --cached --quiet; then
            git commit -m "$current_gen ($timestamp)"
          else
            echo "No changes detected. Skipping commit."
          fi
          ;;
      esac
    else
      echo "Rebuild failed. Commit aborted."
      exit 1
    fi
  '')

  #Command to automate rolling back configs
  (writeShellScriptBin "nix-rollback" ''
  # Navigate to your config directory
  cd "$HOME/nixos-config" || exit 1

  echo "Searching for the last stable configuration..."

  # Find the most recent commit with STABLE in its message
  stable_commit=$(git log --all --grep='STABLE' -i -n 1 --format='%H')

  if [ -z "$stable_commit" ]; then
    echo "No stable commit found. Aborting."
    exit 1
  fi

  echo "Found stable commit:"
  git log -1 --format='%h %s' "$stable_commit"

  # Restore the configuration to that commit
  echo "Rolling back configuration..."
  git reset --hard "$stable_commit" || exit 1

  echo "Rebuilding NixOS..."
  if sudo nixos-rebuild switch --flake ./; then
    echo "Rollback successful"
  else
    echo "Rebuild failed. Your Git config is still at the stable commit."
    exit 1
  fi
'')

#Command to automate cleaning up and removing old generations
  (writeShellScriptBin "nix-cleanup" ''
    #delete old generations
    sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations +5
    #Run garbage collection and remove old generations
    nix-collect-garbage --delete-older-than 14d
'')
 ];

programs.nix-ld.enable = true;
programs.nix-ld.libraries = with pkgs; [
  # Add any common dynamic libraries you need here
  stdenv.cc.cc.lib
  zlib
];

#Enable fingerprint login
services.fprintd.enable = true;

#Enable other packages
programs.nm-applet.enable = true;

#Config for nemo
services.gvfs.enable = true;

#Automate store optimization and garbage collection
nix.optimise.automatic = true;
nix.gc = {
  automatic = true;
  dates = "weekly";
  options = "--delete-older-than 30d";
};

#Configure swap and hibernate
swapDevices = [{
  device = "/var/lib/swapfile";
  size = 32 * 1024;
}];

programs.direnv = {
  enable = true;
  nix-direnv.enable = true;
};

#Steam stuff
programs.steam.gamescopeSession.enable = true;
programs.gamescope.enable = true; 

#Scroll direction
# Enable libinput driver
services.libinput.enable = true;

# Enable natural (reverse) scrolling for touchpads
services.libinput.touchpad.naturalScrolling = false;

# Optional: Enable natural scrolling for standard mice as well
services.libinput.mouse.naturalScrolling = true;

#Required for ashell to read power info
services.upower.enable = true;

#Required for hyprlock
security.pam.services.hyprlock = {};

#Required for dolphin
# Put this in your system configuration.nix, NOT home.nix
xdg.portal = {
  enable = true;
  extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
};

#Make home manager auto back up
home-manager.backupFileExtension = "bak";

#Used for usb drives
services.udisks2.enable = true;

# Ensure system binaries like fish can be invoked by FHS-dependent apps
services.envfs.enable = true; 

#Install fonts
fonts.packages = with pkgs; [
  corefonts
];

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
