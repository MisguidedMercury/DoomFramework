# River: a script sets it up, and a separate program (rivertile) arranges the windows.
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.desktop;
  c = config.lib.stylix.colors;
  h = import ../../../configs/home/wm-lib.nix {inherit lib;};
  mods = m:
    if m == []
    then "None"
    else
      lib.concatMapStringsSep "+" (mod:
        {
          Mod = "Super";
          Shift = "Shift";
          Ctrl = "Control";
          Alt = "Alt";
        }
        .${
          mod
        })
      m;
  bit = n: toString (lib.foldl' (a: _: a * 2) 1 (lib.range 2 n));
  tags = lib.genList (i: i + 1) 9;

  own =
    [
      (h.bind ["Mod"] "Q" "Close window" "close")
      (h.bind ["Mod"] "F" "Fullscreen" "toggle-fullscreen")
      (h.bind ["Mod" "Shift"] "F" "Float or tile window" "toggle-float")
      (h.bind ["Mod"] "Space" "Move window to the main area" "zoom")
      (h.bind ["Mod"] "minus" "Smaller main area" "send-layout-cmd rivertile 'main-ratio -0.05'")
      (h.bind ["Mod"] "equal" "Bigger main area" "send-layout-cmd rivertile 'main-ratio +0.05'")
      (h.bind ["Mod"] "0" "Show all workspaces" "set-focused-tags 511")
    ]
    ++ h.eachDirection (dir: key: [
      (h.bind ["Mod"] key "Focus window ${dir}" "focus-view ${dir}")
      (h.bind ["Mod" "Shift"] key "Move window ${dir}" "swap ${dir}")
    ])
    ++ lib.concatMap (n: [
      (h.bind ["Mod"] (toString n) "Workspace ${toString n}" "set-focused-tags ${bit n}")
      (h.bind ["Mod" "Shift"] (toString n) "Move window to workspace ${toString n}" "set-view-tags ${bit n}")
    ])
    tags;
in {
  options.doom.home.desktop.river.extraConfig = lib.mkOption {
    type = lib.types.lines;
    default = "";
    example = "riverctl keyboard-layout de";
    description = "Shell commands that run when River starts.";
  };

  config = lib.mkIf (lib.elem "river" cfg.enabledWms) {
    doom.home.desktop.wmKeybinds.river = own;

    xdg.configFile."river/init" = {
      executable = true;
      text = ''
        #!/bin/sh
        # Written by home/desktop/wms/river.nix
        ${lib.concatMapStringsSep "\n" (k: "riverctl map normal ${mods k.mods} ${k.key} spawn ${lib.escapeShellArg k.command}") cfg.keybinds}
        ${lib.concatMapStringsSep "\n" (k: "riverctl map normal ${mods k.mods} ${k.key} ${k.action}") own}
        riverctl map-pointer normal Super BTN_LEFT move-view
        riverctl map-pointer normal Super BTN_RIGHT resize-view

        riverctl background-color 0x${c.base00}
        riverctl border-color-focused 0x${c.base0D}
        riverctl border-color-unfocused 0x${c.base01}
        riverctl border-width 2
        riverctl focus-follows-cursor normal
        riverctl set-repeat 50 300

        riverctl rule-add -app-id "org.qt-project.qml" float
        riverctl rule-add -app-id "org.pulseaudio.pavucontrol" float
        riverctl rule-add -app-id "dev.noctalia.Noctalia" float
        riverctl rule-add ssd

        doom-session river
        ${cfg.river.extraConfig}
        riverctl default-layout rivertile
        exec rivertile -view-padding 5 -outer-padding 5
      '';
    };
  };
}
