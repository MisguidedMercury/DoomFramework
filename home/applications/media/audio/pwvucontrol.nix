{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.media.audio.pwvucontrol;
in {
  options.doom.home.apps.media.audio.pwvucontrol.enable = lib.mkEnableOption "Pwvucontrol";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.pwvucontrol
    ];
  };
}
