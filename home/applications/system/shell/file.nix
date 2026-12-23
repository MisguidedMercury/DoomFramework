{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.file;
in {
  options.doom.home.apps.system.shell.file.enable = lib.mkEnableOption "File";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.file
    ];
  };
}
