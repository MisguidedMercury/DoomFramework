{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.curl;
in {
  options.doom.home.apps.system.shell.curl.enable = lib.mkEnableOption "Curl";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.curl
    ];
  };
}
