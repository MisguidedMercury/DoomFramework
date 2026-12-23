{
  config,
  pkgs,
  inputs,
  lib,
  ...
}: let
  cfg = config.doom.security.secrets.sops_nix;
in {
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  options.doom.security.secrets.sops_nix = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable SOPS-nix secret management.";
    };

    defaultSopsFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "The default path to the encrypted SOPS file.";
    };

    keyFile = lib.mkOption {
      type = lib.types.str;
      default = "/etc/sops/identities.txt";
      description = "Path to the age identities file.";
    };

    sshKeyPaths = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "/etc/ssh/ssh_host_ed25519_key"
      ];
      description = "Paths to SSH host keys for age decryption.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.sops
      pkgs.age
    ];

    environment.sessionVariables = {
      SOPS_AGE_KEY_FILE = cfg.keyFile;
    };

    sops = {
      defaultSopsFile = lib.mkIf (cfg.defaultSopsFile != null) cfg.defaultSopsFile;

      age = {
        keyFile = cfg.keyFile;
        generateKey = true;

        inherit (cfg) sshKeyPaths;
      };

      validateSopsFiles = false;
    };
  };
}
