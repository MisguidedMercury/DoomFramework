{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.docs.gnome_markdown;
in {
  options.doom.home.apps.office.docs.gnome_markdown.enable = lib.mkEnableOption "Gnome markdown";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.apostrophe
    ];
  };
}
