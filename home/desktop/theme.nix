# One color scheme and font for all apps, through Stylix.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.desktop.theme;
in {
  imports = [inputs.stylix.homeModules.stylix];

  options.doom.home.desktop.theme = {
    enable = lib.mkEnableOption "one look for all apps";

    wallpaper = lib.mkOption {
      type = lib.types.path;
      default = ../../wallpapers/Rainnight.jpg;
      description = "Wallpaper on first login, and the picture on the lock screen.";
    };

    colors = lib.mkOption {
      type = lib.types.nullOr (lib.types.either lib.types.path lib.types.str);
      default = ../../configs/home/theme/rainnight.yaml;
      example = "catppuccin-mocha";
      description = ''
        Color scheme: a base16 file, or a name from https://tinted-theming.github.io/tinted-gallery/.
        `null` makes one from the wallpaper. That takes a while the first time.
      '';
    };
  };

  config = {
    stylix = {
      inherit (cfg) enable;
      overlays.enable = false; # not possible when Home Manager runs inside NixOS
      enableReleaseChecks = false; # Stylix and Home Manager both follow the newest version
      image = cfg.wallpaper;
      polarity = "dark";
      base16Scheme = lib.mkIf (cfg.colors != null) (
        if builtins.isString cfg.colors && !(lib.hasPrefix "/" cfg.colors)
        then "${pkgs.base16-schemes}/share/themes/${cfg.colors}.yaml"
        else cfg.colors
      );

      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Ice";
        size = 24;
      };

      icons = {
        enable = true;
        package = pkgs.papirus-icon-theme;
        dark = "Papirus-Dark";
        light = "Papirus-Light";
      };

      fonts = {
        monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font";
        };
        sansSerif = {
          package = pkgs.montserrat;
          name = "Montserrat";
        };
        serif = {
          package = pkgs.montserrat;
          name = "Montserrat";
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };
        sizes = {
          applications = 12;
          terminal = 13;
          desktop = 11;
          popups = 12;
        };
      };

      # These have their own design in home/desktop.
      targets = {
        gnome.enable = false;
        hyprland.enable = false;
        hyprlock.enable = false;
        i3.enable = false;
        river.enable = false;
        rofi.enable = false;
        sway.enable = false;
        swaync.enable = false;
        waybar.enable = false;
      };
    };
  };
}
