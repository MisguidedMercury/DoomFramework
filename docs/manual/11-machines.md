# Adding and changing machines

## A new desktop or server

Say you get a laptop and call it Melina.

**1. Copy the host that is most like it.**

```sh
cd ~/DoomFramework
cp -r hosts/Radahn hosts/Melina
```

**2. Mark the hardware as unknown.** Replace the content of `hosts/Melina/hardware-configuration.nix` with this one line. The installer then detects the hardware by itself:

```nix
# PLACEHOLDER
{}
```

**3. Adjust `configuration.nix`.** Choose the graphics part that fits:

| Graphics | What to write |
| --- | --- |
| NVIDIA | `hardware.graphics.nvidia.enable = true;` |
| A laptop with Intel and NVIDIA | the same, plus `hardware.graphics.nvidia.laptop.enable = true;` (chapter 2) |
| Intel Arc | `hardware.graphics.intel_arc.enable = true;` |
| AMD or built-in graphics | neither. The normal driver is right |

RTX 50 cards and newer also need `hardware.graphics.nvidia.open = true;`.

For a laptop also look at `doom.hardware.power` in `docs/options.md`: battery limits, and what happens when you close the lid.

**4. Add it to `flake.nix`.**

```nix
nixosConfigurations = {
  Malenia = mkSystem {host = "Malenia";};
  Radahn = mkSystem {host = "Radahn";};
  Morgott = mkSystem {host = "Morgott";};
  Melina = mkSystem {host = "Melina";};
};
```

**5. Check, save and install.**

```sh
ga
nix build --dry-run .#nixosConfigurations.Melina.config.system.build.toplevel
gc "Add Melina"
gp
```

Then follow chapter 2 on the new machine, with `Melina` as the host.

## Share settings between some machines

`hosts/base.nix` is for all machines. For a group, make a file such as `hosts/common/desktop.nix`, put the shared settings in it, and import it from each host that wants it:

```nix
imports = [
  ./hardware-configuration.nix
  ./disk.nix
  ../common/desktop.nix
];
```

## An ARM board

Godrick is reserved for one, such as a Raspberry Pi. `hosts/Godrick/README.md` has the steps. The main differences are that the processor type is `aarch64-linux`, and that these boards start in their own way.

## The number you never change

`system.stateVersion = "27.05";` is the version a machine was first installed with. Some services use it to know how their old data is stored. It does not stop you from getting new versions. Leave it alone, also when you update.
