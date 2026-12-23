{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.langs.latex;
in {
  options.doom.home.apps.development.langs.latex.enable = lib.mkEnableOption "Latex support";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.texlab # LSP
      pkgs.tex-fmt # Formatter
      (pkgs.texliveMinimal.withPackages (ps: [ps.chktex])) # Linter (used natively by texlab)
    ];
  };
}
