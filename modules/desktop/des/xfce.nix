{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.doom.desktop.des.xfce;
in {
  options.doom.desktop.des = {
    xfce.enable = lib.mkEnableOption "XFCE feature set";
  };

  config = lib.mkIf cfg.enable {
    services.xserver = {
      enable = true;
      desktopManager.xfce.enable = true;
    };
  };
}
