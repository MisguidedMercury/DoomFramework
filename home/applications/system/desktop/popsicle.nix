{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.system.desktop.popsicle;
in {
  options.doom.home.apps.system.desktop.popsicle.enable = lib.mkEnableOption "Popsicle, which writes ISO files to USB drives";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.popsicle
    ];
  };
}
