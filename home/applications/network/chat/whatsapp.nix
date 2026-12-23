{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.chat.whatsapp;
in {
  options.doom.home.apps.network.chat.whatsapp.enable = lib.mkEnableOption "Whatsapp";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.zapzap
    ];
  };
}
