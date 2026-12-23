{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.media.video.netflix;
in {
  options.doom.home.apps.media.video.netflix.enable = lib.mkEnableOption "Netflix";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.netflix
    ];
  };
}
