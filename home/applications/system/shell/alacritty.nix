{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.alacritty;
in {
  options.doom.home.apps.system.shell.alacritty.enable = lib.mkEnableOption "Alacritty terminal";

  # Colours and fonts come from the theme (doom.home.desktop.theme).
  config = lib.mkIf cfg.enable {
    programs.alacritty.enable = true;
  };
}
