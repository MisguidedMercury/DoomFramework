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
      type = lib.types.str;
      default = "$y$j9T$FgLHdnZZEwfPwFu2GZ6sp1$uw9INKFu/JUeYR4Ldv1lNajyat4L5PsnLiEweuInFXB";
      description = "Login password, as a hash from `mkpasswd`. `passwd` cannot change it.";
    };

    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Groups on top of the usual ones.";
    };
  };

  config = {
    # Accounts and passwords come only from this configuration.
    users.mutableUsers = false;

    programs.zsh.enable = true;

    users.users.${cfg.name} = {
      isNormalUser = true;
      uid = 1000; # doom-install relies on this to hand over ~/DoomFramework
      description = cfg.fullName;
      extraGroups =
        ["wheel" "networkmanager" "video" "render"]
        ++ lib.optional config.doom.virtualization.containers.docker.enable "docker"
        ++ lib.optional config.doom.virtualization.vms.libvirt.enable "libvirtd"
        ++ cfg.extraGroups;
      shell = pkgs.zsh;
      inherit (cfg) hashedPassword;
    };
  };
}
