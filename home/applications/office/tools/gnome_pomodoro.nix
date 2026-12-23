{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.tools.gnome_pomodoro;
in {
  options.doom.home.apps.office.tools.gnome_pomodoro.enable = lib.mkEnableOption "Gnome pomodoro";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.gnome-solanum
    ];
  };
}
