{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.tools.ghostscript;
in {
  options.doom.home.apps.office.tools.ghostscript.enable = lib.mkEnableOption "Ghostscript";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.ghostscript # ghostscript
    ];
  };
}
