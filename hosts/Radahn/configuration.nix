# Radahn: laptop with an Intel Core i5-11500H and an NVIDIA RTX 3050 Ti, running COSMIC.
# Every option is explained in docs/options.md.
{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ./disk.nix
  ];

  # The newest kernel, for new hardware.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  doom = {
    ###################################################################
    # Desktop: turn on as many as you like. Pick one when you log in.
    ###################################################################
    desktop = {
      des = {
        plasma = {
          enable = false; # KDE (uses KWallet + KWalletManager instead of GNOME Keyring/Seahorse)
          # Uncomment any default Plasma 6 apps you want to remove (keeps the full setup otherwise).
          # Only packages from NixOS's plasma6 `optionalPackages` list can be excluded here.
          excludePackages = with pkgs.kdePackages; [
            # elisa # music player
            # khelpcenter # help viewer
            # okular # document viewer
            # oxygen # legacy Oxygen theme
            # plasma-browser-integration
          ];
        };
        cosmic.enable = true;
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

      dms.sddm.enable = false; # the login screen
      dms.cosmic_greeter.enable = true; # COSMIC login screen
      dms.defaultSession = "cosmic";
      portals.xdg.enable = true; # file pickers and screen sharing
    };

    ###################################################################
    # Hardware
    ###################################################################
    hardware = {
      graphics.nvidia = {
        enable = true;
        open = true; # Ampere (RTX 3050 Ti) supports open kernel modules; tracks newer kernels better
        powerManagement = true;
        # The Intel chip runs the desktop. `nvidia-offload <program>` uses the NVIDIA chip.
        # Check both addresses with `lspci` (see docs/install.md).
        laptop = {
          enable = true;
          intelBusId = "PCI:0@0:2:0"; # 00:02.0
          nvidiaBusId = "PCI:1@0:0:0"; # 01:00.0
        };
      };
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
      auth.polkit.enable = true; # password prompts for admin tasks
      secrets.gnome_keyring.enable = true; # remembers app passwords (used by COSMIC)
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
    programs.gaming.steam.enable = true;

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
