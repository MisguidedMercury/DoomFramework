{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.wget;
in {
  options.doom.home.apps.system.shell.wget.enable = lib.mkEnableOption "Wget";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.wget
    ];
  };
}
