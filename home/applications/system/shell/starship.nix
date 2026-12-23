{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.starship;
in {
  options.doom.home.apps.system.shell.starship.enable = lib.mkEnableOption "Starship prompt";

  config = lib.mkIf cfg.enable {
    programs.starship = {
      enable = true;
      presets = ["gruvbox-rainbow"];
      settings = {
        hostname.ssh_only = false;
        character = {
          success_symbol = "[➜](bold green)";
          error_symbol = "[➜](bold red)";
        };
      };
    };
  };
}
