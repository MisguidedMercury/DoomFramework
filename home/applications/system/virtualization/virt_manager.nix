{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.virtualization.virt_manager;
in {
  options.doom.home.apps.system.virtualization.virt_manager.enable = lib.mkEnableOption "Virt-manager";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.virt-manager
    ];
  };
}
