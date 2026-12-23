{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.langs.yaml;
in {
  options.doom.home.apps.development.langs.yaml.enable = lib.mkEnableOption "YAML support";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.yaml-language-server
      pkgs.prettierd
    ];
  };
}
