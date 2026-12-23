{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.gaming.tools.protonplus;
in {
  options.doom.home.apps.gaming.tools.protonplus.enable = lib.mkEnableOption "ProtonPlus, which installs extra Proton versions for Steam";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.protonplus
    ];
  };
}
