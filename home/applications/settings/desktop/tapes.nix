{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.doom.home.apps.settings.desktop.tapes;
  system = pkgs.stdenv.hostPlatform.system;

  defaultPkg =
    if inputs ? tapes
    then
      if cfg.buildFromSource && (inputs.tapes.packages.${system} ? tapes)
      then inputs.tapes.packages.${system}.tapes
      else inputs.tapes.packages.${system}.default
    else pkgs.writeShellScriptBin "tapes" "echo 'tapes input missing'; exit 1";

  defaultGuiPkg =
    if inputs ? tapes-deck
    then
      if cfg.buildFromSource && (inputs.tapes-deck.packages.${system} ? tapes-deck)
      then inputs.tapes-deck.packages.${system}.tapes-deck
      else inputs.tapes-deck.packages.${system}.default
    else pkgs.writeShellScriptBin "tapes-deck" "echo 'tapes-deck input missing'; exit 1";
in {
  options.doom.home.apps.settings.desktop.tapes = {
    enable = lib.mkEnableOption "Tapes v2 atomic per-target dotfile switcher";

    buildFromSource = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Force compiling `tapes` and `tapes-deck` locally from source instead of using
        the prebuilt `autoPatchelfHook` release binaries (which automatically fall back
        to source when the flake version is ahead of the pinned release or on non-x86_64).
      '';
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = defaultPkg;
      description = "The Tapes CLI package to use.";
    };

    gui = {
      enable = lib.mkEnableOption "Tapes-Deck official GUI for Tapes";

      package = lib.mkOption {
        type = lib.types.package;
        default = defaultGuiPkg;
        description = "The Tapes-Deck GUI package to use.";
      };
    };

    localTapes = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      example = ["niri-noctalia" "sway-minimal"];
      description = ''
        Opt-in user-authored tapes under `<configsPath>/tapes/<name>` to symlink into `~/.tapes/<name>`
        via `mkSource` (mutable out-of-store directory symlink when `configsPath` is a string, so both
        `tapes-deck` and runtime theming tools can write to them). Leave empty to keep custom tapes
        untracked directly inside `~/.tapes/`.
      '';
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      home.packages =
        [cfg.package]
        ++ lib.optional cfg.gui.enable cfg.gui.package;
    }
    (lib.mkIf (cfg.localTapes != []) {
      home.file = lib.listToAttrs (map (name: {
          name = ".tapes/${name}";
          value.source = config.doom.home.environment.mkSource "tapes/${name}";
        })
        cfg.localTapes);
    })
  ]);
}
