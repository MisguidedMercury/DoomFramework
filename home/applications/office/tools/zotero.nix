{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.tools.zotero;
in {
  options.doom.home.apps.office.tools.zotero.enable = lib.mkEnableOption "zotero";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.zotero
    ];
  };
}
