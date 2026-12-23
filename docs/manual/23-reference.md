# Reference

## Commands

| Command | What it does |
| --- | --- |
| `update` | Build and switch to the current configuration |
| `nh os test` | Switch, but only until the next restart |
| `nh os boot` | Use it from the next start |
| `nh os build` | Only build |
| `nix flake update` | Get the newest versions into `flake.lock` |
| `nixos-rebuild list-generations` | All versions of this system |
| `sudo nixos-rebuild switch --rollback` | Back to the version before |
| `garbage` | Remove old versions |
| `nix fmt .` | Tidy up the files |
| `nix search nixpkgs <word>` | Search for packages |
| `nix shell nixpkgs#<name>` | Try a package without installing it |
| `nix run nixpkgs#<name>` | Run it once |
| `nix repl` | Try the Nix language |
| `nix why-depends /run/current-system nixpkgs#<name>` | Why is this package here? |
| `doom-shell noctalia` / `waybar` | Switch the bar |
| `systemctl --failed` | What isn't running? |
| `journalctl -u <service> -e` | Messages of a service |

## Words

**Attribute, attribute set.** A name with a value, and a group of them: `{ a = 1; }`.

**Build.** Making a package or a system from its description.

**Closure.** A package together with everything it needs.

**Declarative.** You describe the result, not the steps.

**Derivation.** The exact recipe for a build that Nix makes from your code.

**Evaluate.** Working out what the configuration says, before anything is built.

**Flake.** A folder with a `flake.nix`, which lists what it uses and what it offers.

**Garbage collection.** Removing what no version needs any more.

**Generation.** One version of your system. You can go back to it.

**Hash.** A short fingerprint of data. If one letter changes, the hash is different.

**Home Manager.** The part that manages your apps and dotfiles.

**Host.** One of your machines.

**Lock file.** `flake.lock`, with the exact versions.

**Module.** A file that adds or sets options.

**Nixpkgs.** The collection of all packages and of NixOS itself.

**Option.** A setting.

**Overlay.** A change to Nixpkgs for your system.

**Reverse proxy.** A web server that passes requests on to services behind it. Here: Caddy.

**Store.** `/nix/store`, where everything Nix builds is kept. Read-only.

**Unit, service, timer.** Things that systemd runs, and when.

## Further reading

- <https://nix.dev>, tutorials from the Nix project
- <https://nixos.org/manual/nixos/unstable>, the NixOS manual
- <https://nix-community.github.io/home-manager>, the Home Manager manual
- <https://noogle.dev>, search for functions of the Nix language
- <https://wiki.hypr.land>, everything about Hyprland
- <https://docs.qtile.org>, everything about Qtile
