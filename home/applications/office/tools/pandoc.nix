{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.tools.pandoc;
in {
  options.doom.home.apps.office.tools.pandoc.enable = lib.mkEnableOption "Pandoc";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.pandoc
    ];
  };
}
