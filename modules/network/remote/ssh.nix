{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.network.remote.ssh;
in {
  options.doom.network.remote.ssh = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable OpenSSH daemon.";
    };
    port = lib.mkOption {
      type = lib.types.int;
      default = 22;
      description = "SSH server port";
    };
    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to open the SSH port in the firewall.";
    };
    user = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = config.doom.user.name;
      description = "The user allowed to SSH into this machine.";
    };
    allowedUsers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = lib.optional (cfg.rootAuthorizedKeys != []) "root" ++ lib.optional (cfg.user != null) cfg.user;
      description = "List of users allowed to connect via SSH.";
    };
    authorizedKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "SSH authorized public keys for the primary user.";
    };
    rootAuthorizedKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "SSH authorized public keys for root.";
    };
    initrdUnlock = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable Dropbear SSH in initrd for remote LUKS unlocking.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.kitty.terminfo
    ];

    # --- Conditional Early Boot (Initrd) Remote LUKS Unlock Configuration ---
    boot.initrd.network = lib.mkIf cfg.initrdUnlock.enable {
      enable = true;
      flushBeforeStage2 = true; # Cleans up initrd network config before handing over to NetworkManager

      # Use systemd-networkd in initrd
      udhcpc.enable = false;

      ssh = {
        enable = true;
        port = 22;

        authorizedKeys = builtins.filter
          (key: !lib.strings.hasPrefix "sk-" key)
          (
            cfg.rootAuthorizedKeys
            ++ lib.optionals (cfg.user != null) (config.users.users."${cfg.user}".openssh.authorizedKeys.keys or [])
          );

        # Nix copies this into the Nix store at build time.
        # For stronger secrecy, provision the initrd key via boot.initrd.secrets instead.
        hostKeys = [
          "/etc/secrets/initrd/ssh_host_ed25519_key"
        ];
      };
    };

    # --- Standard System OpenSSH Configuration ---
    services.openssh = {
      enable = true;
      openFirewall = cfg.openFirewall;
      ports = [cfg.port];

      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password";
        AllowUsers = cfg.allowedUsers;
      };
    };

    users.users =
      {
        root.openssh.authorizedKeys.keys = cfg.rootAuthorizedKeys;
      }
      // lib.optionalAttrs (cfg.user != null) {
        "${cfg.user}".openssh.authorizedKeys.keys = cfg.authorizedKeys;
      };

    services.fail2ban = {
      enable = lib.mkDefault config.networking.firewall.enable;
      bantime = "12h";
      bantime-increment = {
        enable = true;
        rndtime = "30m";
      };
      ignoreIP = [
        "127.0.0.1/8"
        "::1"
      ];
    };
  };
}
