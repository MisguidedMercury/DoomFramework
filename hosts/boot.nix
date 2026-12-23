{lib, ...}: {
  #BOOT
  boot = {
    loader = {
      timeout = lib.mkDefault 1;
      systemd-boot = {
        enable = lib.mkDefault true;
        configurationLimit = lib.mkDefault 15;
      };
      efi = {
        canTouchEfiVariables = lib.mkDefault true;
        efiSysMountPoint = lib.mkDefault "/boot";
      };
    };

    kernelParams = [
      "quiet"
      "splash"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
    ];

    consoleLogLevel = lib.mkDefault 3;
  };
}
