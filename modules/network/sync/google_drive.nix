{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.network.sync.google_drive;
in {
  options.doom.network.sync.google_drive.enable = lib.mkEnableOption "Google Drive";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.rclone
    ];
    programs.fuse.enable = true;
  };
}
