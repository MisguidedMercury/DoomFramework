{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.konsole;
  xdg = config.doom.home.environment.xdg;
in {
  options.doom.home.apps.system.shell.konsole = {
    enable = lib.mkEnableOption "Konsole terminal";
    defaultFor = lib.mkOption {
      type = lib.types.either lib.types.bool (lib.types.listOf lib.types.str);
      default = false;
      description = "Set Konsole as XDG default (`true` for terminal MIME types and `$TERMINAL`, or a list of MIME groups/types with optional `!` exclusions).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.kdePackages.konsole
    ];

    home.sessionVariables = lib.mkIf (cfg.defaultFor != false && cfg.defaultFor != []) {
      TERMINAL = "konsole";
    };

    doom.home.environment.xdg.defaultApplications =
      xdg.mkMimeDefaults "org.kde.konsole.desktop" ["terminal"] cfg.defaultFor;
  };
}
