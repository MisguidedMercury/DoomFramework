# Mounts an installed DoomFramework system at /mnt for repairs. It erases nothing.
# Run it from the NixOS installer USB, then use `sudo nixos-enter`.

fail() {
  echo "Error: $*" >&2
  exit 1
}

[ "$(id -u)" -eq 0 ] || fail "run this with sudo"
if findmnt /mnt >/dev/null; then
  fail "something is already mounted at /mnt. Unmount it first: sudo umount -R /mnt"
fi

root="${1:-}"
if [ -z "$root" ]; then
  if [ ! -e /dev/disk/by-label/Nixos-root ] && [ -e /dev/disk/by-partlabel/luks ]; then
    echo "--> The disk is encrypted"
    cryptsetup open /dev/disk/by-partlabel/luks cryptroot
    udevadm settle
  fi
  root=/dev/disk/by-label/Nixos-root
fi
[ -e "$root" ] || fail "no DoomFramework disk found. Name it yourself: doom-recover /dev/..."

mount -o subvol=@ "$root" /mnt
mkdir -p /mnt/home /mnt/nix /mnt/boot
mount -o subvol=@home "$root" /mnt/home
mount -o subvol=@nix "$root" /mnt/nix
if [ -e /dev/disk/by-label/Nixos-boot ]; then
  mount /dev/disk/by-label/Nixos-boot /mnt/boot
else
  echo "Warning: no boot partition found. Mount it at /mnt/boot yourself." >&2
fi

echo "Your system is at /mnt. To work inside it: sudo nixos-enter"
