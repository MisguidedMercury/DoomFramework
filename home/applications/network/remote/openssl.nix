{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.remote.openssl;
in {
  options.doom.home.apps.network.remote.openssl.enable = lib.mkEnableOption "Openssl";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.openssl
    ];
  };
}
