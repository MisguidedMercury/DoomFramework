{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.ai.agents.antigravity_cli;
in {
  options.doom.home.apps.ai.agents.antigravity_cli = {
    enable = lib.mkEnableOption "Antigravity CLI (`agy`)";

    enableMcpIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to integrate `programs.mcp.servers` into Antigravity CLI (`~/.gemini/config/mcp_config.json`).";
    };

    mutableSettings = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Merge declared settings and MCP servers into writable Antigravity CLI files during activation.";
    };

    defaultModel = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Default model passed to `programs.antigravity-cli.defaultModel`.";
    };

    settings = lib.mkOption {
      type = lib.types.attrs;
      default = {};
      description = "Additional Antigravity CLI settings passed to `programs.antigravity-cli.settings`.";
    };

    mcpServers = lib.mkOption {
      type = lib.types.attrs;
      default = {};
      description = "Additional MCP server definitions passed to `programs.antigravity-cli.mcpServers` (takes precedence over `programs.mcp.servers`).";
    };

    context = lib.mkOption {
      type = lib.types.attrsOf (lib.types.either lib.types.lines lib.types.path);
      default = {};
      description = "Global context files written under `~/.gemini/<name>.md` (e.g. `{ GEMINI = ...; AGENTS = ./AGENTS.md; }`).";
    };

    skills = lib.mkOption {
      type = lib.types.either (lib.types.attrsOf (lib.types.either lib.types.lines lib.types.path)) lib.types.path;
      default = {};
      description = "Skills directory or attrset passed to `programs.antigravity-cli.skills`.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.antigravity-cli = {
      enable = true;
      inherit (cfg) enableMcpIntegration mutableSettings defaultModel settings mcpServers context skills;
    };
  };
}
