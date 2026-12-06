{
  pkgs,
  ...
}:
{

  imports = [
    ./global # Gotta get the basics
    # ./features/games.nix
  ];

  programs.kitty = {
    themeFile = "Doom_One";
  };

  services.spotifyd = {
    settings = {
      # https://docs.spotifyd.rs/config/File.html#configuration-file
      global = {
        device_name = "bladerunner"; # TODO: replace with variable
      };
    };
  };

  wayland = {
    windowManager.sway = {
      config = rec {
        };
      };
    };
}
