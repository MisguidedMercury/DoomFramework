{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.docs.libreoffice;
  xdg = config.doom.home.environment.xdg;

  defaultGroups = ["document" "spreadsheet" "presentation"];
  allDefaults = xdg.mkMimeDefaults "startcenter.desktop" defaultGroups cfg.defaultFor;
  resolveApp = mime:
    if builtins.elem mime xdg.mimeGroups.document
    then ["writer.desktop"]
    else if builtins.elem mime xdg.mimeGroups.spreadsheet
    then ["calc.desktop"]
    else if builtins.elem mime xdg.mimeGroups.presentation
    then ["impress.desktop"]
    else ["startcenter.desktop"];
in {
  options.doom.home.apps.office.docs.libreoffice = {
    enable = lib.mkEnableOption "Libreoffice";
    defaultFor = lib.mkOption {
      type = lib.types.either lib.types.bool (lib.types.listOf lib.types.str);
      default = false;
      description = "Set LibreOffice (Writer/Calc/Impress) as XDG default (`true` for documents/spreadsheets/presentations, or a list of MIME groups/types with optional `!` exclusions).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.libreoffice
    ];

    doom.home.environment.xdg.defaultApplications =
      builtins.mapAttrs (mime: _: resolveApp mime) allDefaults;
  };
}
