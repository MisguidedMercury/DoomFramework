# The disk layout, used by doom-install and by every start of the machine.
# doom-install ERASES this disk. It asks which disk to use and writes your answer here.
{
  imports = [
    ../common/disko/encrypted.nix # asks for a password at every start
    # ../common/disko/plain.nix # no encryption (use one of the two)
  ];

  disko.devices.disk.main.device = "/dev/nvme0n1";
}
