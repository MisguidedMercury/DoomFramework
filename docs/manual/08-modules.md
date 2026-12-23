# How modules work

A **module** is a Nix file that adds options, sets options, or both. NixOS reads all modules, joins what they say, and builds the system from the result.

## The three parts

<!-- test:module -->
```nix
{ config, lib, pkgs, ... }: let
  cfg = config.doom.home.apps.utility.accessories.greeter;
in {
  # 1. Other modules to include. Rarely needed here.
  imports = [];

  # 2. Which settings exist.
  options.doom.home.apps.utility.accessories.greeter = {
    enable = lib.mkEnableOption "a greeting in the terminal";
    text = lib.mkOption {
      type = lib.types.str;
      default = "Welcome back";
      description = "What the greeting says.";
    };
  };

  # 3. What happens when they are set.
  config = lib.mkIf cfg.enable {
    programs.zsh.initContent = "echo ${lib.escapeShellArg cfg.text}";
  };
}
```

- `cfg` is a short name for this module's own settings. Every module here has it.
- `lib.mkEnableOption` makes an on/off option that is off by default.
- `lib.mkOption` makes any other option. It has a type, a default and a description.
- `lib.mkIf` says: only do this when the condition is true.

A file that only sets options, such as your `home.nix`, can leave out the word `config` and write the settings directly.

## Types

The type decides what is allowed, and how values from several files are joined:

| Type | Allows | When set in two places |
| --- | --- | --- |
| `bool` | `true`, `false` | Error if they differ |
| `str` | text | Error if they differ |
| `int`, `port` | numbers | Error if they differ |
| `enum ["a" "b"]` | one of these | Error if they differ |
| `lines` | text | Joined, one below the other |
| `listOf str` | a list of text | Joined into one list |
| `attrsOf str` | a set of text | Joined into one set |
| `nullOr str` | text or `null` | Error if they differ |
| `path`, `package` | a file, a package | Error if they differ |

Lists being joined is what makes modules work together. Ten modules can each add packages to `home.packages`, and you get all of them.

## Who wins

When two files set the same single value, Nix doesn't guess. It stops with "conflicting definition values". You decide with a priority:

```nix
services.openssh.enable = lib.mkDefault false;   # a suggestion, anything else wins
services.openssh.enable = true;                  # normal
services.openssh.enable = lib.mkForce false;     # wins over everything
```

Modules should use `mkDefault` for things a host may want to change. In a host file, use `mkForce` only when a module leaves you no other way.

`lib.mkBefore` and `lib.mkAfter` put your part at the start or the end of a joined list or text.

## Where options come from

If you wonder who set something:

```sh
cd ~/DoomFramework
nix repl
```

```text
:lf .
o = nixosConfigurations.Radahn.options
:p o.networking.firewall.allowedTCPPorts.definitionsWithLocations
```

It lists every file that sets the option, and to what.

## How files are found

In `modules/modules.nix` and `home/home.nix`, a small function called `getFiles` collects every `.nix` file below certain folders. So a new module needs no import line. There are two rules:

- Every `.nix` file in those folders **must be a module**. Data and helper files go in `configs/` or `packages/`.
- Git has to know the file. Run `ga`.

## The rules DoomFramework follows

Keep to these and the folder stays easy to use when it is ten times as big:

1. One file, one feature.
2. The option has the same path as the file.
3. Everything is off until a host turns it on.
4. Hosts only choose. How something works is in a module.
5. If two hosts need the same ten lines, those lines belong in a module.
