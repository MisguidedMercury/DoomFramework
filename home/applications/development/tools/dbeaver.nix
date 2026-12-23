{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.tools.dbeaver;
in {
  options.doom.home.apps.development.tools.dbeaver.enable = lib.mkEnableOption "Dbeaver";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.dbeaver-bin
    ];
  };
}
