{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.langs.nginx;
in {
  options.doom.home.apps.development.langs.nginx.enable = lib.mkEnableOption "Nginx support";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.nginx-language-server # LSP
    ];
  };
}
