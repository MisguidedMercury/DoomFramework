# i3: like Sway, but on X11. Noctalia and Waybar need Wayland, so i3 has its own bar.
{
  config,
  lib,
  pkgs,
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
  options.doom.home.desktop.i3.extraConfig = lib.mkOption {
    type = lib.types.lines;
    default = "";
    description = "Text to add to i3's config.";
  };

  config = lib.mkIf (lib.elem "i3" cfg.enabledWms) {
    doom.home.desktop.wmKeybinds.i3 = own;
    home.packages = with pkgs; [dunst feh i3lock i3status maim xclip];

    xdg.configFile."i3/config".text = ''
      # Written by home/desktop/wms/i3.nix
      font pango:JetBrainsMono Nerd Font 11
      floating_modifier Mod4
      gaps inner 10
      default_border pixel 2
      client.focused          ${c.base0D} ${c.base0D} ${c.base00} ${c.base0C} ${c.base0D}
      client.focused_inactive ${c.base02} ${c.base02} ${c.base05} ${c.base02} ${c.base02}
      client.unfocused        ${c.base01} ${c.base01} ${c.base04} ${c.base01} ${c.base01}

      bar {
        status_command i3status
        colors {
          background ${c.base00}
          statusline ${c.base05}
          focused_workspace  ${c.base0D} ${c.base0D} ${c.base00}
          inactive_workspace ${c.base01} ${c.base01} ${c.base05}
        }
      }

      ${lib.concatMapStringsSep "\n" (k: "bindsym ${chord k.mods k.key} exec --no-startup-id ${k.command}") cfg.keybinds}
      ${lib.concatMapStringsSep "\n" (k: "bindsym ${chord k.mods k.key} ${k.action}") own}

      exec --no-startup-id doom-session i3
      exec --no-startup-id dunst
      exec --no-startup-id feh --bg-fill ${cfg.theme.wallpaper}
      ${cfg.i3.extraConfig}
    '';
  };
}
