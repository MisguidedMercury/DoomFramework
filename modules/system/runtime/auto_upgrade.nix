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
      type = lib.types.str;
      default = "path:/home/${config.doom.user.name}/DoomFramework";
      description = "Where the nightly rebuild finds the configuration.";
    };

    allowReboot = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Restart by itself when the new system has a new kernel.";
    };
  };

  config = lib.mkIf cfg.enable {
    system.autoUpgrade = {
      enable = true;
      inherit (cfg) flake allowReboot;
    };
  };
}
