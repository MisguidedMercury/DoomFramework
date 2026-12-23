{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.browsers.chrome;
  xdg = config.doom.home.environment.xdg;
in {
  options.doom.home.apps.network.browsers.chrome = {
    enable = lib.mkEnableOption "Google Chrome";
    defaultFor = lib.mkOption {
      type = lib.types.either lib.types.bool (lib.types.listOf lib.types.str);
      default = false;
      description = "Set Google Chrome as XDG default (`true` for all browser MIME types, or a list of MIME groups/types with optional `!` exclusions).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.google-chrome
    ];

    doom.home.environment.xdg.defaultApplications =
      xdg.mkMimeDefaults "google-chrome.desktop" ["browser"] cfg.defaultFor;
  };
}
