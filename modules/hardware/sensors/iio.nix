{
  config,
  lib,
  ...
}: let
  cfg = config.doom.hardware.sensors.iio;
in {
  options.doom.hardware.sensors = {
    iio.enable = lib.mkEnableOption "IIO sensor proxy (accelerometer and ambient light sensors)";
  };

  config = lib.mkIf cfg.enable {
    hardware.sensor.iio.enable = true;
  };
}
