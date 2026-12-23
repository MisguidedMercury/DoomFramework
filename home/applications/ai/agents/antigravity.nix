{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.ai.agents.antigravity;
in {
  options.doom.home.apps.ai.agents.antigravity = {
    enable = lib.mkEnableOption "Antigravity IDE / desktop app";
  };

  config = lib.mkIf cfg.enable {
    programs.antigravity.enable = true;
  };
}
