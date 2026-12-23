# DoomFramework

One NixOS configuration for all my machines.

| Host | What it is | Desktop |
| --- | --- | --- |
| Malenia | Desktop, Ryzen 5 5600X and Intel Arc B570 | KDE Plasma |
| Radahn | Laptop, Core i5-11500H and NVIDIA RTX 3050 Ti | Hyprland |
| Morgott | Server (no hardware yet, so a placeholder) | none |
| Godrick, Mohg | Reserved, see the README in their folders | |

## Install

From the NixOS installer USB (replace `Radahn` with `Malenia` or `Morgott`). This **erases the disk you choose** after asking you to confirm the host name:

```sh
nix-shell -p git --run 'git clone https://github.com/MisguidedMercury/DoomFramework && cd DoomFramework && sudo nix --extra-experimental-features "nix-command flakes" run path:.#doom-install -- Radahn'
```

See [docs/status.md](docs/status.md) and [docs/install.md](docs/install.md) for firmware settings and post-install steps.

## Change something

1. Open `hosts/<host>/home.nix` for apps and the look, or `hosts/<host>/configuration.nix` for the system.
2. Change `false` to `true` (or the other way around).
3. Run `update`.

If something breaks, run `sudo nixos-rebuild switch --rollback`, or pick an older version in the menu when the machine starts.

A new file is invisible to Nix until you run `git add` on it.

## Where things are

| Folder | What is in it |
| --- | --- |
| `hosts/` | One folder per machine: its settings, apps, disk and hardware |
| `modules/` | What a system can do. Every part has an on/off option |
| `home/` | Apps, desktop and personal settings. Every part has an on/off option |
| `configs/` | Dotfiles: Waybar styles, Hyprland animations, Qtile, cheatsheets |
| `packages/` | Own scripts and the generator of the options list |
| `installer/` | `doom-install` and `doom-recover` |
| `docs/` | [Before you install](docs/status.md), [install](docs/install.md), [secrets](docs/secrets.md), [all options](docs/options.md), [the manual](docs/manual), which `nix build .#manual` turns into an e-book |

## Window managers

Turn on as many as you like under `doom.desktop.wms` and pick one at the login screen. Shortcuts are the same everywhere.

| Shortcut | What it does |
| --- | --- |
| Super+Return | Terminal |
| Super+D | App launcher |
| Super+Q | Close window |
| Super+F1 | List of all shortcuts |
| Super+V | Clipboard history |
| Super+Alt+B | Switch between Noctalia and Waybar |
| Super+X | Power menu |

`doom.home.desktop.bars` sets which bar each window manager starts with. A switch made with the shortcut is remembered until you run `doom-shell switch default`.

i3 only runs on X11. Noctalia and Waybar need Wayland, so i3 has its own simple bar.
