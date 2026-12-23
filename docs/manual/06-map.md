# A map of the folder

```text
DoomFramework/
├── flake.nix          what the configuration uses, and the list of hosts
├── flake.lock         the exact version of each of those
├── hosts/             one folder per machine
│   ├── base.nix       settings that all machines share
│   ├── boot.nix       start menu and boot settings
│   ├── common/disko/  the two disk layouts
│   └── Radahn/
│       ├── configuration.nix           the system
│       ├── home.nix                    apps and look
│       ├── disk.nix                    which disk, which layout
│       └── hardware-configuration.nix  written by the installer
├── modules/           what a system can do
├── home/              what your user can have
├── configs/           dotfiles and data
├── packages/          own scripts
├── installer/         doom-install and doom-recover
├── wallpapers/
└── docs/              guides, this book, and the list of all options
```

## Which file do I edit?

| I want to | File |
| --- | --- |
| Turn an app on or off | `hosts/<host>/home.nix` |
| Turn on a desktop, driver or service | `hosts/<host>/configuration.nix` |
| Change something on all machines | `hosts/base.nix` |
| Change shortcuts everywhere | `configs/home/keybinds.nix` |
| Change how Hyprland looks | `configs/home/hyprland/` |
| Change how an app is set up | its file in `home/applications/` |
| Add a new kind of app | a new file in `home/applications/` |
| Add a new system feature | a new file in `modules/` |
| Get newer versions | nothing, run `nix flake update` |

## From one line to a running program

This is what happens when you write `bat.enable = true;` in Radahn's `home.nix` and run `update`:

1. `flake.nix` says that there is a machine called Radahn, and hands it to `mkSystem` in `lib/helpers`.
2. `mkSystem` collects all the modules, plus `hosts/Radahn/configuration.nix`.
3. One of those modules starts Home Manager and gives it all files in `home/`, plus `hosts/Radahn/home.nix`.
4. `home/applications/system/shell/bat.nix` sees that its option is on, and asks for the package and its settings.
5. Nix builds the whole system in `/nix/store`, reusing everything that did not change.
6. The machine switches to the new build, and `bat` is there.

## Names of options

Our own options start with `doom.`. Their names follow the folders:

| File | Option |
| --- | --- |
| `modules/network/vpn/tailscale.nix` | `doom.network.vpn.tailscale.enable` |
| `home/applications/media/video/obs.nix` | `doom.home.apps.media.video.obs.enable` |

Everything without `doom.` in front comes from NixOS or Home Manager. You can always use those too, in the same files. When DoomFramework has no option for something, look it up in one of these places:

- NixOS options: <https://search.nixos.org/options>
- Home Manager options: <https://home-manager-options.extranix.com>
- DoomFramework options: `docs/options.md`, or Super+Ctrl+C

> **Where does an option go?** System options such as `services.` and `networking.` belong in `configuration.nix`. Home Manager options such as `programs.kitty.` and `home.packages` belong in `home.nix`. Some names exist in both, such as `programs.git`. If you put one in the wrong file you get "The option does not exist".
