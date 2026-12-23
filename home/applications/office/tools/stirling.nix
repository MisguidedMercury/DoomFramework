{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.tools.stirling;
in {
  options.doom.home.apps.office.tools.stirling.enable = lib.mkEnableOption "Stirling";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.stirling-pdf-desktop
    ];
  };
}
