# Qtile: a window manager written and set up in Python. It runs on Wayland here.
#
# The settings are in configs/home/qtile/config.py. This file gives it the
# shortcuts and colors, in ~/.config/qtile/doom.json.
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.desktop;
  h = import ../../../configs/home/wm-lib.nix {inherit lib;};
  c = config.lib.stylix.colors.withHashtag;

  # Only for the shortcut list. They are defined in config.py.
  own =
    [
      (h.bind ["Mod"] "Q" "Close window" "")
      (h.bind ["Mod"] "F" "Fullscreen" "")
      (h.bind ["Mod" "Shift"] "F" "Float or tile window" "")
      (h.bind ["Mod"] "R" "Next layout" "")
      (h.bind ["Mod"] "minus" "Narrower window" "")
      (h.bind ["Mod"] "equal" "Wider window" "")
      (h.bind ["Mod"] "space" "Show or hide the drop-down terminal" "")
      (h.bind ["Mod" "Ctrl"] "R" "Reload the settings" "")
      (h.bind ["Mod" "Ctrl"] "Right" "Next workspace" "")
      (h.bind ["Mod" "Ctrl"] "Left" "Previous workspace" "")
    ]
    ++ h.eachDirection (dir: key: [
      (h.bind ["Mod"] key "Focus window ${dir}" "")
      (h.bind ["Mod" "Shift"] key "Move window ${dir}" "")
    ])
    ++ lib.concatMap (n: [
      (h.bind ["Mod"] (h.key10 n) "Workspace ${toString n}" "")
      (h.bind ["Mod" "Shift"] (h.key10 n) "Move window to workspace ${toString n}" "")
    ])
    h.numbers;
in {
  config = lib.mkIf (lib.elem "qtile" cfg.enabledWms) {
    doom.home.desktop.wmKeybinds.qtile = own;

    xdg.configFile = {
      "qtile/config.py".source = ../../../configs/home/qtile/config.py;
      "qtile/doom.json".text = builtins.toJSON {
        inherit (cfg) keybinds;
        inherit (cfg.apps) terminal;
        colors = {inherit (c) base00 base01 base05 base0D;};
      };
    };
  };
}
