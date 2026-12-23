{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.system.core.zip;
in {
  options.doom.home.apps.system.core.zip = {
    enable = lib.mkEnableOption "Archive compression utilities (zip, unzip, unrar, p7zip, ouch)";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.zip
      pkgs.unzip
      pkgs.unrar
      pkgs.p7zip
      pkgs.ouch
    ];
  };
}
