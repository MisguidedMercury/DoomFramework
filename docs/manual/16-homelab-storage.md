# Storage and backups

## Two disks that hold the same

Put your data on two equal disks as a **mirror**. If one fails, the other has everything. The file system for this is **ZFS**. It also notices when a disk returns damaged data, repairs it from the other disk, and can take snapshots.

A mirror is not a backup. If you delete a file, it is gone on both disks.

### Prepare

ZFS wants a number that identifies the machine. Make one with `head -c4 /dev/urandom | od -A none -t x4` and use it here:

<!-- test:morgott -->
```nix
doom.system.storage.zfs.enable = true;
doom.network.stack.networking.hostId = "8425e349";
```

Deploy this and restart Morgott. Until the pool exists, `systemctl --failed` may show `zfs-import-tank`. That goes away after the next steps.

> Leave Morgott on the normal kernel. Its configuration doesn't set `boot.kernelPackages`, and that is right: ZFS often doesn't support the newest kernel yet.

### Create the pool

This **erases both disks**. Find their permanent names first:

```sh
ls -l /dev/disk/by-id/ | grep -v part
```

Use the names that start with `ata-` or `nvme-` and contain the serial number. Names like `/dev/sdb` can change.

```sh
sudo zpool create -o ashift=12 \
  -O compression=lz4 -O atime=off -O xattr=sa -O acltype=posixacl \
  -O mountpoint=legacy \
  tank mirror \
  /dev/disk/by-id/ata-FIRST /dev/disk/by-id/ata-SECOND

sudo zfs create tank/photos
sudo zfs create tank/media
sudo zfs create tank/documents
sudo zpool status
```

`tank` is the traditional name for a pool. The three others are **datasets**, which are like folders with their own settings and snapshots. `mountpoint=legacy` means that NixOS decides where they appear:

<!-- test:morgott -->
```nix
fileSystems = {
  "/tank/photos" = {
    device = "tank/photos";
    fsType = "zfs";
    options = ["nofail"];
  };
  "/tank/media" = {
    device = "tank/media";
    fsType = "zfs";
    options = ["nofail"];
  };
  "/tank/documents" = {
    device = "tank/documents";
    fsType = "zfs";
    options = ["nofail"];
  };
};
```

NixOS sees from this that it needs the pool `tank`, and loads it at every start. `nofail` lets Morgott start even when the disks are missing, so that you can log in and look.

Once a month, ZFS reads everything and repairs damage. `doom.system.storage.zfs` already turned that on. Check with `zpool status`: it should say "No known data errors".

## Snapshots, for mistakes

A snapshot remembers how a dataset looked. It takes no space until files change.

<!-- test:morgott -->
```nix
services.sanoid = {
  enable = true;
  templates.normal = {
    hourly = 24;
    daily = 14;
    monthly = 3;
    autosnap = true;
    autoprune = true;
  };
  datasets = {
    "tank/photos".useTemplate = ["normal"];
    "tank/documents".useTemplate = ["normal"];
  };
};
```

Deleted something? Look in the hidden folder `/tank/documents/.zfs/snapshot/`. Every snapshot is there as a normal folder, and you can copy files out of it.

## Backups, for disasters

The rule is **3-2-1**: three copies, on two kinds of storage, one of them somewhere else.

1. The data on Morgott.
2. A copy on an external drive.
3. A copy in another place: a storage provider, or a small machine at a friend's house.

**Restic** makes encrypted backups and only stores what changed.

Databases need extra care, because a copy that is made while they write can be broken. The first two parts below write clean copies to files, and Restic picks those up.

<!-- test:morgott -->
```nix
services.postgresqlBackup = {
  enable = true;
  startAt = "*-*-* 02:15:00";
};
services.vaultwarden.backupDir = "/var/backup/vaultwarden";

services.restic.backups = {
  usb = {
    repository = "/mnt/backup/morgott";
    passwordFile = config.sops.secrets.restic_password.path;
    initialize = true;
    paths = [
      "/tank/photos"
      "/tank/documents"
      "/var/backup"
      "/var/lib"
    ];
    exclude = [
      "/var/lib/containers"
      "/var/lib/docker"
      "/var/lib/microvms"
      "/var/lib/postgresql"
      "/var/lib/systemd"
    ];
    timerConfig = {
      OnCalendar = "03:00";
      Persistent = true;
    };
    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 5"
      "--keep-monthly 12"
    ];
  };
};

fileSystems."/mnt/backup" = {
  device = "/dev/disk/by-label/backup";
  fsType = "ext4";
  options = ["nofail" "x-systemd.device-timeout=10s"];
};

# Never write a backup to the system disk when the drive is missing.
systemd.services.restic-backups-usb.unitConfig.RequiresMountsFor = "/mnt/backup";
```

Prepare the external drive once. This **erases** it: `sudo mkfs.ext4 -L backup /dev/disk/by-id/usb-YOURDRIVE`.

For the copy somewhere else, add a second entry next to `usb` with another `repository`. Restic can use any server with SSH (`sftp:user@server:/backup/morgott`), and S3 or Backblaze B2 storage. For those you put the access keys in a secret and point `environmentFile` to it.

## Test your backups

A backup you never restored is only a hope. Do this now, and again every few months:

```sh
sudo systemctl start restic-backups-usb       # make a backup now
sudo restic-usb snapshots                     # list them
sudo restic-usb check                         # is everything readable?
sudo restic-usb restore latest --target /tmp/restore \
  --include /tank/documents
ls /tmp/restore/tank/documents                # are your files there?
```

`restic-usb` is a command that NixOS made from the settings above. It already knows the place and the password.

## When a disk fails

`zpool status` shows it as `FAULTED` or `UNAVAIL`. Everything keeps working. Buy a disk of the same size or bigger, put it in, and run:

```sh
sudo zpool replace tank OLD-NAME /dev/disk/by-id/ata-NEW
```

`zpool status` shows the progress. Don't restart in the meantime if you can avoid it.
