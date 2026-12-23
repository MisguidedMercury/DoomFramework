{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.media.video.obs;
in {
  options.doom.home.apps.media.video.obs.enable = lib.mkEnableOption "OBS";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.obs-studio
    ];
  };
}
