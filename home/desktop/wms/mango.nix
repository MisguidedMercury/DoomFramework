# Mango: a small tiling window manager with many layouts. Its workspaces are called tags.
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
    then "NONE"
    else
      lib.concatMapStringsSep "+" (mod:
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
  tags = lib.genList (i: i + 1) 9;

  own =
    [
      (h.bind ["Mod"] "Q" "Close window" "killclient,")
      (h.bind ["Mod"] "F" "Fullscreen" "togglefullscreen,")
      (h.bind ["Mod" "Ctrl"] "F" "Maximize window" "togglemaximizescreen,")
      (h.bind ["Mod" "Shift"] "F" "Float or tile window" "togglefloating,")
      (h.bind ["Mod"] "R" "Next layout" "switch_layout")
      (h.bind ["Mod"] "Space" "Show or hide the scratchpad" "toggle_scratchpad")
      (h.bind ["Mod" "Shift"] "Space" "Move window to the scratchpad" "minimized,")
      (h.bind ["Mod" "Ctrl"] "Right" "Next workspace" "viewtoright,0")
      (h.bind ["Mod" "Ctrl"] "Left" "Previous workspace" "viewtoleft,0")
      (h.bind ["Alt"] "Tab" "Next window" "focusstack,next")
    ]
    ++ h.eachDirection (dir: key: [
      (h.bind ["Mod"] key "Focus window ${dir}" "focusdir,${dir}")
      (h.bind ["Mod" "Shift"] key "Move window ${dir}" "move_client,${dir}")
    ])
    ++ lib.concatMap (n: [
      (h.bind ["Mod"] (toString n) "Workspace ${toString n}" "view,${toString n},0")
      (h.bind ["Mod" "Shift"] (toString n) "Move window to workspace ${toString n}" "tag,${toString n},0")
    ])
    tags;
in {
  options.doom.home.desktop.mango.extraConfig = lib.mkOption {
    type = lib.types.lines;
    default = "";
    description = "Text to add to Mango's config.conf.";
  };

  config = lib.mkIf (lib.elem "mango" cfg.enabledWms) {
    doom.home.desktop.wmKeybinds.mango = own;

    xdg.configFile."mango/config.conf".text = ''
      # Written by home/desktop/wms/mango.nix
      blur=1
      blur_layer=0
      shadows=1
      border_radius=10
      animations=1
      layer_animations=0
      animation_type_open=zoom
      animation_type_close=zoom
      animation_duration_open=300
      animation_duration_tag=300
      animation_duration_close=300

      gap_inner_horizontal=5
      gap_inner_vertical=5
      gap_outer_horizontal=10
      gap_outer_vertical=10
      border_px=2
      root_color=0x${c.base00}ff
      border_color=0x${c.base01}ff
      focus_color=0x${c.base0D}ff
      urgent_color=0x${c.base08}ff

      numlock_on=1
      tap_to_click=1
      trackpad_natural_scrolling=1
      sloppy_focus=1

      ${lib.concatMapStringsSep "\n" (n: "tag_rule=id:${toString n},layout_name:tile") tags}

      window_rule=is_floating:1,app_id:org.qt-project.qml
      window_rule=is_floating:1,app_id:org.pulseaudio.pavucontrol
      window_rule=is_floating:1,app_id:dev.noctalia.Noctalia

      ${lib.concatMapStringsSep "\n" (k: "bind=${mods k.mods},${k.key},spawn_shell,${k.command}") cfg.keybinds}
      ${lib.concatMapStringsSep "\n" (k: "bind=${mods k.mods},${k.key},${k.action}") own}
      mousebind=SUPER,btn_left,moveresize,curmove
      mousebind=SUPER,btn_right,moveresize,curresize
      axisbind=SUPER,UP,viewtoleft_have_client
      axisbind=SUPER,DOWN,viewtoright_have_client

      exec_once=doom-session mango
      ${cfg.mango.extraConfig}
    '';
  };
}
