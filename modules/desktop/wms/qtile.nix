{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.desktop.wms.qtile;
in {
  options.doom.desktop.wms.qtile = {
    enable = lib.mkEnableOption "Qtile, a tiling window manager in Python, on Wayland";
  };

  config = lib.mkIf cfg.enable {
    # The option is below "xserver", but this also installs the Wayland session.
    services.xserver.windowManager.qtile.enable = true;

    programs.xwayland.enable = true; # for apps that only know X11

    doom.desktop.portals.xdg = {
      extraPortals = [pkgs.xdg-desktop-portal-wlr];
      sessions.qtile = ["wlr"];
    };
  };
}
