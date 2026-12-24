# Easy Anti-Cheat Linux v2 boot path (for Fortnite, etc.) via samos667/eacnix.
# Boots NixOS on Fedora's (or Bazzite's) signed kernel through Microsoft-signed
# shim + grub as a separate `NixOS EAC` boot entry next to your normal NixOS boot.
#
# After rebuilding:
#   1. Enable Secure Boot, TPM 2.0, and IOMMU (AMD-Vi / Intel VT-d) in UEFI.
#   2. If TPM disk unlock is enabled, re-run `sudo doom-tpm-unlock` once.
#   3. Run `sudo eac-reboot` to boot once into the `NixOS EAC` entry.
#   4. Run `sudo eacnix-check` to verify every EAC v2 requirement.
{
  config,
  inputs,
  lib,
  ...
}: let
  cfg = config.doom.programs.gaming.eac_v2;
in {
  imports = [inputs.eacnix.nixosModules.default];

  options.doom.programs.gaming.eac_v2 = {
    enable = lib.mkEnableOption "Easy Anti-Cheat Linux v2 signed boot entry (eacnix)";

    vendor = lib.mkOption {
      type = lib.types.enum ["fedora" "bazzite"];
      default = "fedora";
      description = ''
        Signed kernel vendor. `"fedora"` works out of the box with stock Microsoft
        Secure Boot keys (recommended for AMD/Intel GPUs such as Intel Arc).
        Use `"bazzite"` only if you need Universal Blue's signed NVIDIA modules
        (requires enrolling their MOK once via `sudo eacnix-enroll-mok`).
      '';
    };

    mode = lib.mkOption {
      type = lib.types.enum ["specialisation" "system"];
      default = "specialisation";
      description = ''
        `"specialisation"` adds a separate `NixOS EAC` entry alongside your normal
        boot. `"system"` runs the signed vendor kernel everywhere (useful if you keep
        Secure Boot strictly enforcing on every boot without Lanzaboote).
      '';
    };

    addToBootOrder = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Append `NixOS EAC` to UEFI BootOrder so it appears in your firmware boot menu (never overrides your default).";
    };
  };

  config = lib.mkIf cfg.enable {
    eacnix = {
      enable = true;
      inherit (cfg) vendor mode;
      boot.addToBootOrder = cfg.addToBootOrder;
    };
  };
}
