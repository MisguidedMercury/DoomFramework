{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.development.langs.swift;
in {
  options.doom.home.apps.development.langs.swift.enable = lib.mkEnableOption "Swift compiler and language server";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.swift
      pkgs.sourcekit-lsp
    ];
  };
}
