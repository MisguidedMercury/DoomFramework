{
  config,
  lib,
  ...
}: let
  cfg = config.doom.hardware.peripherals.bluetooth;
in {
  options.doom.hardware.peripherals = {
    bluetooth.enable = lib.mkEnableOption "Bluetooth feature set";
  };

  config = lib.mkIf cfg.enable {
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
    # services.blueman.enable = true; # Enables the DBus service blueman needs
  };
}
