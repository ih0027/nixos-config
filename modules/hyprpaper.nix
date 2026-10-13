{ config, pkgs, ... }: 

let
  # Define your remote wallpapers here
  wallpaper1 = pkgs.fetchurl {
    url = "https://cdn.bingwalls.com/bing-wallpapers/GrizzlySwim_landscape.jpg";
    # You must provide a hash so Nix can verify the download. 
    # You can temporarily use lib.fakeHash or lib.fakeSha256 to find the correct hash.
    hash = "sha256-muwFe/e2dfFJlvFzOpXRX6Yb0BPyuDYLz6OyKyGIsPU="; 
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
