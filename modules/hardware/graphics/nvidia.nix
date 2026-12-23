{
  config,
  lib,
  pkgs,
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

    laptop = {
      enable = lib.mkEnableOption "both graphics chips of a laptop: Intel for the desktop, NVIDIA for programs started with `nvidia-offload`";

      intelBusId = lib.mkOption {
        type = lib.types.str;
        default = "PCI:0@0:2:0";
        description = "Where the Intel chip is. `lspci` shows it, for example as 00:02.0.";
      };

      nvidiaBusId = lib.mkOption {
        type = lib.types.str;
        default = "PCI:1@0:0:0";
        description = "Where the NVIDIA chip is. `lspci` shows it, for example as 01:00.0.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.config.nvidia.acceptLicense = true;

    services.xserver.videoDrivers = ["nvidia"];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = lib.mkIf cfg.laptop.enable [pkgs.intel-media-driver];
    };

    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.enable = cfg.powerManagement || cfg.laptop.enable;
      # Turns the NVIDIA chip off while nothing uses it.
      powerManagement.finegrained = cfg.laptop.enable;
      prime = lib.mkIf cfg.laptop.enable {
        offload.enable = true;
        offload.enableOffloadCmd = true;
        inherit (cfg.laptop) intelBusId nvidiaBusId;
      };
      inherit (cfg) open;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };

    environment.sessionVariables =
      if cfg.laptop.enable
      then {LIBVA_DRIVER_NAME = "iHD";}
      else {
        LIBVA_DRIVER_NAME = "nvidia";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      };
  };
}
