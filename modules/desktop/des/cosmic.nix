{
  config,
  lib,
  ...
}: let
  cfg = config.doom.desktop.des.cosmic;
in {
  options.doom.desktop.des = {
    cosmic.enable = lib.mkEnableOption "System76 COSMIC desktop environment";
  };

  config = lib.mkIf cfg.enable {
    services.desktopManager.cosmic.enable = true;

    # Lets the clipboard history see what you copy.
    environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = "1";
  };
}
