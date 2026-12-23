{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.transfer.gnome_torrents;
in {
  options.doom.home.apps.network.transfer.gnome_torrents.enable = lib.mkEnableOption "Gnome torrents";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.fragments
    ];
  };
}
