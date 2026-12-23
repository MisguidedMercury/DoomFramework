# When something goes wrong

## Read the error

Nix prints a lot. Read from the **bottom** up. The last lines that start with `error:` tell you what is wrong, and the lines with `at /nix/store/...-source/hosts/Radahn/home.nix:42:7` tell you where: file, line 42, character 7.

For more detail, add `--show-trace`.

## Errors when building

| Message | Meaning | What to do |
| --- | --- | --- |
| `syntax error, unexpected ...` | A `;`, `}` or `"` is missing | Look at the line it names, and the one before |
| `undefined variable 'pkgs'` | The name isn't known here | Add it to `{ ... }:` at the top of the file |
| `The option '...' does not exist` | Typing mistake, or the wrong file | Check the spelling. System options go in `configuration.nix`, Home Manager options in `home.nix` |
| `attribute '...' missing` | There is no package or name like that | Search at search.nixos.org |
| `has conflicting definition values` | Two files disagree | Remove one, or use `lib.mkForce` |
| `is not of type ...` | For example text where a list is expected | Compare with the example in the docs |
| `No such file or directory`, but the file is there | Git doesn't know the file | `ga` |
| `infinite recursion encountered` | A value depends on itself | Often `config` used in `imports`, or an option that sets itself |
| `hash mismatch` | A download changed | Replace the old hash with the one after `got:` |
| `is marked as insecure` | The package has known holes | Use another program, or wait for an update |
| `Failed assertions` | A module found a contradiction | Read the message. It says what to change |
| `would be clobbered` | A real file is in the way | Move that file away and run `update` again |
| `No space left on device` | The disk is full | `garbage` |

A package that doesn't **build** right after an update is usually not your fault. Go back with `git restore flake.lock` and try again in a few days.

## The machine doesn't start

1. In the start menu, choose an older version.
2. When you're in, find the mistake. `git diff` and `git log` show what changed.
3. Fix it and run `update`.

If the menu doesn't appear either, start from the USB drive and use `doom-recover`, as described in `docs/install.md`.

## The desktop doesn't start

1. On the login screen, choose another session.
2. Or press Ctrl+Alt+F3, log in there, and look at the messages:

```sh
journalctl --user -b -p warning
journalctl -b -u display-manager
```

3. Run `git restore .` if you haven't committed the change yet, then `update`.

## Common questions

**The bar is gone.** Press Super+Shift+B, or run `doom-shell noctalia`. If that fails: `journalctl --user -u noctalia -e`.

**An app looks different from the others.** Some apps ignore the system's look. Search for its name together with "Stylix".

**A program from the internet doesn't start.** "No such file or directory" for a file that is there means it expects a normal Linux. Look for it in Nixpkgs first. If it isn't there, try `nix run nixpkgs#steam-run -- ./program`.

**A setting I changed in the app is back to the old one.** The configuration sets it. Change it there.

**No sound.** Open the volume settings and check the output device. Then `systemctl --user restart pipewire`.

## Find the change that broke it

You know it worked last week, and there were twenty commits since. Git finds the culprit:

```sh
git bisect start
git bisect bad                  # now it's broken
git bisect good <old-commit>    # then it worked
# test, then say "git bisect good" or "git bisect bad", and repeat
git bisect reset                # when you're done
```

## Where to ask

- <https://discourse.nixos.org>, the forum
- <https://wiki.nixos.org>, with a page on most hardware and programs
- <https://github.com/NixOS/nixpkgs/issues>, when a package is broken

Include the error, the part of the configuration it is about, and the output of `nix-info -m`. Never post passwords or keys.
