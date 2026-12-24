{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.gaming.launchers.heroic;
in {
  options.doom.home.apps.gaming.launchers.heroic.enable =
    lib.mkEnableOption "Heroic Games Launcher (Epic Games, GOG, Amazon)";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.heroic
    ];
  };
}
