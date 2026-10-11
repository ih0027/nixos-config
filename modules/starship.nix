{ config, pkgs, ... }: 
{

  programs.starship = {
  enable = false;
  enableFishIntegration = false; 
  
  # Configuration options translated from starship.toml
  settings = {
    add_newline = false;

    # A classic, clean format: directory followed by git and the prompt character
    format = "$username$hostname$directory$git_branch$git_status$character";

    directory = {
      style = "bold cyan";
      truncation_length = 3;
      truncation_symbol = "…/";
    };

    character = {
      success_symbol = "[❯](bold green) ";
      error_symbol = "[❯](bold red) ";
    };

    git_branch = {
      symbol = "🌱 ";
      style = "bold purple";
      format = "on [$symbol$branch]($style) ";
    };

    # Disable all the noisy programming language and environment modules
    nodejs.disabled = true;
    python.disabled = true;
    rust.disabled = true;
    golang.disabled = true;
    package.disabled = true;
    aws.disabled = true;
    docker_context.disabled = true;
  };
};


}