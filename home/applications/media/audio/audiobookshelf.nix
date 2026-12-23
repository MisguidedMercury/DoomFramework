{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.media.audio.audiobookshelf;
in {
  options.doom.home.apps.media.audio.audiobookshelf.enable = lib.mkEnableOption "Audiobookshelft reader";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.audiobookshelf
    ];
  };
}
