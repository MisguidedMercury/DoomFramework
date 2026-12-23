# Morgott: the server. No hardware yet, see hardware-configuration.nix.
# Every option is explained in docs/options.md.
{
  imports = [
    ./hardware-configuration.nix
    ./disk.nix
  ];

  doom = {
    ###################################################################
    # Network
    ###################################################################
    network = {
      remote.ssh = {
        enable = true;
        # Only keys work here, never passwords. Until you add one, nobody can log in remotely.
        # Make a key on your desktop with `ssh-keygen -t ed25519`, then paste ~/.ssh/id_ed25519.pub:
        authorizedKeys = [
          # "ssh-ed25519 AAAA... mercury@Radahn"
        ];
      };
      vpn.tailscale.enable = false; # reach your server from anywhere
      edge = {
        caddy.enable = false; # web server that puts names and HTTPS in front of your services
        adguard.enable = false; # blocks ads for the whole network
      };
    };

    ###################################################################
    # System
    ###################################################################
    system = {
      runtime = {
        home_manager.enable = true;
        nh.enable = true;
        auto_upgrade.enable = false;
      };
      storage.zfs.enable = false;
    };

    ###################################################################
    # Virtual machines, containers and services
    ###################################################################
    virtualization = {
      containers.docker.enable = false;
      vms.libvirt.enable = false;
      stacks = {
        immich.enable = false; # photos
        jellyfin.enable = false; # films and series
        music_assistant.enable = false; # music streaming server (Apple Music, etc.)
        pgadmin.enable = false; # database interface
      };
    };
  };

  # The NixOS version this machine was first installed with. Do not change it later.
  system.stateVersion = "27.05";
}
