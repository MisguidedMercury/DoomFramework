{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.transfer.parabolic;
in {
  options.doom.home.apps.network.transfer.parabolic.enable = lib.mkEnableOption "Youtube downloader";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.parabolic
    ];
  };
}
