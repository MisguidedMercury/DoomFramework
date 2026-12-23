{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.tools.mermaid;
in {
  options.doom.home.apps.office.tools.mermaid.enable = lib.mkEnableOption "Mermaid support";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.mermaid-cli
    ];
  };
}
