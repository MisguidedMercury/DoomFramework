# Every day

## Change, build, save

Nearly everything you do follows the same four steps:

1. **Edit** a file in `~/DoomFramework`.
2. **Build and switch** with `update`.
3. **Check** that it works.
4. **Save** it to Git with `ga`, `gc "What I changed"` and `gp`.

`update` stands for `nh os switch`. It builds the new system, shows which packages change, asks for confirmation and switches to it. If the build fails, nothing changes on your machine.

> **A new file is invisible until you run `ga`.** Nix only sees files that Git knows. "No such file or directory" for a file that is clearly there nearly always means this.

## Try before you keep

| Command | What it does |
| --- | --- |
| `nh os build` | Only builds. A quick way to look for mistakes |
| `nh os test` | Switches, but the next restart brings the old system back |
| `nh os boot` | Doesn't switch now, but uses the new system from the next restart |
| `nh os switch` | Switches now and keeps it. The same as `update` |

Use `boot` for changes to the kernel, graphics driver or desktop. Use `test` when you are not sure.

## Go back

If the machine still works:

```sh
sudo nixos-rebuild switch --rollback
```

If it doesn't start, restart it and pick an older generation in the start menu. The menu is only visible for one second, so hold the space bar while the machine starts.

Going back changes the system, not your files in `~/DoomFramework`. Fix or undo the change there too, or the next `update` brings the problem back:

```sh
git diff                  # what did I change?
git restore <file>        # throw away changes to one file
```

## Get newer versions

Your configuration follows `nixos-unstable`, which gets new versions all the time. Nothing changes on your machine until you ask for it, because `flake.lock` pins the exact version of everything.

```sh
cd ~/DoomFramework
nix flake update          # get the newest versions
nh os boot                # build them
```

Restart, use the machine for a while, then save `flake.lock`:

```sh
ga
gc "Update everything"
gp
```

Once every week or two is a good rhythm. If the new versions cause trouble, go back to the old file:

```sh
git restore flake.lock    # before you saved it
git revert <commit>       # after you saved it
update
```

To update only one part, name it: `nix flake update nixpkgs`.

## Clean up

Every generation keeps its programs on the disk. Old ones are removed every week, after seven days. To clean up now and keep the last three:

```sh
garbage
```

You can't go back to a generation that is gone, so don't clean up right after a big change.

## Use a program once

```sh
nix run nixpkgs#cowsay -- hello      # run it once
nix shell nixpkgs#ffmpeg             # have it in this terminal
nix search nixpkgs video editor      # find packages
```

None of these change your system. The web version of the search is <https://search.nixos.org>.
