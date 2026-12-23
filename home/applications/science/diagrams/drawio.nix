{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.science.diagrams.drawio;
in {
  options.doom.home.apps.science.diagrams.drawio.enable = lib.mkEnableOption "DrawIO";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.drawio
    ];
  };
}
