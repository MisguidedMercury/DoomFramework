{
  config,
  lib,
  ...
}: let
  cfg = config.doom.system.runtime.auto_upgrade;
in {
  options.doom.system.runtime.auto_upgrade = {
    enable = lib.mkEnableOption "nightly rebuilds from the flake in `flake`";

    flake = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "github:MisguidedMercury/DoomFramework";
      description = ''
        Where the nightly rebuild finds the configuration.
        Avoid pointing root `autoUpgrade` at an unprivileged user-writable directory
        (`path:/home/...`), since modifying that directory grants root on the next run.
      '';
    };

    allowReboot = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Restart by itself when the new system has a new kernel.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.flake != null;
        message = "doom.system.runtime.auto_upgrade.flake must be set to a root-owned or remote flake reference.";
      }
    ];

    system.autoUpgrade = {
      enable = true;
      inherit (cfg) flake allowReboot;
    };
  };
}
