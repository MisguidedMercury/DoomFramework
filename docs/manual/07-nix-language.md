# The Nix language

Nix is a small language for describing data. It has no loops and no variables that change. You write what things are, not what to do step by step.

Try everything in this chapter live:

```sh
nix repl
```

Type an expression and press Enter to see its value. Type `:q` to leave.

## Values

```nix
"text"              # a string
42                  # a number
true                # yes or no
null                # nothing
./disk.nix          # a path, relative to this file
[ 1 2 3 ]           # a list: spaces between the items, no commas
{ name = "Radahn"; }  # a set: names with values, each one ends with ;
```

A comment starts with `#` and runs to the end of the line.

Long text goes between two pairs of single quotes. The indentation in front is removed:

```nix
''
  first line
  second line
''
```

## Sets

Sets are the heart of Nix. Your whole configuration is one big set.

```nix
{
  doom = {
    desktop = {
      wms = {
        qtile.enable = true;
      };
    };
  };
}
```

You can write the same with dots:

```nix
{ doom.desktop.wms.qtile.enable = true; }
```

Both mean exactly the same, and you can mix them. Use nesting when you set several things in one place, and dots for a single one.

Read a value with a dot, and give a fallback with `or`:

```nix
let host = { name = "Radahn"; }; in host.name          # "Radahn"
let host = { name = "Radahn"; }; in host.user or "me"  # "me"
```

Join two sets with `//`. The right one wins:

```nix
{ a = 1; b = 2; } // { b = 3; }   # { a = 1; b = 3; }
```

## Names for values

`let ... in` gives names to values. They exist only in the part after `in`:

```nix
let
  user = "mercury";
  home = "/home/${user}";
in
  "${home}/Documents"     # "/home/mercury/Documents"
```

`${...}` puts a value into a string. To write those characters literally, use `\${` in normal strings and `''${` in long ones. You need that a lot when you write shell scripts inside Nix.

## Functions

A function is an input, a colon and a result. You call it by writing the input after it, without brackets:

```nix
let
  double = x: x * 2;
in
  double 21               # 42
```

For more than one input, write more colons:

```nix
let
  add = a: b: a + b;
in
  add 1 2                 # 3
```

Many functions take a set and pick out what they need. This is what you see at the top of nearly every file:

```nix
{ config, lib, pkgs, ... }: {
  # the result
}
```

It reads: "I am a function. Give me a set that has at least `config`, `lib` and `pkgs`. There may be more (`...`), but I don't use the rest." When you see "undefined variable 'pkgs'", this line at the top is missing `pkgs`.

## Choosing

```nix
if cores > 8 then "big" else "small"
```

There is always an `else`, because the result has to be something.

## Shorter ways to write things

`inherit` copies names into a set:

```nix
let
  name = "Radahn";
in
  { inherit name; }       # the same as { name = name; }
```

`with` opens a set, so that you don't have to repeat its name:

```nix
with pkgs; [ git vim ]    # the same as [ pkgs.git pkgs.vim ]
```

Use `with` only for short lists. In a long file nobody can tell where a name comes from.

`import` reads another file and gives you its value:

```nix
import ./keybinds.nix { inherit apps; }
```

## Working with lists and sets

There are no loops. Functions from `lib` do that work:

```nix
map (n: n * 2) [ 1 2 3 ]                       # [ 2 4 6 ]
lib.filter (n: n > 1) [ 1 2 3 ]                # [ 2 3 ]
lib.concatStringsSep ", " [ "a" "b" ]          # "a, b"
lib.genAttrs [ "sway" "niri" ] (wm: "noctalia")
  # { niri = "noctalia"; sway = "noctalia"; }
lib.mapAttrsToList (k: v: "${k}=${v}") { A = "1"; }   # [ "A=1" ]
lib.optional true "yes"                        # [ "yes" ]
[ 1 2 ] ++ [ 3 ]                               # [ 1 2 3 ]
```

In `nix repl`, get `lib` first: start it in `~/DoomFramework`, type `:lf .`, and then `lib = inputs.nixpkgs.lib`.

## Laziness

Nix only works out a value when something needs it. This works, although dividing by zero is an error:

```nix
let
  a = 1 / 0;
  b = 2;
in
  b                       # 2
```

That is why the configuration can be huge and still build quickly, and why a mistake can hide in an app you never turned on.

## Look inside your own configuration

This is the best way to learn. In `~/DoomFramework`:

```sh
nix repl
```

```text
:lf .
lib = inputs.nixpkgs.lib
c = nixosConfigurations.Radahn.config
c.doom.desktop.wms.hyprland.enable
c.networking.hostName
c.home-manager.users.mercury.programs.kitty.settings
```

Press Tab after a dot to see what is there.

## Practice

1. In `nix repl`, write a function `greet` that turns `"Radahn"` into `"Hello, Radahn"`.
2. Make a list of the window managers that are on:
   `lib.attrNames (lib.filterAttrs (n: v: v.enable) c.doom.desktop.wms)`.
   Read it from the inside out and say in words what each part does.
3. Open `home/desktop/wms/sway.nix` and find a `let`, a function, a list that is made with `map`, and a string that contains a value.
