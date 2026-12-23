{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.docs.marktext;
in {
  options.doom.home.apps.office.docs.marktext.enable = lib.mkEnableOption "Marktext";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.marktext
    ];
  };
}
