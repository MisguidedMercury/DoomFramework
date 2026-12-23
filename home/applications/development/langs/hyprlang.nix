{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.langs.hyprlang;
in {
  options.doom.home.apps.development.langs.hyprlang.enable =
    lib.mkEnableOption "Hyprlang (Hyprland config) language server";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.hyprls # LSP
    ];
  };
}
