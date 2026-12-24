{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.desktop.dolphin;
  xdg = config.doom.home.environment.xdg;
in {
  options.doom.home.apps.system.desktop.dolphin = {
    enable = lib.mkEnableOption "Dolphin file manager";
    defaultFor = lib.mkOption {
      type = lib.types.either lib.types.bool (lib.types.listOf lib.types.str);
      default = false;
      description = "Set Dolphin as XDG default (`true` for directories, or a list of MIME groups/types with optional `!` exclusions).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.kdePackages.dolphin
    ];

    doom.home.environment.xdg.defaultApplications =
      xdg.mkMimeDefaults "org.kde.dolphin.desktop" ["fileManager"] cfg.defaultFor;
  };
}
