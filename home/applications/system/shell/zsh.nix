{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.zsh;
in {
  options.doom.home.apps.system.shell.zsh = {
    enable = lib.mkEnableOption "Zsh config";

    autostartFastfetch = lib.mkEnableOption "autostart fastfetch on interactive shell start";

    manageConfig = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether Home Manager should link `~/.config/zsh.d` from `configsPath` (or DoomFramework starter configs).";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."zsh.d" = lib.mkIf cfg.manageConfig {
      source = config.doom.home.environment.mkSource "zsh.d";
      recursive = true;
    };

    programs.zsh = {
      enable = true;

      # Home Manager symlinks plugin dirs (mode 0777) into the read-only Nix store,
      # which triggers oh-my-zsh's compaudit warning on every shell start.
      envExtra = ''
        export ZSH_DISABLE_COMPFIX="true"
      '';

      initContent = ''
        ${lib.optionalString cfg.autostartFastfetch ''
          [[ -o interactive ]] && ${pkgs.fastfetch}/bin/fastfetch
        ''}

        [[ -f "${config.xdg.configHome}/zsh.d/custom.zsh" ]] && source "${config.xdg.configHome}/zsh.d/custom.zsh"

        for file in "${config.xdg.configHome}/zsh.d/conf.d"/*.zsh(N); do
          source "$file"
        done
      '';

      history = {
        size = 10000;
        path = "${config.xdg.dataHome}/zsh/history";
      };

      shellAliases = {
        ll = lib.mkOverride 1100 "ls -l";
        update = "nh os switch"; # rebuild this machine from ~/DoomFramework
        garbage = "nh clean all --keep 3";
        gs = "git status";
        ga = "git add .";
        gc = "git commit -m";
        gp = "git push";
      };

      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      oh-my-zsh = {
        enable = true;
        plugins = ["git"];
      };

      plugins = [
        {
          name = "you-should-use";
          src = "${pkgs.zsh-you-should-use}/share/zsh/plugins/you-should-use";
        }
        {
          name = "zsh-z";
          src = "${pkgs.zsh-z}/share/zsh/plugins/zsh-z";
        }
      ];
    };
  };
}
