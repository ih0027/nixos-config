{ config, pkgs, ... }: 

let
  # Your list of files in the [[url, hash]] format
  fileList = [
    [ "https://github.com/newmanls/rofi-themes-collection/raw/refs/heads/master/themes/spotlight-dark.rasi" "sha256-z+ZM0oTo2Lym0a4xReAPArdQKtpwPk9FDMnuCh57ZMI=" ]
    [ "https://github.com/newmanls/rofi-themes-collection/raw/refs/heads/master/themes/rounded-gray-dark.rasi" "sha256-Xv0PN5tP7/WDPl47HEz23XtdednpksTRPkOggb+/x0w="]
  ];

  # Define the folder inside your home directory where files should go
  targetFolder = ".config/rofi/themes";

  # Helper function to convert a single URL/Hash pair into a Home Manager attribute
  mkFileAttribute = pair:
    let
      url = builtins.elemAt pair 0;
      sha256 = builtins.elemAt pair 1;
      filename = builtins.baseNameOf url;
    in
    {
      name = "${targetFolder}/${filename}";
      value = {
        source = pkgs.fetchurl {
          inherit url sha256;
        };
      };
    };

  # Convert the list into an attribute set that home.file expects
  downloadedFiles = builtins.listToAttrs (builtins.map mkFileAttribute fileList);
in
{
  # Place both the dynamic list and the explicit template inside the home.file block
  home.file = downloadedFiles // {
    "${targetFolder}/template/rounded-template.rasi".source = pkgs.fetchurl {
      url = "https://github.com/newmanls/rofi-themes-collection/raw/refs/heads/master/themes/template/rounded-template.rasi";
      sha256 = "sha256-145Dgz+b4cOWUgMD+uPH7FizEHZ5l+G+FduEn9cr82Y="; # Swap with pre-fetched hash
    };
  };

  # Rofi configuration block
  programs.rofi = {
    enable = true;
    theme = ".config/rofi/themes/rounded-gray-dark.rasi";
    plugins = [ pkgs.rofi-calc ];
  };
}
