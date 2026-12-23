{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.security.disk.tpm_unlock;

  # PCR 7 changes when Secure Boot is switched on or off, or gets other keys.
  # PCR 15 is empty only until the disk is open, so a running system cannot ask
  # the chip for the key again.
  pcrs = "7+15:sha256=" + lib.concatStrings (lib.genList (_: "0") 64);

  doom-tpm-unlock = pkgs.writeShellApplication {
    name = "doom-tpm-unlock";
    runtimeInputs = [config.systemd.package pkgs.cryptsetup];
    text = ''
      disk="${config.boot.initrd.luks.devices.cryptroot.device}"

      if [ "$(id -u)" -ne 0 ]; then
        echo "Run this with sudo: sudo doom-tpm-unlock" >&2
        exit 1
      fi
      case "''${1:-on}" in
        on)
          if [ "$(cat /sys/class/tpm/tpm0/tpm_version_major 2>/dev/null)" != 2 ]; then
            echo "No TPM 2.0 found. Turn it on in the firmware settings (fTPM on AMD, PTT on Intel)." >&2
            exit 1
          fi
          echo "Type your disk password. It keeps working next to the TPM."
          # Remove the old entry first. Otherwise nothing happens after the chip was reset.
          systemd-cryptenroll --wipe-slot=tpm2 "$disk"
          systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs="${pcrs}" "$disk"
          echo "Done. The next start opens the disk by itself."
          ;;
        off)
          systemd-cryptenroll --wipe-slot=tpm2 "$disk"
          echo "Done. The next start asks for the disk password."
          ;;
        status)
          systemd-cryptenroll "$disk"
          ;;
        *)
          echo "Usage: sudo doom-tpm-unlock [on|off|status]" >&2
          exit 1
          ;;
      esac
    '';
  };
in {
  options.doom.security.disk.tpm_unlock.enable = lib.mkEnableOption ''
    unlocking the encrypted disk with the TPM chip instead of a password.
    Run `sudo doom-tpm-unlock` once after the install. The password stays as a fallback.
    NOTE: PCR 7 only protects against booting unsigned kernels/USBs when Secure Boot
    is enabled (e.g. via Lanzaboote); with Secure Boot off, TPM auto-unlock is a
    convenience feature rather than a physical-attack boundary
  '';

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.boot.initrd.luks.devices ? cryptroot;
        message = "doom.security.disk.tpm_unlock needs the encrypted disk layout in disk.nix.";
      }
    ];

    boot = {
      initrd.systemd.enable = lib.mkDefault true;
      initrd.luks.devices.cryptroot.crypttabExtraOpts = [
        "tpm2-device=auto"
        "tpm2-measure-pcr=yes"
      ];
      # Without this, PCR 15 stays empty.
      kernelParams = ["systemd.tpm2_measured_os=1"];
      # The start menu must not offer a way around the login screen.
      loader.systemd-boot.editor = false;
    };

    environment.systemPackages = [doom-tpm-unlock];
  };
}
