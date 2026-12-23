{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.media.video.kdenlive;
in {
  options.doom.home.apps.media.video.kdenlive.enable = lib.mkEnableOption "Kdenlive";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.kdePackages.kdenlive
    ];
  };
}
