{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.utility.accessories.gnome_typing;
in {
  options.doom.home.apps.utility.accessories.gnome_typing.enable = lib.mkEnableOption "Gnome typing";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.keypunch
    ];
  };
}
