# Godrick (not in use)

Reserved for an ARM board (`aarch64-linux`). To use it:

1. Copy `hosts/Morgott` over this folder.
2. In `configuration.nix`, ARM boards usually start without systemd-boot:

   ```nix
   boot.loader.systemd-boot.enable = false;
   boot.loader.efi.canTouchEfiVariables = false;
   boot.loader.generic-extlinux-compatible.enable = true;
   ```
3. Replace `hardware-configuration.nix` with the output of `nixos-generate-config` on the board, disks included, and remove the `./disk.nix` line.
4. Uncomment Godrick in `flake.nix`.
