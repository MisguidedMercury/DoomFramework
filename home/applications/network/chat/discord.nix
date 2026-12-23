{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.network.chat.discord;
in {
  options.doom.home.apps.network.chat.discord.enable = lib.mkEnableOption "Discord";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.discord
    ];
  };
}
