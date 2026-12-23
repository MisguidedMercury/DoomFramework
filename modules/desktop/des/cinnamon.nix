{
  config,
  lib,
  ...
}: let
  cfg = config.doom.desktop.des.cinnamon;
in {
  options.doom.desktop.des = {
    cinnamon.enable = lib.mkEnableOption "Cinnamon desktop environment";
  };

  config = lib.mkIf cfg.enable {
    services.xserver = {
      enable = true;
      desktopManager.cinnamon.enable = true;
    };
  };
}
