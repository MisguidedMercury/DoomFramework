{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.langs.cpp;
in {
  options.doom.home.apps.development.langs.cpp.enable =
    lib.mkEnableOption "C/C++ development support";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.clang-tools # Brain (clangd) + Janitor (clang-format)
    ];
  };
}
