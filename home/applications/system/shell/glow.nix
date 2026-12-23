{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.glow;
in {
  options.doom.home.apps.system.shell.glow.enable = lib.mkEnableOption "Glow";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.glow
    ];
  };
}
