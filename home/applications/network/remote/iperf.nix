{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.remote.iperf;
in {
  options.doom.home.apps.network.remote.iperf.enable = lib.mkEnableOption "Iperf";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.iperf
    ];
  };
}
