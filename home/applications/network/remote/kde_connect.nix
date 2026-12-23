{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.network.remote.kde_connect;
in {
  options.doom.home.apps.network.remote.kde_connect.enable = lib.mkEnableOption "kde connect for phone pairing.";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.scrcpy
    ];
    services.kdeconnect.enable = true;
  };
}
