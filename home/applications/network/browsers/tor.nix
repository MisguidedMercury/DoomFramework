{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.browsers.tor;
in {
  options.doom.home.apps.network.browsers.tor.enable = lib.mkEnableOption "Tor Browser";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.tor-browser
    ];
  };
}
