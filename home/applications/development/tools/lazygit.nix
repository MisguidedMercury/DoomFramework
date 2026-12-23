{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.development.tools.lazygit;
in {
  options.doom.home.apps.development.tools.lazygit.enable = lib.mkEnableOption "Lazygit, a terminal interface for Git";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.lazygit
    ];
  };
}
