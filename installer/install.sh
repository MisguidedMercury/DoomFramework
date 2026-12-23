# Installs DoomFramework on this machine. Run it from the NixOS installer USB.
# It ERASES the disk that you choose. Nothing changes before you type the host name.

usage() {
  cat <<'EOF'
Usage: doom-install <host> [options]

Run this inside your copy of the DoomFramework folder.

  --disk /dev/...      the disk to erase and install to (asks when left out)
  --detect-hardware    write a new hardware-configuration.nix for this machine
                       (always done while the file is still a placeholder)
EOF
  echo
  echo "Hosts in this folder:"
  for dir in hosts/*/; do
    [ -f "${dir}configuration.nix" ] && echo "  $(basename "$dir")"
  done
  return 0
}

fail() {
  echo "Error: $*" >&2
  exit 1
}

host=""
disk=""
detect=false
while [ $# -gt 0 ]; do
  case "$1" in
    --disk)
      [ $# -ge 2 ] || fail "--disk needs a disk, such as /dev/nvme0n1"
      disk="$2"
      shift
      ;;
    --detect-hardware) detect=true ;;
    -h | --help)
      usage
      exit 0
      ;;
    -*) fail "unknown option $1" ;;
    *) host="$1" ;;
  esac
  shift
done

[ -f flake.nix ] && [ -d hosts ] || fail "run this inside your DoomFramework folder"
if [ -z "$host" ]; then
  usage
  exit 1
fi
[ -f "hosts/$host/configuration.nix" ] || fail "there is no host named $host. See: doom-install --help"
[ "$(id -u)" -eq 0 ] || fail "run this with sudo"
[ -d /sys/firmware/efi ] || fail "this machine did not start in UEFI mode. Turn on UEFI in its firmware settings"
if findmnt /mnt >/dev/null; then
  fail "something is already mounted at /mnt. Unmount it first: sudo umount -R /mnt"
fi

if [ -z "$disk" ]; then
  echo "Disks in this machine:"
  echo
  lsblk --nodeps --output PATH,SIZE,TYPE,TRAN,MODEL
  echo
  read -r -p "Which disk should be ERASED for $host? (for example /dev/nvme0n1) " disk
fi
[ -b "$disk" ] || fail "$disk is not a disk"
[ "$(lsblk --nodeps --noheadings --output TYPE "$disk" | tr -d ' ')" = disk ] || fail "$disk is a partition, not a whole disk"

# Names such as /dev/sda can change between starts. The names in by-id don't.
stable="$disk"
for link in /dev/disk/by-id/*; do
  case "$link" in
    */wwn-* | */nvme-eui.* | */nvme-uuid.*) continue ;;
  esac
  if [ "$(readlink -f "$link")" = "$(readlink -f "$disk")" ]; then
    stable="$link"
    break
  fi
done

echo
lsblk --output NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS "$disk"
echo
echo "Everything on this disk will be PERMANENTLY ERASED:"
echo "  $stable"
read -r -p "Type $host to continue, or anything else to stop: " answer
if [ "$answer" != "$host" ]; then
  echo "Stopped. Nothing was changed."
  exit 1
fi

grep -q '^ *disko.devices.disk.main.device = ' "hosts/$host/disk.nix" || fail "hosts/$host/disk.nix has no line for the disk"
sed -i "s|^\( *disko.devices.disk.main.device = \).*|\1\"$stable\";|" "hosts/$host/disk.nix"

if $detect || grep -q PLACEHOLDER "hosts/$host/hardware-configuration.nix"; then
  echo "--> Detecting the hardware"
  hwtmp="$(mktemp)"
  nixos-generate-config --no-filesystems --show-hardware-config >"$hwtmp"
  cp "$hwtmp" "hosts/$host/hardware-configuration.nix"
  rm -f "$hwtmp"
fi

echo "--> Preparing the disk (an encrypted layout asks for a new password now)"
disko --mode destroy,format,mount --yes-wipe-all-disks --flake "path:$PWD#$host"

echo "--> Making the keys of this machine"
mkdir -p /mnt/etc/ssh
[ -f /mnt/etc/ssh/ssh_host_ed25519_key ] ||
  ssh-keygen -q -t ed25519 -N "" -C "root@$host" -f /mnt/etc/ssh/ssh_host_ed25519_key
install -d -m 700 /mnt/etc/secrets/initrd
[ -f /mnt/etc/secrets/initrd/ssh_host_ed25519_key ] ||
  ssh-keygen -q -t ed25519 -N "" -C "initrd@$host" -f /mnt/etc/secrets/initrd/ssh_host_ed25519_key

echo "--> Installing NixOS (this downloads many files)"
nixos-install --flake "path:$PWD#$host" --no-root-passwd

echo "--> Copying this folder to /home/mercury/DoomFramework"
install -d -m 700 -o 1000 -g 100 /mnt/home/mercury
if [ ! -e /mnt/home/mercury/DoomFramework ]; then
  cp -r "$PWD" /mnt/home/mercury/DoomFramework
  chown -R 1000:100 /mnt/home/mercury/DoomFramework
fi

echo
echo "Done. Remove the USB drive and restart."
echo "Key of $host for encrypted secrets (goes in .sops.yaml): $(ssh-to-age </mnt/etc/ssh/ssh_host_ed25519_key.pub)"
