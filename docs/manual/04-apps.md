# Apps

## Turn an app on or off

Every app that DoomFramework knows is already in `hosts/<host>/home.nix`, with `true` or `false` behind it. To get OBS Studio on Radahn, open `hosts/Radahn/home.nix`, find the line and change it:

```nix
video = {
  obs.enable = true; # recording and streaming
};
```

Run `update`. To remove the app, change it back to `false` and run `update` again. Nothing stays behind except the app's own data in your home folder.

Each host has its own list, so an app can be on for Malenia and off for Radahn.

## System-wide apps

A few apps need changes to the system itself, such as Steam. They are in `hosts/<host>/configuration.nix`:

```nix
programs.gaming.steam.enable = true;
```

## Choose default apps

Two things decide which app opens:

**The app for a shortcut.** Super+Return, Super+W, Super+T and Super+N use these commands:

```nix
desktop.apps = {
  terminal = "kitty";
  browser = "firefox";
  fileManager = "thunar";
  editor = "kitty nano";
};
```

**The app for a file.** Many apps have a `defaultFor` option. This makes Firefox open all web links:

```nix
firefox.enable = true;
firefox.defaultFor = true;
```

The app must also be turned on. Naming it here doesn't install it.

## Install a package that has no line

Most of Nixpkgs isn't in the list. Find the name first:

```sh
nix search nixpkgs inkscape
```

The quick way is to add it to one host. Put this in `hosts/<host>/home.nix`. Note the first line: the file now needs `pkgs`, the collection of all packages.

<!-- test:home -->
```nix
{pkgs, ...}: {
  home.packages = [
    pkgs.inkscape
    pkgs.audacity
  ];

  doom.home = {
    # everything that was here before
  };
}
```

This is fine for an app you want to try. When you keep it, or want it on more machines, make it a proper on/off app.

## Add a new on/off app

Say you want Inkscape in the list for good.

**1. Make the module.** Create `home/applications/graphics/vector/inkscape.nix`:

<!-- test:module -->
```nix
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.graphics.vector.inkscape;
in {
  options.doom.home.apps.graphics.vector.inkscape.enable = lib.mkEnableOption "Inkscape, for vector drawings";

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.inkscape];
  };
}
```

You don't have to import it anywhere. Every `.nix` file below `home/applications` is picked up by itself.

**2. Add the line** to `hosts/<host>/home.nix`, in the `graphics` part:

```nix
vector = {
  inkscape.enable = true; # vector drawings
};
```

**3. Tell Git and build.**

```sh
ga
update
```

That is the whole pattern. An option that is off by default, and what to do when it is on. Chapter 10 explains every line of it.

## Remove an app from the framework

Delete its file and its line in every `home.nix`, then run `ga` and `update`. If a line is left behind you get an error that says the option does not exist, and which file still uses it.

## Apps from outside Nixpkgs

**Flatpak** works for apps that aren't in Nixpkgs. Add this to `hosts/<host>/configuration.nix`:

<!-- test:system -->
```nix
services.flatpak.enable = true;
```

Flatpak apps aren't part of your configuration, so you have to install them again on a new machine.

**A program downloaded from a website** usually fails with "No such file or directory", because it looks for libraries in places that NixOS doesn't have. Turn on the compatibility layer and try again:

<!-- test:system -->
```nix
doom.system.runtime.fhs.enable = true;
```

**AppImages** run with `nix run nixpkgs#appimage-run -- file.AppImage`.

## Games

Steam is on for both desktops. In Steam, open Settings, then Compatibility, and turn on Steam Play for all titles. ProtonPlus installs extra Proton versions for games that need them. <https://www.protondb.com> shows what works for each game.
