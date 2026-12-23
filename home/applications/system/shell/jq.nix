{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.jq;
in {
  options.doom.home.apps.system.shell.jq.enable = lib.mkEnableOption "Jq";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.jq
    ];
  };
}
