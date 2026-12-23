{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.desktop.wms.river;
in {
  options.doom.desktop.wms.river = {
    enable = lib.mkEnableOption "River dynamic tiling Wayland compositor";
  };

  config = lib.mkIf cfg.enable {
    programs.river-classic.enable = true;

    doom.desktop.portals.xdg = {
      extraPortals = [pkgs.xdg-desktop-portal-wlr];
      sessions.river = ["wlr"];
    };
  };
}
