{
  pkgs,
  ...
}:
{

  imports = [
    ./sway.nix
  ];

  services.xserver = {
    enable = true;

    # Configure keymap
    xkb.layout = "us";
    xkb.variant = "";
  };

  services.displayManager.regreet = {
    enable = true;
    theme.name = "Adwaita";
    cursorTheme.name = "Adwaita";
    settings = {
      skip_selection = true;
      background = {
        path = "/home/witt/git/niche-os/wallpapers/stray-napping-endgame.png";
      };
      GTK = {
        application_prefer_dark_theme = true;
      };

    };
  };

  environment.systemPackages = with pkgs; [
    regreet
  ];

  fonts.packages = with pkgs; [
    ibm-plex
    source-code-pro
    font-awesome
  ];

  services.upower = {
    enable = true;

  };
}
