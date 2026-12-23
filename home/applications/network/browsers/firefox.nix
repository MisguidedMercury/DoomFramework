{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.browsers.firefox;
  xdg = config.doom.home.environment.xdg;
in {
  options.doom.home.apps.network.browsers.firefox = {
    enable = lib.mkEnableOption "Firefox Browser";
    defaultFor = lib.mkOption {
      type = lib.types.either lib.types.bool (lib.types.listOf lib.types.str);
      default = false;
      description = "Set Firefox as XDG default (`true` for all browser MIME types, or a list of MIME groups/types with optional `!` exclusions).";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.firefox = {
      enable = true;
      profiles.default = {}; # the theme needs a profile with a known name
    };
    stylix.targets.firefox.profileNames = ["default"];

    doom.home.environment.xdg.defaultApplications =
      xdg.mkMimeDefaults "firefox.desktop" ["browser"] cfg.defaultFor;
  };
}
