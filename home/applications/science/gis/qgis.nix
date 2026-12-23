{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.science.gis.qgis;
in {
  options.doom.home.apps.science.gis.qgis.enable = lib.mkEnableOption "QGIS";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.qgis
    ];
  };
}
