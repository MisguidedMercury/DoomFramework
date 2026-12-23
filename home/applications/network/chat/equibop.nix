{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.network.chat.equibop;
in {
  options.doom.home.apps.network.chat.equibop.enable = lib.mkEnableOption "Equibop, a Discord client with plugins";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.equibop
    ];
  };
}
