{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.desktop.des.plasma;
in {
  options.doom.desktop.des.plasma = {
    enable = lib.mkEnableOption "KDE Plasma 6 desktop environment";

    excludePackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [];
      description = ''
        Optional default KDE Plasma 6 packages to exclude (`environment.plasma6.excludePackages`),
        letting you keep the full Plasma setup while opting out of specific unused apps.
      '';
    };

    kwalletManager = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install KWalletManager (KDE's GUI keyring/wallet manager, equivalent to Seahorse).";
    };
  };

  config = lib.mkIf cfg.enable {
    services.desktopManager.plasma6.enable = true;
    environment.plasma6.excludePackages = cfg.excludePackages;
    environment.systemPackages = lib.optional cfg.kwalletManager pkgs.kdePackages.kwalletmanager;
  };
}
