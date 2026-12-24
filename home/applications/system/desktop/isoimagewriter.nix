{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.system.desktop.isoimagewriter;
in {
  options.doom.home.apps.system.desktop.isoimagewriter.enable =
    lib.mkEnableOption "KDE ISO Image Writer, which writes ISO files to USB drives";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.kdePackages.isoimagewriter
    ];
  };
}
