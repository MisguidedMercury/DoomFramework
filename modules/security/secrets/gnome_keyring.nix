{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.doom.security.secrets.gnome_keyring;
in {
  options.doom.security.secrets = {
    gnome_keyring.enable = lib.mkEnableOption "Keyring feature set";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      gnome-keyring
    ];
    services.gnome.gnome-keyring.enable = true;
  };
}
