{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.network.remote.speedtest;
in {
  options.doom.home.apps.network.remote.speedtest.enable = lib.mkEnableOption "the Ookla speed test (`speedtest`)";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.ookla-speedtest
    ];
  };
}
