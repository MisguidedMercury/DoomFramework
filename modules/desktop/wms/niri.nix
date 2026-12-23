{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.desktop.wms.niri;
in {
  options.doom.desktop.wms.niri = {
    enable = lib.mkEnableOption "Niri scrollable-tiling Wayland compositor";

    xwayland = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Install xwayland-satellite for X11 application support under Niri.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    programs.niri.enable = true;

    environment.systemPackages = lib.optional cfg.xwayland.enable pkgs.xwayland-satellite;

    doom.desktop.portals.xdg = {
      extraPortals = [pkgs.xdg-desktop-portal-gnome];
      sessions.niri = ["gnome"];
    };
  };
}
