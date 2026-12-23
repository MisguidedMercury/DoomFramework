{
  config,
  lib,
  inputs,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.settings.security.sops;
in {
  imports = [
    inputs.sops-nix.homeManagerModules.sops
  ];

  options.doom.home.apps.settings.security.sops = {
    enable = lib.mkEnableOption "SOPS user secrets integration";
    defaultSopsFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Default encrypted SOPS file for user.";
    };
  };

  config = lib.mkIf cfg.enable {
    sops = {
      defaultSopsFile = lib.mkIf (cfg.defaultSopsFile != null) cfg.defaultSopsFile;

      age = {
        keyFile = "/etc/sops/identities.txt";
        sshKeyPaths = [];
      };
    };
  };
}
