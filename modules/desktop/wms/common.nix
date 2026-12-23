# What the Wayland window managers need from the system.
{
  config,
  lib,
  ...
}: let
  wms = config.doom.desktop.wms;
  anyWayland = lib.any (wm: wms.${wm}.enable) ["hyprland" "niri" "sway" "mango" "river" "qtile"];
in {
  config = lib.mkIf anyWayland {
    environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Electron and Chromium apps use Wayland

    # Without this, the lock screen in Waybar sessions would not accept your password.
    security.pam.services.hyprlock = {};

    # Batteries, power profiles, network and Bluetooth in the bar.
    services = {
      upower.enable = lib.mkDefault true;
      power-profiles-daemon.enable = lib.mkDefault true;
      gvfs.enable = lib.mkDefault true; # trash and network folders in the file manager
    };
    xdg.sounds.enable = true;
  };
}
