{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.remote.dnsutils;
in {
  options.doom.home.apps.network.remote.dnsutils.enable = lib.mkEnableOption "Dnsutils";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.dnsutils
    ];
  };
}
