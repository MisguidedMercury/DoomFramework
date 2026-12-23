{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.tree;
in {
  options.doom.home.apps.system.shell.tree.enable = lib.mkEnableOption "Tree";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.tree
    ];
  };
}
