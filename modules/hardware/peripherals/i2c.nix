{
  config,
  lib,
  ...
}: let
  cfg = config.doom.hardware.peripherals.i2c;
in {
  options.doom.hardware.peripherals.i2c = {
    enable = lib.mkEnableOption "I2C bus support";
  };

  config = lib.mkIf cfg.enable {
    hardware.i2c.enable = true;
  };
}
