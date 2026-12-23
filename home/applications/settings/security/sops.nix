{
  config,
  lib,
  inputs,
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
    keyFile = lib.mkOption {
      type = lib.types.str;
      default = "${config.xdg.configHome}/sops/age/keys.txt";
      description = "Path to the user's age private key file.";
    };
  };

  config = lib.mkIf cfg.enable {
    sops = {
      defaultSopsFile = lib.mkIf (cfg.defaultSopsFile != null) cfg.defaultSopsFile;

      age = {
        inherit (cfg) keyFile;
        sshKeyPaths = [];
      };
    };
  };
}
