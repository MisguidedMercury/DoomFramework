{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.secret_tool;
in {
  options.doom.home.apps.system.shell.secret_tool.enable = lib.mkEnableOption "Secret-tool";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.libsecret
    ];
  };
}
