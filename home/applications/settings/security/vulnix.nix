{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.settings.security.vulnix;
in {
  options.doom.home.apps.settings.security.vulnix = {
    enable = lib.mkEnableOption "Vulnix vulnerability scanner";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.vulnix
    ];
  };
}
