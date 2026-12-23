{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.langs.nix;
in {
  options.doom.home.apps.development.langs.nix.enable = lib.mkEnableOption "Nix support";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.nix
      pkgs.nixd # LSP
      pkgs.nil # LSP
      pkgs.alejandra # Formatter
      pkgs.statix # Linter
      pkgs.deadnix # Linter
    ];
  };
}
