{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.readers.sioyek;
  xdg = config.doom.home.environment.xdg;
in {
  options.doom.home.apps.office.readers.sioyek = {
    enable = lib.mkEnableOption "Sioyek";
    defaultFor = lib.mkOption {
      type = lib.types.either lib.types.bool (lib.types.listOf lib.types.str);
      default = false;
      description = "Set Sioyek as XDG default (`true` for PDFs & ebooks, or a list of MIME groups/types with optional `!` exclusions).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.sioyek
    ];

    doom.home.environment.xdg.defaultApplications =
      xdg.mkMimeDefaults "sioyek.desktop" ["pdf" "ebook"] cfg.defaultFor;
  };
}
