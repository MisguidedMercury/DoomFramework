{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.hardware.graphics.intel_arc;
in {
  options.doom.hardware.graphics.intel_arc.enable = lib.mkEnableOption "Intel Arc graphics";

  config = lib.mkIf cfg.enable {
    services.xserver.videoDrivers = ["modesetting"];

    hardware = {
      enableRedistributableFirmware = true;
      graphics = {
        enable = true;
        enable32Bit = true;
        extraPackages = with pkgs; [
          intel-media-driver
          vpl-gpu-rt
          intel-compute-runtime
        ];
      };
    };

    environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

    # Firmware scheduling for newer Intel graphics.
    boot.kernelParams = ["i915.enable_guc=3"];
  };
}
