# PLACEHOLDER: Morgott has no hardware yet.
# Run `doom-install Morgott --detect-hardware` on the real machine. It replaces this file.
{
  lib,
  modulesPath,
  ...
}: {
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = ["ahci" "nvme" "sd_mod" "usb_storage" "usbhid" "virtio_blk" "virtio_pci" "virtio_scsi" "xhci_pci"];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
