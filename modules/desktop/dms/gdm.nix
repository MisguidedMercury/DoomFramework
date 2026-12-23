{
  config,
  lib,
  ...
}: let
  cfg = config.doom.desktop.dms.gdm;
in {
  options.doom.desktop.dms.gdm.enable = lib.mkEnableOption "GDM";

  config = lib.mkIf cfg.enable {
    services.displayManager = {
      gdm = {
        enable = true;
      };
    };

    doom.desktop.dms.defaultSession =
      lib.mkIf (config.doom.desktop.des.gnome.enable or false) (lib.mkDefault "gnome");
  };
}
