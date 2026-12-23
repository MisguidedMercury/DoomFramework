{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.science.electronics.kicad;
in {
  options.doom.home.apps.science.electronics.kicad.enable = lib.mkEnableOption "Kicad";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.kicad
    ];
  };
}
