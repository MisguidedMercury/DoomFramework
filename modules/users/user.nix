# The one person who uses these machines.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.user;
in {
  options.doom.user = {
    name = lib.mkOption {
      type = lib.types.str;
      default = "mercury";
      description = "Login name.";
    };

    fullName = lib.mkOption {
      type = lib.types.str;
      default = "Hunter Welch";
      description = "Full name, also used for Git commits.";
    };

    email = lib.mkOption {
      type = lib.types.str;
      default = "hxnterwelch@icloud.com";
      description = "Email address used for Git commits.";
    };

    hashedPassword = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "$y$j9T$FgLHdnZZEwfPwFu2GZ6sp1$uw9INKFu/JUeYR4Ldv1lNajyat4L5PsnLiEweuInFXB";
      description = "Login password hash from `mkpasswd`. Prefer `hashedPasswordFile` (with sops-nix) so hashes are not stored in git or /nix/store.";
    };

    hashedPasswordFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Path to a file containing the login password hash (for example `config.sops.secrets.mercury_password.path`). When set, overrides `hashedPassword`.";
    };

    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Groups on top of the usual ones.";
    };
  };

  config = {
    assertions = [
      {
        assertion = cfg.hashedPassword != null || cfg.hashedPasswordFile != null;
        message = "Set doom.user.hashedPasswordFile (preferred, via sops-nix) or doom.user.hashedPassword in hosts/<host>/configuration.nix.";
      }
    ];

    # Accounts and passwords come only from this configuration.
    users.mutableUsers = false;

    programs.zsh.enable = true;

    users.users.${cfg.name} =
      {
        isNormalUser = true;
        uid = 1000; # doom-install relies on this to hand over ~/DoomFramework
        description = cfg.fullName;
        extraGroups =
          ["wheel" "networkmanager" "video" "render"]
          ++ lib.optional config.doom.virtualization.containers.docker.enable "docker"
          ++ lib.optional config.doom.virtualization.vms.libvirt.enable "libvirtd"
          ++ cfg.extraGroups;
        shell = pkgs.zsh;
      }
      // lib.optionalAttrs (cfg.hashedPasswordFile == null && cfg.hashedPassword != null) {
        inherit (cfg) hashedPassword;
      }
      // lib.optionalAttrs (cfg.hashedPasswordFile != null) {
        inherit (cfg) hashedPasswordFile;
      };
  };
}
