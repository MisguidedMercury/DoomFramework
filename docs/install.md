# Install

This **erases the disk you choose**. Copy everything you want to keep to another disk first.

## 1. Start the installer

1. Download the NixOS ISO from https://nixos.org/download and write it to a USB drive.
2. In the firmware settings of the machine, turn on UEFI and turn off Secure Boot.
3. Start from the USB drive and connect to the internet.

## 2. Get this folder

The repository is private, so sign in to GitHub first:

```sh
nix-shell -p gh git
gh auth login
gh repo clone MisguidedMercury/DoomFramework
cd DoomFramework
```

## 3. Install

```sh
sudo nix --extra-experimental-features "nix-command flakes" run path:.#doom-install -- Radahn
```

Use `Malenia` or `Morgott` for the other machines. The installer:

1. shows the disks and asks which one to erase,
2. asks you to type the host name before it changes anything,
3. asks for a new disk password, if the layout is encrypted,
4. installs the system and copies this folder to `~/DoomFramework`.

Add `--detect-hardware` when the hardware changed since the last install. On Morgott this happens by itself the first time.

## 4. After the first start

1. Log in as `mercury`.
2. Go to `~/DoomFramework` and run `gh auth login`, so that you can push.
3. Commit the changed `disk.nix` (and `hardware-configuration.nix`): `ga`, `gc "Install Radahn"`, `gp`.

## Disk layouts

`hosts/<host>/disk.nix` picks one of two layouts:

- `encrypted.nix` (Malenia and Radahn): asks for the disk password at every start.
- `plain.nix` (Morgott): no password, so a server can restart by itself.

Change this **before** installing. It cannot be changed later without erasing the disk.

## Change the login password

Passwords come from the configuration, so `passwd` has no lasting effect.

1. Run `mkpasswd` and type the new password.
2. Put the result in `doom.user.hashedPassword` in `hosts/<host>/configuration.nix`.
3. Run `update`.

## Repair a machine that does not start

Try an older version in the start menu first. If that fails, start from the USB drive, get this folder as above, and run:

```sh
sudo nix --extra-experimental-features "nix-command flakes" run path:.#doom-recover
sudo nixos-enter
```
