# Start here

DoomFramework is one folder of text files that describes all your computers. You change the text, run one command, and the computer becomes what the text says.

This book teaches you to do four things:

1. Run and change the machines you have (chapters 2 to 6).
2. Read and write the languages used in the folder (chapters 7 to 9).
3. Grow it: new apps, new modules, new machines (chapters 10 to 12).
4. Turn Morgott into a homelab you can rely on (chapters 13 to 21).

You don't have to read it in order. If you only want to turn on an app, go to chapter 4. If something is broken, go to chapter 22.

## The one idea behind NixOS

On most systems you install programs and edit settings one at a time. After a year nobody remembers what was changed, and a second machine never ends up quite the same.

On NixOS you never change the running system by hand. You describe the system in files, and NixOS builds it from the description. This has three results you will notice every day:

- **You can undo.** Every build is kept. If a change breaks something, you start the previous one.
- **You can repeat.** The same files give the same system on another machine.
- **You can read it.** Everything that is special about your machine is in one folder, with a history in Git.

The price is that some habits from other systems don't work here. There is no `apt install`, you can't edit files in `/etc`, and programs downloaded from websites often don't start. This book shows what to do instead.

## Words you will see everywhere

| Word | Meaning |
| --- | --- |
| Nix | The language and the tool that builds things |
| NixOS | The Linux system built with Nix |
| Nixpkgs | The collection of more than 100,000 packages that Nix builds from |
| Store | The folder `/nix/store`, where everything that was ever built lives. Read-only |
| Generation | One finished build of your system. The start menu lists them |
| Flake | A folder with a `flake.nix`, which pins exact versions of everything it uses |
| Module | A file that adds options, and says what happens when you set them |
| Option | One setting, such as `doom.desktop.wms.hyprland.enable` |
| Host | One of your machines |
| Home Manager | The part that manages your apps and dotfiles, not the system |

## Your machines

| Host | Hardware | Runs |
| --- | --- | --- |
| Malenia | Desktop, Ryzen 5 5600X, Intel Arc B570 | KDE Plasma |
| Radahn | Laptop, Core i5-11500H, NVIDIA RTX 3050 Ti | Hyprland |
| Morgott | None yet | Server, no desktop |
| Godrick, Mohg | Reserved | Not in use |

You log in as `mercury` on all of them.

## How to read the examples

Commands start with nothing in front of them. Type them in a terminal:

```sh
update
```

Text in angle brackets is for you to replace. `hosts/<host>/home.nix` means `hosts/Radahn/home.nix` when you are on Radahn.

When an example shows only part of a file, `...` stands for the parts that stay the same.
