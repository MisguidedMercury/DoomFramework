# Whole disk: encrypted Btrfs with an 8 GB swap file. For laptops and desktops.
# Only for a NEW install: doom-install erases the disk that `device` names.
{lib, ...}: {
  disko.devices = {
    disk = {
      main = {
        device = lib.mkDefault "/dev/nvme0n1";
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
              label = "luks";
              size = "100%";
              content = {
                type = "luks";
                name = "cryptroot";
                settings = {
                  allowDiscards = true;
                };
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
                        "ssd"
                        "noatime"
                        "compress=zstd"
                      ];
                      mountpoint = "/";
                    };
                    "@home" = {
                      mountOptions = [
                        "ssd"
                        "noatime"
                        "compress=zstd"
                        "nodev"
                        "nosuid"
                      ];
                      mountpoint = "/home";
                    };
                    "@nix" = {
                      mountOptions = [
                        "ssd"
                        "noatime"
                        "compress=zstd"
                        "nodev"
                        "nosuid"
                      ];
                      mountpoint = "/nix";
                    };
                    "@swap" = {
                      mountOptions = [
                        "ssd"
                        "noatime"
                        "nodatacow"
                      ];
                      mountpoint = "/swap";
                      swap.swapfile.size = "8G";
                    };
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
