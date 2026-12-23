"""Qtile settings. Check a change with `qtile check`, then load it with Mod+Ctrl+R."""

import json
import subprocess
from pathlib import Path

from libqtile import hook, layout, qtile
from libqtile.backend.wayland import InputConfig
from libqtile.config import Click, Drag, DropDown, Group, Key, Match, ScratchPad, Screen
from libqtile.lazy import lazy

# Shortcuts and colors that Nix wrote (home/desktop/wms/qtile.nix).
doom = json.loads((Path(__file__).parent / "doom.json").read_text())
colors = doom["colors"]

mod = "mod4"
MODS = {"Mod": mod, "Shift": "shift", "Ctrl": "control", "Alt": "mod1"}

# Shortcuts shared by every window manager.
keys = [
    Key(
        [MODS[m] for m in bind["mods"]],
        bind["key"].lower() if len(bind["key"]) == 1 else bind["key"],
        lazy.spawn(bind["command"], shell=True),
        desc=bind["description"],
    )
    for bind in doom["keybinds"]
]

# Shortcuts for windows.
keys += [
    Key([mod], "q", lazy.window.kill(), desc="Close window"),
    Key([mod], "f", lazy.window.toggle_fullscreen(), desc="Fullscreen"),
    Key([mod, "shift"], "f", lazy.window.toggle_floating(), desc="Float or tile window"),
    Key([mod], "r", lazy.next_layout(), desc="Next layout"),
    Key([mod], "minus", lazy.layout.grow_left(), desc="Narrower window"),
    Key([mod], "equal", lazy.layout.grow_right(), desc="Wider window"),
    Key([mod, "control"], "r", lazy.reload_config(), desc="Reload the settings"),
    Key([mod, "control"], "Right", lazy.screen.next_group(), desc="Next workspace"),
    Key([mod, "control"], "Left", lazy.screen.prev_group(), desc="Previous workspace"),
]

for name, names in {
    "left": ("Left", "h"),
    "down": ("Down", "j"),
    "up": ("Up", "k"),
    "right": ("Right", "l"),
}.items():
    for key in names:
        keys += [
            Key([mod], key, getattr(lazy.layout, name)(), desc=f"Focus window {name}"),
            Key([mod, "shift"], key, getattr(lazy.layout, f"shuffle_{name}")(), desc=f"Move window {name}"),
        ]

# Workspaces. Qtile calls them groups.
groups = [Group(str(n)) for n in range(1, 11)]
for group in groups:
    key = group.name[-1]
    keys += [
        Key([mod], key, lazy.group[group.name].toscreen(), desc=f"Workspace {group.name}"),
        Key([mod, "shift"], key, lazy.window.togroup(group.name), desc=f"Move window to workspace {group.name}"),
    ]

groups.append(ScratchPad("scratchpad", [DropDown("term", doom["terminal"], height=0.5, opacity=0.95)]))
keys.append(Key([mod], "space", lazy.group["scratchpad"].dropdown_toggle("term"), desc="Drop-down terminal"))

look = {
    "border_width": 2,
    "margin": 5,
    "border_focus": colors["base0D"],
    "border_normal": colors["base01"],
}
layouts = [
    layout.Columns(**look, border_on_single=True),
    layout.Bsp(**look),
    layout.MonadTall(**look),
    layout.Max(),
]
floating_layout = layout.Floating(
    **look,
    float_rules=[
        *layout.Floating.default_float_rules,
        Match(wm_class="org.qt-project.qml"),
        Match(wm_class="org.pulseaudio.pavucontrol"),
        Match(wm_class="dev.noctalia.Noctalia"),
        Match(title="Picture-in-Picture"),
    ],
)

# No bar here: Waybar or Noctalia makes its own room.
screens = [Screen()]

mouse = [
    Drag([mod], "Button1", lazy.window.set_position_floating(), start=lazy.window.get_position()),
    Drag([mod], "Button3", lazy.window.set_size_floating(), start=lazy.window.get_size()),
    Click([mod], "Button2", lazy.window.bring_to_front()),
]

# Only used on Wayland.
wl_input_rules = {
    "type:touchpad": InputConfig(tap=True, natural_scroll=True),
}

follow_mouse_focus = True
auto_fullscreen = True
focus_on_window_activation = "smart"
reconfigure_screens = True
wmname = "qtile"


@hook.subscribe.startup_once
def start_session():
    if qtile.core.name == "wayland":
        subprocess.Popen(["doom-session", "qtile"])
