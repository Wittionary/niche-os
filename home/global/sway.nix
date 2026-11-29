{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{

  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings = {
      # https://github.com/Alexays/Waybar/wiki/Configuration
      # https://github.com/Alexays/Waybar/blob/master/resources/config.jsonc
    };
    style = ''
      * {
         border: none;
         border-radius: 0;
         font-family: Source Code Pro, ibm-plex, DejaVu Sans;
      }
      window#waybar {
         background: #16191C;
         color: #AAB2BF;
      }
      #workspaces button {
        padding: 0 5px;
      }
      #workspaces button.focused,
      #workspaces button.active {
        color: #3EC1C1;
        background: #0F2E2E;
        border-bottom: 3px solid white;
      }


    '';
  };

  # WAYLAND --------------------------
  wayland = {
    systemd.target = "sway-session.target";
    windowManager.sway = {
      enable = true;
      config = rec {
        modifier = "Mod4"; # Mod4 = Win/Meta
        # Use kitty as default terminal
        terminal = "kitty";
        menu = "bemenu-run --center --ignorecase --line-height 28 --width-factor 0.4 --list 5 down --fixed-height --prompt '' --fn 'asdf 26' --fb '#1e1e2e' --ff '#cdd6f4' --nb '#1e1e2e' --nf '#cdd6f4' --tb '#1e1e2e' --hb '#f9e2af' --tf '#f38ba8' --hf '#1e1e2e' --af '#cdd6f4' --ab '#1e1e2e'";
        startup = [
          # Launch terminal on start
          { command = terminal; }
        ];

        keybindings = let
          modifier = config.wayland.windowManager.sway.config.modifier;
        in lib.mkOptionDefault {
          "${modifier}+d" = "exec ${config.wayland.windowManager.sway.config.terminal}";
          "${modifier}+Shift+q" = "kill";
          "${modifier}+Return" = "exec ${config.wayland.windowManager.sway.config.menu}";
          "${modifier}+x" = "move workspace to output next"; # do not work :/
          "${modifier}+Shift+l" = "exec swaylock";
          "F1" = "workspace number 1";
          "F2" = "workspace number 2";
          "F3" = "workspace number 3";
          "F4" = "workspace number 4";
          "F5" = "workspace number 5";
          "F6" = "workspace number 6";
          "${modifier}+F1" = "move window to workspace number 1";
          "${modifier}+F2" = "move window to workspace number 2";
          "${modifier}+F3" = "move window to workspace number 3";
          "${modifier}+F4" = "move window to workspace number 4";
          "${modifier}+F5" = "move window to workspace number 5";
          "${modifier}+F6" = "move window to workspace number 6";
        };

        defaultWorkspace = "workspace number 1";
        bars = [
          {
            position = "top";
            # https://docs.gtk.org/Pango/type_func.FontDescription.from_string.html#descrip
            fonts = {
              names = [
                "DejaVu Sans Mono"
                "Terminus"
              ];
              size = 16.0;
              style = "Bold Semi-Condensed";
            };
            # https://i3wm.org/docs/userguide.html#_colors
            colors = {
              background = "#0F2E2E";
            };
            # statusCommand = "while date +'%A, %b %d %I:%M%P'; do sleep 5; done";
            command = "waybar";
          }
        ];
        output = {
          "*" = {
            bg = "/home/witt/git/niche-os/wallpapers/flowers-desaturated.jpg stretch #236767"; # fallback color
          };
        };
        gaps.inner = 10;
      };
    };
  };

  programs.swaylock = {
    enable = true;
    settings = {
      # TODO: make un-ugly
      image = "/home/witt/git/niche-os/wallpapers/flowers-desaturated.jpg";
      scaling = "stretch";
      color = "809ABB";
      # font = TODO;
      font-size = 24;
      indicator-idle-visible = false; # circle shows when not typing
      indicator-radius = 100;
      line-color = "ffffff";
      line-caps-lock-color = "ff0000";
      show-failed-attempts = true;
      ignore-empty-password = true;

      inside-color = "676767ff";
      inside-clear-color = "1f1f1f";
      inside-ver-color = "898f89";
      inside-wrong-color = "8f4656";

      separator-color = "ffffffff";

      text-color = "efefef";
      text-ver-color = "898f89";
      text-wrong-color = "8f4656";
    };
  };
  systemd.user.services.swaylock = {
    Unit.Description = "Lock screen";
    Service.ExecStart = "${config.programs.swaylock.package}/bin/swaylock";
  };

  services.swayidle = {
    enable = true;
    events = {
      "before-sleep" = "${pkgs.swaylock}/bin/swaylock -f";
      "lock" = "lock";
    };
    timeouts = [
      { timeout = 15*60; command = "${pkgs.swaylock}/bin/swaylock -f"; }
      #{ timeout = 60*60; command = "${pkgs.systemd}/bin/systemctl suspend"; } # how do I make the server NOT suspend?
    ];
  };

  programs.wofi = {
    enable = true;
    settings = { # wofi(5)
      show = "run";
    };
    # https://github.com/calthejuggler/awesome-wofi/blob/main/themes/bluethink/style.css
#     style = ''
#       window {
#           font-family: "DejaVu Sans", "Font Awesome 5 Free";
#           margin: 0px;
#           border: 1px solid rgba(0, 0, 0, 0.9);
#           background-color: rgba(2, 13, 56, 0.6);
#           border-radius: 10px;
#       }
#
#       #input {
#           margin: 5px;
#           border: none;
#           color: #f8f8f2;
#           background-color: rgba(2, 18, 79, 0.6);
#       }
#
#       #inner-box {
#           margin: 5px;
#           border: none;
#           background-color: transparent;
#       }
#
#       #outer-box {
#           margin: 5px;
#           border: none;
#           background-color: transparent;
#       }
#
#       #scroll {
#           margin: 0px;
#           border: none;
#       }
#
#       #text {
#           margin: 5px;
#           border: none;
#           color: #c5c8c6;
#       }
#
#       #entry {
#           border: none;
#       }
#
#       #entry:focus {
#           border: none;
#       }
#
#       #entry:selected {
#           background-color: rgba(2, 18, 79, 0.6);
#           border-radius: 5px;
#           border: none;
#       }
#     '';
  };

  programs.bemenu = {
    enable = true;
    # see bemenu(1)
    settings = { # bemenu-run --center --ignorecase --line-height 28 --width-factor 0.4 --list 5 down --fixed-height --counter always --prompt "launch" --fn "asdf 26" --fb "#1e1e2e" --ff "#cdd6f4" --nb "#1e1e2e" --nf "#cdd6f4" --tb "#1e1e2e" --hb "#1e1e2e" --tf "#f38ba8" --hf "#f9e2af" --af "#cdd6f4" --ab "#1e1e2e"
      center = true;
      line-height = 28;
      prompt = "open sesame";
      ignorecase = true;
      fb = "#1e1e2e";
      ff = "#cdd6f4";
      nb = "#1e1e2e";
      nf = "#cdd6f4";
      tb = "#1e1e2e";
      hb = "#1e1e2e";
      tf = "#f38ba8";
      hf = "#f9e2af";
      af = "#cdd6f4";
      ab = "#1e1e2e";
      width-factor = 0.3;
      fixed-height = true;
    };
  };
}
