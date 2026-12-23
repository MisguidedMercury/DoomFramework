{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.media.video.anime;
in {
  options.doom.home.apps.media.video.anime.enable = lib.mkEnableOption "Ani CLI";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.ani-cli
    ];
  };
}
