{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.virtualization.kontainer;
in {
  options.doom.home.apps.system.virtualization.kontainer.enable = lib.mkEnableOption "kontainer";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.kontainer
    ];
  };
}
