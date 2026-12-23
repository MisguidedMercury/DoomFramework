{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.readers.calibre;
in {
  options.doom.home.apps.office.readers.calibre.enable = lib.mkEnableOption "Epub reader";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.calibre
    ];
  };
}
