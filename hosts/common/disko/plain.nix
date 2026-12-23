# Whole disk: Btrfs without encryption, so that a server can restart by itself.
# Only for a NEW install: doom-install erases the disk that `device` names.
{lib, ...}: {
  disko.devices = {
    disk = {
      main = {
        device = lib.mkDefault "/dev/sda";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              label = "boot";
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = ["umask=0077"];
                extraArgs = [
                  "-n"
                  "Nixos-boot"
                ];
              };
            };
            ROOT = {
              label = "root";
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [
                  "-L"
                  "Nixos-root"
                  "-f"
                ];
                subvolumes = {
                  "@" = {
                    mountOptions = [
                      "noatime"
                      "compress=zstd"
                    ];
                    mountpoint = "/";
                  };
                  "@home" = {
                    mountOptions = [
                      "noatime"
                      "compress=zstd"
                      "nodev"
                      "nosuid"
                    ];
                    mountpoint = "/home";
                  };
                  "@nix" = {
                    mountOptions = [
                      "noatime"
                      "compress=zstd"
                      "nodev"
                      "nosuid"
                    ];
                    mountpoint = "/nix";
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
