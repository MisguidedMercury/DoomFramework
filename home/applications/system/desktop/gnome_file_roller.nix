{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.desktop.gnome_file_roller;
  xdg = config.doom.home.environment.xdg;
in {
  options.doom.home.apps.system.desktop.gnome_file_roller = {
    enable = lib.mkEnableOption "Gnome file roller";
    defaultFor = lib.mkOption {
      type = lib.types.either lib.types.bool (lib.types.listOf lib.types.str);
      default = false;
      description = "Set File Roller as XDG default (`true` for archives, or a list of MIME groups/types with optional `!` exclusions).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.file-roller
    ];

    doom.home.environment.xdg.defaultApplications =
      xdg.mkMimeDefaults "org.gnome.FileRoller.desktop" ["archive"] cfg.defaultFor;
  };
}
