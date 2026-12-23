{
  config,
  lib,
  ...
}: let
  cfg = config.doom.hardware.graphics.nvidia;
in {
  options.doom.hardware.graphics.nvidia = {
    enable = lib.mkEnableOption "NVIDIA graphics with the official driver";

    open = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Use NVIDIA's open kernel module. RTX 50 cards and newer need `true`.";
    };

    powerManagement = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Save video memory on suspend. Try `true` if the screen is corrupted after sleep.";
    };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.config.nvidia.acceptLicense = true;

    services.xserver.videoDrivers = ["nvidia"];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.enable = cfg.powerManagement;
      powerManagement.finegrained = false;
      inherit (cfg) open;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };

    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    };
  };
}
