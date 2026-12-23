{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.chat.tut;
in {
  options.doom.home.apps.network.chat.tut = {
    enable = lib.mkEnableOption "tut";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.tut
    ];
  };
}
