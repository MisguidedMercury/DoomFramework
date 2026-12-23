# Default apps, bars and shortcuts. Every window manager reads these.
{
  config,
  lib,
  osConfig ? {},
  ...
}: let
  cfg = config.doom.home.desktop;
  wms = lib.attrByPath ["doom" "desktop" "wms"] {} osConfig;
  on = wm: wms.${wm}.enable or false;

  waylandWms = ["hyprland" "niri" "sway" "mango" "river" "qtile"];
  bars = lib.types.enum ["noctalia" "waybar" "none"];

  keybind = lib.types.submodule {
    options = {
      mods = lib.mkOption {
        type = lib.types.listOf (lib.types.enum ["Mod" "Shift" "Ctrl" "Alt"]);
        default = ["Mod"];
        description = "Keys to hold. `Mod` is the Windows key.";
      };
      key = lib.mkOption {
        type = lib.types.str;
        example = "Return";
        description = "Name of the key, as `wev` shows it.";
      };
      description = lib.mkOption {
        type = lib.types.str;
        description = "What it does. Shown in the shortcut list (Mod+F1).";
      };
      command = lib.mkOption {
        type = lib.types.str;
        description = "Command to run.";
      };
    };
  };
in {
  options.doom.home.desktop = {
    enabledWms = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      readOnly = true;
      default = lib.filter on (waylandWms ++ ["i3"]);
      description = "Window managers that hosts/<host>/configuration.nix turned on.";
    };

    apps = {
      terminal = lib.mkOption {
        type = lib.types.str;
        default = "kitty";
        description = "Command that opens your terminal.";
      };
      browser = lib.mkOption {
        type = lib.types.str;
        default = "firefox";
        description = "Command that opens your browser.";
      };
      fileManager = lib.mkOption {
        type = lib.types.str;
        default = "thunar";
        description = "Command that opens your file manager.";
      };
      editor = lib.mkOption {
        type = lib.types.str;
        default = "kitty nano";
        description = "Command that opens your editor.";
      };
    };

    bars = lib.genAttrs waylandWms (wm:
      lib.mkOption {
        type = bars;
        default =
          if wm == "qtile"
          then "waybar"
          else "noctalia";
        description = "Bar that starts with ${wm}.";
      });

    keybinds = lib.mkOption {
      type = lib.types.listOf keybind;
      default = [];
      description = "Shortcuts that work the same in every window manager. Lists from several files are joined.";
      example = lib.literalExpression ''
        [
          {
            key = "O";
            description = "OBS Studio";
            command = "obs";
          }
        ]
      '';
    };
  };

  config = lib.mkIf (cfg.enabledWms != []) {
    doom.home.desktop.keybinds = import ../../configs/home/keybinds.nix {inherit (cfg) apps;};
  };
}
