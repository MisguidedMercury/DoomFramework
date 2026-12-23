{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.core.sqlite;
in {
  options.doom.home.apps.system.core.sqlite.enable = lib.mkEnableOption "SQLite support";

  config = lib.mkIf cfg.enable {
    home.packages = [
      # SQLite
      pkgs.sqlite

      # LSP
      pkgs.sqls
    ];
  };
}
