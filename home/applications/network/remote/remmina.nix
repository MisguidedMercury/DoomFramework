{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.remote.remmina;
in {
  options.doom.home.apps.network.remote.remmina.enable = lib.mkEnableOption "Remmina VNC";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.remmina
    ];
  };
}
