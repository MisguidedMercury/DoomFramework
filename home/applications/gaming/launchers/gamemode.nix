{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.gaming.launchers.gamemode;
in {
  options.doom.home.apps.gaming.launchers.gamemode.enable = lib.mkEnableOption "Gamemode";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.gamemode
    ];
  };
}
