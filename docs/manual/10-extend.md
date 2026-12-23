# Writing your own modules and packages

Chapter 4 added a simple app. This chapter goes further.

## A module with real settings

Home Manager knows how to set up hundreds of programs. When it knows yours, use its `programs.` options instead of only installing the package. This is a module for the terminal file manager Yazi. Create `home/applications/system/shell/yazi.nix`:

<!-- test:module -->
```nix
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.yazi;
in {
  options.doom.home.apps.system.shell.yazi = {
    enable = lib.mkEnableOption "Yazi, a file manager in the terminal";
    showHidden = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Show files that start with a dot.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      settings.mgr.show_hidden = cfg.showHidden;
    };
  };
}
```

How did I know the names `enableZshIntegration` and `settings`? From <https://home-manager-options.extranix.com>. Search for the program there before you write a module.

## Bring your own dotfile

When Home Manager doesn't know the program, put its settings file in place yourself:

<!-- test:home -->
```nix
xdg.configFile."myapp/config.toml".text = ''
  theme = "dark"
'';
```

That creates `~/.config/myapp/config.toml`. For a longer file, keep it in `configs/home/myapp/` and use `.source = ../../configs/home/myapp/config.toml;` instead of `.text`. The path is relative to the file you write it in.

Files made this way are read-only. If a program must change its own settings, don't manage that file.

If `update` complains that a file "would be clobbered", a real file is already there. Move it away and run `update` again.

## A system module with a service

A **service** runs in the background, and systemd takes care of it. This one checks every day how full the disk is and writes a warning to the log. Create `modules/system/storage/disk_warning.nix`:

<!-- test:sysmodule -->
```nix
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.system.storage.disk_warning;
in {
  options.doom.system.storage.disk_warning = {
    enable = lib.mkEnableOption "a daily warning when the disk is nearly full";
    percent = lib.mkOption {
      type = lib.types.ints.between 1 99;
      default = 85;
      description = "Warn above this percentage.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.disk-warning = {
      description = "Check how full the disk is";
      serviceConfig.Type = "oneshot";
      path = [pkgs.coreutils];
      script = ''
        used="$(df --output=pcent / | tail -1 | tr -dc 0-9)"
        if [ "$used" -gt ${toString cfg.percent} ]; then
          echo "The disk is $used% full"
        fi
      '';
    };

    systemd.timers.disk-warning = {
      wantedBy = ["timers.target"];
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true; # run later if the machine was off
      };
    };
  };
}
```

Turn it on with `doom.system.storage.disk_warning.enable = true;`. Then look at it:

```sh
systemctl list-timers                 # when does it run?
sudo systemctl start disk-warning     # run it now
journalctl -u disk-warning            # what did it say?
```

## A package that isn't in Nixpkgs

A package is a recipe: where the source is, what it needs, how to build it. For a program written in Go, Rust or Python there are helpers that do most of the work. This is the shape for a Rust program:

```nix
pkgs.rustPlatform.buildRustPackage rec {
  pname = "example";
  version = "1.2.0";

  src = pkgs.fetchFromGitHub {
    owner = "someone";
    repo = "example";
    tag = "v${version}";
    hash = "";
  };

  cargoHash = "";
}
```

Leave the hashes empty at first. The build fails and tells you the right one after `got:`. Paste it in, and do the same for the next one.

`nix run nixpkgs#nix-init` asks for a link and writes the whole recipe for you.

Put the recipe in `packages/example.nix` and use it with `pkgs.callPackage`. Don't put it below `modules/` or `home/`, because everything there must be a module.

## Change an existing package

```nix
nixpkgs.overlays = [
  (final: prev: {
    btop = prev.btop.override {cudaSupport = true;};
  })
];
```

An **overlay** changes Nixpkgs for your whole system. `prev` is the old collection and `final` the finished one. The changed package is built on your own machine, which takes time, so use this only when an option can't do the job.

## A place for each project

Don't install compilers for the whole system when one project needs them. Put a `flake.nix` in the project instead:

<!-- test:flake -->
```nix
{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
  in {
    devShells.x86_64-linux.default = pkgs.mkShell {
      packages = [
        pkgs.nodejs
        pkgs.python3
      ];
    };
  };
}
```

In that folder, `nix develop` opens a terminal with exactly those tools. On another machine it gives you the same versions.

## Check your work

```sh
nix fmt .             # tidy up the layout
nix flake check       # look for mistakes in all hosts
nh os build           # build this machine without switching
```

After you add options, bring the list up to date:

```sh
nix build .#options && cat result > docs/options.md
```
