{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.programs.utilities.gnome_disks;
in {
  options.doom.programs.utilities.gnome_disks.enable = lib.mkEnableOption "Gnome disks";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.gnome-disk-utility
    ];
  };
}
