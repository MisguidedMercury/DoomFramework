# Hyprland: smooth animations, rounded corners and blur.
#
# Nix writes ~/.config/hypr/doom/vars.lua. The Lua files in configs/home/hyprland/lua read it.
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.desktop;
  hypr = cfg.hyprland;
  files = ../../../configs/home/hyprland;
  c = config.lib.stylix.colors;

  mods = m:
    lib.concatMapStringsSep " " (mod:
      {
        Mod = "SUPER";
        Shift = "SHIFT";
        Ctrl = "CTRL";
        Alt = "ALT";
      }
      .${
        mod
      })
    m;

  # "mods, key, description, action, arguments"
  shared = map (k: "${mods k.mods}, ${k.key}, ${k.description}, exec, ${k.command}") cfg.keybinds;

  b = m: key: description: action: {
    mods = m;
    inherit key description action;
  };
  directions = [
    ["left" "H" "l"]
    ["down" "J" "d"]
    ["up" "K" "u"]
    ["right" "L" "r"]
  ];
  numbers = lib.genList (i: i + 1) 10;
  key10 = n: toString (lib.mod n 10);

  own =
    [
      (b ["Mod"] "Q" "Close window" "killactive,")
      (b ["Mod"] "F" "Fullscreen" "fullscreen,")
      (b ["Mod" "Ctrl"] "F" "Maximize window" "fullscreen, 1")
      (b ["Mod" "Shift"] "F" "Float or tile window" "togglefloating,")
      (b ["Mod"] "P" "Keep window its own size" "pseudo,")
      (b ["Mod" "Shift"] "I" "Turn the layout split" "layoutmsg, togglesplit")
      (b ["Mod" "Alt"] "1" "Layout: dwindle" "layout, dwindle")
      (b ["Mod" "Alt"] "2" "Layout: master" "layout, master")
      (b ["Mod" "Alt"] "3" "Layout: scrolling" "layout, scrolling")
      (b ["Mod" "Alt"] "4" "Layout: monocle" "layout, monocle")
      (b ["Mod"] "Space" "Show or hide the scratchpad" "togglespecialworkspace,")
      (b ["Mod" "Shift"] "Space" "Move window to the scratchpad" "movetoworkspace, special")
      (b ["Mod" "Ctrl"] "Right" "Next workspace" "workspace, e+1")
      (b ["Mod" "Ctrl"] "Left" "Previous workspace" "workspace, e-1")
      (b ["Mod"] "mouse_down" "Next workspace" "workspace, e+1")
      (b ["Mod"] "mouse_up" "Previous workspace" "workspace, e-1")
      (b ["Alt"] "Tab" "Next window" "cyclenext,")
    ]
    ++ lib.concatMap (d: let
      arrow = lib.elemAt d 0;
      vi = lib.elemAt d 1;
      dir = lib.elemAt d 2;
    in
      lib.concatMap (key:
        [
          (b ["Mod"] key "Focus window ${arrow}" "movefocus, ${dir}")
          (b ["Mod" "Shift"] key "Move window ${arrow}" "movewindow, ${dir}")
        ]
        # Mod+Alt+letters are taken by other shortcuts.
        ++ lib.optional (key == arrow) (b ["Mod" "Alt"] key "Swap window ${arrow}" "swapwindow, ${dir}")) [arrow vi])
    directions
    ++ lib.concatMap (n: [
      (b ["Mod"] (key10 n) "Workspace ${toString n}" "workspace, ${toString n}")
      (b ["Mod" "Shift"] (key10 n) "Move window to workspace ${toString n}" "movetoworkspace, ${toString n}")
    ])
    numbers;

  animation = (import (files + "/animations/${hypr.animations}.nix") {}).wayland.windowManager.hyprland.settings.animations;

  vars = {
    modifier = "SUPER";
    inherit (hypr) keyboard;
    theme = {inherit (c) base01 base0C base0D;};
    env = lib.mapAttrsToList (k: v: "${k},${toString v}") hypr.env;
    execOnce = ["doom-session hyprland"];
    bindd = shared ++ map (k: "${mods k.mods}, ${k.key}, ${k.description}, ${k.action}") own;
    bindm = ["SUPER, mouse:272, movewindow" "SUPER, mouse:273, resizewindow"];
    monitorLines = [",preferred,auto,auto"] ++ hypr.monitors;
    animation = {
      enabled = animation.enabled or true;
      bezier = animation.bezier or [];
      animation = animation.animation or [];
    };
    windowRulesHyprlang = builtins.readFile (files + "/windowrules.conf");
  };
in {
  options.doom.home.desktop.hyprland = {
    animations = lib.mkOption {
      type = lib.types.enum (map (lib.removeSuffix ".nix") (lib.attrNames (builtins.readDir ../../../configs/home/hyprland/animations)));
      default = "ml4w-classic";
      description = "File name in configs/home/hyprland/animations, without `.nix`.";
    };
    monitors = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      example = ["DP-1,2560x1440@144,0x0,1" "HDMI-A-1,1920x1080@60,2560x0,1"];
      description = "Name, resolution and refresh rate, position, scale. `hyprctl monitors` shows the names. Others are detected.";
    };
    keyboard = {
      layout = lib.mkOption {
        type = lib.types.str;
        default = "us";
        description = "Keyboard layout.";
      };
      variant = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Keyboard variant, such as `dvorak`.";
      };
    };
    env = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {};
      description = "Environment variables for this session only.";
    };
    extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Lua code that runs after everything else.";
    };
  };

  config = lib.mkIf (lib.elem "hyprland" cfg.enabledWms) {
    doom.home.desktop.wmKeybinds.hyprland = own;

    xdg.configFile =
      {
        "hypr/hyprland.lua".text = ''
          -- Written by home/desktop/wms/hyprland.nix. Change things there or in hosts/<host>/home.nix.
          require("doom.vars")
          require("doom.settings")
          require("doom.monitors")
          require("doom.env")
          require("doom.animations")
          require("doom.window_rules")
          require("doom.layer_rules")
          require("doom.startup")
          require("doom.keybinds")
          ${hypr.extraConfig}
        '';
        "hypr/doom/vars.lua".text = "DOOM = ${lib.generators.toLua {} vars}\n";
      }
      // lib.listToAttrs (map (name: lib.nameValuePair "hypr/doom/${name}" {source = files + "/lua/${name}";})
        (lib.attrNames (builtins.readDir (files + "/lua"))));
  };
}
