{ config, pkgs, ... }: {
  programs.fish = {
  enable = true;

  loginShellInit = ''
    if test -z "$DISPLAY" -a "$XDG_VTNR" = 1; exec start-hyprland; end
  '';

  # Native Key-Value Aliases (Nix automatically generates these safely)
  shellAliases = {
    clear = "printf '\\033[2J\\033[3J\\033[1;1H'";
    celar = "printf '\\033[2J\\033[3J\\033[1;1H'";
    claer = "printf '\\033[2J\\033[3J\\033[1;1H'";
    pamcan = "pacman";
    q = "qs -c ii";
  };

  # Scripting, conditional logic, and functions
  # NixOS wraps this inside an 'if status is-interactive' block automatically!
  interactiveShellInit = ''
    function fish_greeting
    end

    # Starship integration
    # function starship_transient_prompt_func
    #     starship module character
    # end
    # if test "$TERM" != "linux"
    #     starship init fish | source
    #     enable_transience
    # end
    
    # Colors
    if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
        cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    end

    # Conditional Term-dependent Aliases
    if test "$TERM" != "linux"
        alias ls 'eza --icons=auto'
    end
    
    if test "$TERM" = "xterm-kitty"
        alias ssh 'kitten ssh'
    end
    #Display system info 
    fastFetch
  '';
};

}