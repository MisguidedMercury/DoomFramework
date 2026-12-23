{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.ai.agents.antigravity;
in {
  options.doom.home.apps.ai.agents.antigravity = {
    enable = lib.mkEnableOption "Antigravity IDE / desktop app";

    enableMcpIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to integrate `programs.mcp.servers` into Antigravity IDE's default profile `mcp.json`.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.antigravity = {
      enable = true;
      profiles.default.enableMcpIntegration = lib.mkIf cfg.enableMcpIntegration true;
    };
  };
}
