# Malenia: desktop with an AMD Ryzen 5 5600X and an Intel Arc B570, running KDE.
# Every option is explained in docs/options.md.
{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ./disk.nix
  ];

  # The newest kernel, for new hardware.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelParams = ["usbcore.autosuspend=-1"];

  doom = {
    ###################################################################
    # Desktop: turn on as many as you like. Pick one when you log in.
    ###################################################################
    desktop = {
      des = {
        plasma = {
          enable = true; # KDE (uses KWallet + KWalletManager instead of GNOME Keyring/Seahorse)
          # Uncomment any default Plasma 6 apps you want to remove (keeps the full setup otherwise).
          # Only packages from NixOS's plasma6 `optionalPackages` list can be excluded here.
          excludePackages = with pkgs.kdePackages; [
            # elisa # music player
            # kate # text editor
            # khelpcenter # help viewer
            # konsole # terminal
            # okular # document viewer
            # oxygen # legacy Oxygen theme
            # plasma-browser-integration
          ];
        };
        cosmic.enable = false;
        gnome.enable = false;
        cinnamon.enable = false;
        xfce.enable = false;
      };

      wms = {
        hyprland.enable = false;
        niri.enable = false;
        sway.enable = false;
        mango.enable = false;
        river.enable = false;
        qtile.enable = false; # runs on Wayland
        i3.enable = false; # X11 only, so no Noctalia or Waybar
      };

      dms.sddm.enable = true; # the login screen
      dms.defaultSession = "plasma";
      portals.xdg.enable = true; # file pickers and screen sharing
    };

    ###################################################################
    # Hardware
    ###################################################################
    hardware = {
      graphics.intel_arc.enable = true;
      audio.pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
        jack.enable = false; # for music production
      };
      peripherals = {
        bluetooth.enable = true;
        printing.enable = true;
      };
      power.enable = true;
    };

    ###################################################################
    # Network
    ###################################################################
    network = {
      remote.ssh.enable = false; # lets you log in to THIS machine from another one
      vpn.tailscale.enable = false;
    };

    ###################################################################
    # Security
    ###################################################################
    security = {
      disk.tpm_unlock.enable = true; # opens the disk without a password (run `sudo doom-tpm-unlock` once)
      auth.polkit.enable = true; # password prompts for admin tasks
      secrets.gnome_keyring.enable = false; # remembers app passwords (KDE has its own)
    };

    ###################################################################
    # System
    ###################################################################
    system = {
      boot.plymouth.enable = false; # boot animation
      locale.fonts.enable = true;
      runtime = {
        home_manager.enable = true; # home.nix does nothing without this
        nh.enable = true; # the `nh` command that rebuilds this machine
        fhs.enable = false; # lets programs made for other Linux systems run
        auto_upgrade.enable = false;
      };
    };

    ###################################################################
    # System-wide apps. Your other apps are in home.nix.
    ###################################################################
    programs.gaming = {
      steam.enable = true;
      eac_v2 = {
        enable = true; # Fedora signed kernel entry (`NixOS EAC`) for Fortnite
        addToBootOrder = true;
      };
    };

    ###################################################################
    # Virtual machines and containers
    ###################################################################
    virtualization = {
      containers = {
        oci.enable = true; # Podman engine for containerized services
        docker.enable = false;
      };
      vms.libvirt.enable = false;
      stacks.music_assistant.enable = true; # web UI at http://localhost:8095
    };
  };

  # The NixOS version this machine was first installed with. Do not change it later.
  system.stateVersion = "27.05";
}
