# Sway: tiling that you arrange yourself. Its settings file works like the one of i3.
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.desktop;
  c = config.lib.stylix.colors.withHashtag;
  h = import ../../../configs/home/wm-lib.nix {inherit lib;};
  chord = h.chord {
    Mod = "Mod4";
    Shift = "Shift";
    Ctrl = "Ctrl";
    Alt = "Mod1";
  } "+";

  own =
    [
      (h.bind ["Mod"] "Q" "Close window" "kill")
      (h.bind ["Mod"] "F" "Fullscreen" "fullscreen toggle")
      (h.bind ["Mod" "Shift"] "F" "Float or tile window" "floating toggle")
      (h.bind ["Mod"] "B" "Next window goes to the right" "splith")
      (h.bind ["Mod"] "G" "Next window goes below" "splitv")
      (h.bind ["Mod"] "R" "Next layout" "layout toggle split tabbed stacking")
      (h.bind ["Mod"] "minus" "Narrower window" "resize shrink width 10 ppt")
      (h.bind ["Mod"] "equal" "Wider window" "resize grow width 10 ppt")
      (h.bind ["Mod"] "space" "Show or hide the scratchpad" "scratchpad show")
      (h.bind ["Mod" "Shift"] "space" "Move window to the scratchpad" "move scratchpad")
      (h.bind ["Mod" "Ctrl"] "Right" "Next workspace" "workspace next")
      (h.bind ["Mod" "Ctrl"] "Left" "Previous workspace" "workspace prev")
    ]
    ++ h.eachDirection (dir: key: [
      (h.bind ["Mod"] key "Focus window ${dir}" "focus ${dir}")
      (h.bind ["Mod" "Shift"] key "Move window ${dir}" "move ${dir}")
    ])
    ++ lib.concatMap (n: [
      (h.bind ["Mod"] (h.key10 n) "Workspace ${toString n}" "workspace number ${toString n}")
      (h.bind ["Mod" "Shift"] (h.key10 n) "Move window to workspace ${toString n}" "move container to workspace number ${toString n}")
    ])
    h.numbers;
in {
  options.doom.home.desktop.sway.extraConfig = lib.mkOption {
    type = lib.types.lines;
    default = "";
    example = "output DP-1 mode 2560x1440@144Hz";
    description = "Text to add to Sway's config.";
  };

  config = lib.mkIf (lib.elem "sway" cfg.enabledWms) {
    doom.home.desktop.wmKeybinds.sway = own;

    xdg.configFile."sway/config".text = ''
      # Written by home/desktop/wms/sway.nix
      floating_modifier Mod4 normal
      focus_follows_mouse yes
      gaps inner 10
      default_border pixel 2
      default_floating_border pixel 2
      client.focused          ${c.base0D} ${c.base0D} ${c.base00} ${c.base0C} ${c.base0D}
      client.focused_inactive ${c.base02} ${c.base02} ${c.base05} ${c.base02} ${c.base02}
      client.unfocused        ${c.base01} ${c.base01} ${c.base04} ${c.base01} ${c.base01}
      client.urgent           ${c.base08} ${c.base08} ${c.base00} ${c.base08} ${c.base08}

      input type:touchpad {
        tap enabled
        natural_scroll enabled
      }
      input type:keyboard xkb_numlock enabled

      for_window [app_id="org.qt-project.qml"] floating enable
      for_window [app_id="org.pulseaudio.pavucontrol"] floating enable
      for_window [app_id="dev.noctalia.Noctalia"] floating enable
      for_window [title="^Picture-in-Picture$"] floating enable, sticky enable

      ${lib.concatMapStringsSep "\n" (k: "bindsym ${lib.optionalString (k.mods == []) "--locked "}${chord k.mods k.key} exec ${k.command}") cfg.keybinds}
      ${lib.concatMapStringsSep "\n" (k: "bindsym ${chord k.mods k.key} ${k.action}") own}

      exec doom-session sway
      ${cfg.sway.extraConfig}
    '';
  };
}
