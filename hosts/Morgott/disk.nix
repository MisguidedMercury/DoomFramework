# The disk layout, used by doom-install and by every start of the machine.
# doom-install ERASES this disk. It asks which disk to use and writes your answer here.
{
  imports = [
    ../common/disko/plain.nix # a server must be able to restart by itself
    # ../common/disko/encrypted.nix # asks for a password at every start (use one of the two)
  ];

  disko.devices.disk.main.device = "/dev/sda";
}
