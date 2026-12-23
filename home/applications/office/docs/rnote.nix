{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.docs.rnote;
in {
  options.doom.home.apps.office.docs.rnote.enable = lib.mkEnableOption "Rnote";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.rnote
    ];
  };
}
