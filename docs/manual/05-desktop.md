# Desktops and window managers

A **desktop environment** such as KDE Plasma comes with everything: panel, settings, file manager. A **window manager** only arranges windows. DoomFramework adds the rest: bar, launcher, notifications, lock screen and wallpaper.

## Turn them on

In `hosts/<host>/configuration.nix`:

```nix
desktop = {
  des = {
    plasma.enable = true;
  };
  wms = {
    hyprland.enable = true;
    qtile.enable = true;
  };
  dms.sddm.enable = true;
  dms.defaultSession = "hyprland";
};
```

Turn on as many as you like. You pick one on the login screen, below the password. `defaultSession` is what gets picked for you: `plasma`, `hyprland`, `niri`, `sway`, `mango`, `river`, `qtile` or `none+i3`.

| Window manager | What is special |
| --- | --- |
| Hyprland | Animations, blur, several layouts. The most polished |
| Niri | Windows on an endless strip that you scroll sideways |
| Sway | Calm and very stable. You arrange the tiles yourself |
| Mango | Small and fast, with many layouts |
| River | Set up by a shell script |
| Qtile | Written and set up in Python. Runs on Wayland |
| i3 | The classic, only on X11 |

## Shortcuts

`Super` is the Windows key. These are the same in every window manager:

| Shortcut | What it does |
| --- | --- |
| Super+Return | Terminal |
| Super+W | Web browser |
| Super+T | File manager |
| Super+N | Editor |
| Super+D | App launcher |
| Super+V | Clipboard history |
| Super+E | Emoji |
| Super+Tab | Overview |
| Super+F1 | List of all shortcuts, with search |
| Super+Ctrl+C | Cheatsheets |
| Super+S | Screenshot of an area |
| Super+Ctrl+S | Screenshot of everything |
| Super+Shift+W | Choose a wallpaper |
| Super+Alt+B | Switch between Noctalia and Waybar |
| Super+X | Power menu |
| Super+Ctrl+L | Lock |
| Super+Shift+C | Log out |

And for windows:

| Shortcut | What it does |
| --- | --- |
| Super+Q | Close window |
| Super+F | Fullscreen |
| Super+Shift+F | Float or tile |
| Super+arrows, or H J K L | Go to the window in that direction |
| Super+Shift+arrows | Move the window |
| Super+1 to 9 | Go to that workspace |
| Super+Shift+1 to 9 | Move the window there |

### Add a shortcut for every window manager

In `hosts/<host>/home.nix`:

<!-- test:home-doom -->
```nix
desktop.keybinds = [
  {
    mods = ["Mod"];
    key = "O";
    description = "OBS Studio";
    command = "obs";
  }
];
```

It shows up in the Super+F1 list by itself. Look there first, so you don't use a key twice. To change the built-in ones, edit `configs/home/keybinds.nix`. That file is shared by all hosts.

### Add something to one window manager

Each one has an `extraConfig` option that takes text in its own language:

<!-- test:home-doom -->
```nix
desktop.niri.extraConfig = ''
  output "DP-1" { mode "2560x1440@144"; }
'';
```

The same works for `sway`, `mango`, `river`, `i3` and `hyprland`. Qtile's settings are in `configs/home/qtile/config.py`.

## The bars

**Noctalia** is a complete shell: bar, launcher, control center, notifications, lock screen and wallpaper. **Waybar** is only a bar. When Waybar runs, DoomFramework starts separate programs for the other jobs.

`desktop.bars` sets what each window manager starts with:

```nix
bars = {
  hyprland = "noctalia";
  qtile = "waybar";
};
```

The choices are `"noctalia"`, `"waybar"` and `"none"`. Super+Alt+B switches while you work, and that choice is remembered. To go back to what `home.nix` says:

```sh
doom-shell switch default
```

### Noctalia

Right-click the bar, or press Super+Alt+P, to open its settings. What you change there is saved in `~/.local/state/noctalia/settings.toml`, and it wins over the configuration.

Settings you want on every machine belong in `home.nix`:

<!-- test:home-doom -->
```nix
desktop.noctalia.settings = {
  bar.main.position = "bottom";
};
```

If a setting in `home.nix` seems to do nothing, you probably changed it in the settings window before. Noctalia's own documentation is at <https://docs.noctalia.dev/v5/>.

### Waybar

There are 21 styles in `configs/home/waybar/styles`. Pick one by its file name:

```nix
waybar.style = "simple";
```

The styles were made for Hyprland. DoomFramework translates them for the other window managers, so any style works anywhere.

To make your own, copy the one you like best:

```sh
cp configs/home/waybar/styles/simple.nix configs/home/waybar/styles/mine.nix
ga
```

Set `waybar.style = "mine";` and edit the copy. Its first part (`settings`) is about what is on the bar. The second part (`style`) is CSS and is about how it looks. Chapter 9 explains both.

The weather on the bar finds your location from your internet address. To avoid that, give it a place in `home.nix`:

<!-- test:home -->
```nix
home.sessionVariables = {
  WEATHER_LAT = "41.88";
  WEATHER_LON = "-87.63";
  WEATHER_UNITS = "imperial";
};
```

## Colors, wallpaper and fonts

`theme.enable = true` gives all apps the same colors. It is on for Radahn. On Malenia it is off, because KDE has its own themes in System Settings.

```nix
theme.wallpaper = ../../wallpapers/Rainnight.jpg;
theme.colors = ../../configs/home/theme/rainnight.yaml;
```

- **A ready-made color scheme:** write its name, such as `theme.colors = "catppuccin-mocha";`. All names are at <https://tinted-theming.github.io/tinted-gallery/>.
- **Colors from your wallpaper:** write `theme.colors = null;`. The first build takes longer.
- **Your own colors:** copy `configs/home/theme/rainnight.yaml` and change the values.

A scheme has 16 colors. `base00` is the background, `base05` the text, `base08` to `base0F` are the accents.

The wallpaper in `home.nix` is the one for the first login and the lock screen. After that, choose another with Super+Shift+W. It looks in `~/Pictures/Wallpapers`.

## Hyprland on Radahn

Monitors are detected. To set them yourself, find the names with `hyprctl monitors`:

<!-- test:home-doom -->
```nix
desktop.hyprland.monitors = [
  "DP-1,2560x1440@144,0x0,1"
  "HDMI-A-1,1920x1080@60,2560x0,1"
];
```

The parts are name, resolution with refresh rate, position and scale.

The feel of the animations has 12 choices in `configs/home/hyprland/animations`:

```nix
hyprland.animations = "ml4w-fast";
```

Super+Alt+1 to 4 change the layout: dwindle, master, scrolling and monocle. Super+Space shows and hides a scratchpad for windows you need now and then.

The look (gaps, blur, corners) is in `configs/home/hyprland/lua/settings.lua`. Window rules are in `configs/home/hyprland/windowrules.conf`.

## Clipboard history

Everything you copy is remembered, in every desktop. In window managers press Super+V. In KDE press Super+Shift+V. Passwords you copy are stored too, so empty the history now and then:

```sh
cliphist wipe
```
