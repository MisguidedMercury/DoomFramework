{
  config,
  lib,
  ...
}: let
  cfg = config.doom.hardware.peripherals.printing;
in {
  options.doom.hardware.peripherals = {
    printing.enable = lib.mkEnableOption "Printing feature set";
  };

  config = lib.mkIf cfg.enable {
    services.printing.enable = true;
  };
}
