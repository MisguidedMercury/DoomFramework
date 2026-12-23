{
  config,
  lib,
  ...
}: let
  cfg = config.doom.desktop.dms.cosmic_greeter;
in {
  options.doom.desktop.dms.cosmic_greeter = {
    enable = lib.mkEnableOption "COSMIC Greeter display manager";
  };

  config = lib.mkIf cfg.enable {
    services.displayManager.cosmic-greeter.enable = true;

    doom.desktop.dms.defaultSession =
      lib.mkIf (config.doom.desktop.des.cosmic.enable or false) (lib.mkDefault "cosmic");
  };
}
