{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.editors.kate;
  xdg = config.doom.home.environment.xdg;
in {
  options.doom.home.apps.development.editors.kate = {
    enable = lib.mkEnableOption "Kate editor";
    defaultFor = lib.mkOption {
      type = lib.types.either lib.types.bool (lib.types.listOf lib.types.str);
      default = false;
      description = "Set Kate as XDG default (`true` for all text/code formats, or a list of MIME groups/types with optional `!` exclusions).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.kdePackages.kate
    ];

    home.sessionVariables = lib.mkIf (cfg.defaultFor != false && cfg.defaultFor != []) {
      VISUAL = "kate";
    };

    doom.home.environment.xdg.defaultApplications =
      xdg.mkMimeDefaults "org.kde.kate.desktop" ["text"] cfg.defaultFor;
  };
}
