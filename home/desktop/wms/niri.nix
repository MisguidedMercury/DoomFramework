# Niri: windows sit side by side on an endless strip that you scroll through.
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.desktop;
  c = config.lib.stylix.colors.withHashtag;
  h = import ../../../configs/home/wm-lib.nix {inherit lib;};
  chord = h.chord {
    Mod = "Mod";
    Shift = "Shift";
    Ctrl = "Ctrl";
    Alt = "Alt";
  } "+";

  own =
    [
      (h.bind ["Mod"] "Q" "Close window" "close-window")
      (h.bind ["Mod"] "F" "Fullscreen" "fullscreen-window")
      (h.bind ["Mod" "Ctrl"] "F" "Maximize window" "maximize-column")
      (h.bind ["Mod" "Shift"] "F" "Float or tile window" "toggle-window-floating")
      (h.bind ["Mod"] "R" "Next window width" "switch-preset-column-width")
      (h.bind ["Mod"] "Minus" "Narrower window" "set-column-width \"-10%\"")
      (h.bind ["Mod"] "Equal" "Wider window" "set-column-width \"+10%\"")
      (h.bind ["Mod"] "Comma" "Put window under the one to the left" "consume-window-into-column")
      (h.bind ["Mod"] "Period" "Take window out of its column" "expel-window-from-column")
      (h.bind ["Mod" "Ctrl"] "Right" "Next workspace" "focus-workspace-down")
      (h.bind ["Mod" "Ctrl"] "Left" "Previous workspace" "focus-workspace-up")
      (h.bind ["Mod"] "WheelScrollDown" "Next workspace" "focus-workspace-down")
      (h.bind ["Mod"] "WheelScrollUp" "Previous workspace" "focus-workspace-up")
    ]
    ++ h.eachDirection (dir: key: let
      what =
        if lib.elem dir ["left" "right"]
        then "column"
        else "window";
    in [
      (h.bind ["Mod"] key "Focus window ${dir}" "focus-${what}-${dir}")
      (h.bind ["Mod" "Shift"] key "Move window ${dir}" "move-${what}-${dir}")
    ])
    ++ lib.concatMap (n: [
      (h.bind ["Mod"] (h.key10 n) "Workspace ${toString n}" "focus-workspace ${toString n}")
      (h.bind ["Mod" "Shift"] (h.key10 n) "Move window to workspace ${toString n}" "move-column-to-workspace ${toString n}")
    ])
    h.numbers;

  options = key: lib.optionalString (lib.hasPrefix "WheelScroll" key) " cooldown-ms=150" + lib.optionalString (lib.hasPrefix "XF86" key) " allow-when-locked=true";
  line = k: action: "  ${chord k.mods k.key}${options k.key} { ${action}; }";
in {
  options.doom.home.desktop.niri.extraConfig = lib.mkOption {
    type = lib.types.lines;
    default = "";
    example = "output \"DP-1\" { mode \"2560x1440@144\"; }";
    description = "Text to add to Niri's config.kdl.";
  };

  config = lib.mkIf (lib.elem "niri" cfg.enabledWms) {
    doom.home.desktop.wmKeybinds.niri = own;

    xdg.configFile."niri/config.kdl".text = ''
      // Written by home/desktop/wms/niri.nix
      spawn-at-startup "doom-session" "niri"
      prefer-no-csd
      screenshot-path "~/Pictures/Screenshots/%Y-%m-%d_%H-%M-%S.png"
      hotkey-overlay { skip-at-startup; }

      input {
        keyboard { numlock; }
        touchpad { tap; natural-scroll; }
        focus-follows-mouse max-scroll-amount="0%"
      }

      layout {
        gaps 10
        center-focused-column "never"
        preset-column-widths { proportion 0.33333; proportion 0.5; proportion 0.66667; }
        default-column-width { proportion 0.5; }
        focus-ring {
          width 2
          active-gradient from="${c.base0D}" to="${c.base0C}" angle=45
          inactive-color "${c.base01}"
        }
        border { off; }
      }

      window-rule {
        geometry-corner-radius 10
        clip-to-geometry true
        draw-border-with-background false
      }
      window-rule {
        match app-id="^org\\.qt-project\\.qml$"
        match app-id="pavucontrol"
        match app-id="^dev\\.noctalia\\.Noctalia$"
        match title="^Picture-in-Picture$"
        open-floating true
      }

      binds {
      ${lib.concatMapStringsSep "\n" (k: line k "spawn-sh ${builtins.toJSON k.command}") cfg.keybinds}
      ${lib.concatMapStringsSep "\n" (k: line k k.action) own}
      }

      ${cfg.niri.extraConfig}
    '';
  };
}
