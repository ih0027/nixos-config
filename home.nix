# /etc/nixos/home.nix
{ pkgs, ... }: {
  home.stateVersion = "25.11";

  home.packages = with pkgs; [  ];

#  programs.git = {
#    enable = true;
#    userName = "Alex Developer";
#    userEmail = "alex@example.com";
#  };
}
