{
  config,
  lib,
  ...
}: let
  cfg = config.doom.hardware.peripherals.uinput;
in {
  options.doom.hardware.peripherals.uinput = {
    enable = lib.mkEnableOption "uinput virtual input device";
  };

  config = lib.mkIf cfg.enable {
    hardware.uinput.enable = true;
  };
}
