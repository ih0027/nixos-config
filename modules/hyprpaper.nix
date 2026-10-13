{ config, pkgs, ... }: 

let
  # Define your remote wallpapers here
  wallpaper1 = pkgs.fetchurl {
    url = "https://4kwallpapers.com/images/walls/thumbs_3t/9621.jpg";
    # You must provide a hash so Nix can verify the download. 
    # You can temporarily use lib.fakeHash or lib.fakeSha256 to find the correct hash.
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="; 
  };

#  wallpaper2 = pkgs.fetchurl {
#    url = "https://example.com";
#    hash = "sha256-BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=";
#  };
in
{
  services.hyprpaper = {
    enable = true;
    settings = {
      # Use "${variable}" to pass the Nix store path to hyprpaper
      preload = [
        "${wallpaper1}"
#        "${wallpaper2}"
      ];
      
      wallpaper = [
        {
          monitor = "";
          path = "${wallpaper1}"; 
        }
      ];
    };
  };
}
