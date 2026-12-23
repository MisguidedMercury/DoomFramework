{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.desktop.tools.awww;
in {
  options.doom.home.desktop.tools.awww = {
    enable = lib.mkEnableOption "awww";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.awww
    ];
  };
}
