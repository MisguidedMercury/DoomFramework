# What to know before you install

Written on 2026-12-23, after the first version. Delete lines when they are done.

## To do by you

- [ ] Radahn: compare the addresses of both graphics chips with `lspci` (`docs/install.md`, section 4).
- [ ] Malenia: turn on fTPM and Resizable BAR in the firmware settings, and run `sudo doom-tpm-unlock` once after the install.
- [ ] Radahn asks for the disk password at every start. If you don't want encryption, choose the plain layout in `hosts/Radahn/disk.nix` **before** you install.
- [ ] Morgott: add your SSH key before you need to log in remotely (manual, chapter 14).
- [ ] Choose a longer login password. `docs/install.md` explains how.
- [ ] Put your own wallpapers in `wallpapers/`.

## Tested in virtual machines

- A full Morgott install with `doom-install`, both disk layouts, and `doom-recover` (on an encrypted disk only after it was unlocked).
- Opening the disk with the TPM (with a virtual chip), and the password as fallback after the chip was reset.
- KDE on Malenia. Hyprland on Radahn, with the login screen, Noctalia and Waybar.
- Mango, Sway, River, Niri and Qtile, with both bars and the clipboard history. Qtile offers only a Wayland session.
- The homelab from the manual: storage, snapshots, secrets, web server, ad blocking, photos, films, passwords, Git, graphs, a NixOS container, and a backup with a restore.

## Not tested

- Real hardware, including graphics drivers, sound, Bluetooth and sleep.
- NVIDIA's driver (`open = true` on Radahn), Steam, Discord, Antigravity CLI (`agy`), Speedtest and unrar. They could not be downloaded in the test environment. Their settings were checked.
- The workspace overview in Hyprland (Super+Tab). It did not show up in the slow test machine.
- From the manual: Paperless, Tailscale's sign-in, downloading containers, and running the small virtual machine. Their settings were checked.

## Good to know

- Malenia's TPM unlock uses PCR 7+15, but Secure Boot is off in `docs/install.md`. Without Secure Boot (e.g. Lanzaboote), TPM auto-unlock is a convenience feature rather than protection against booting an unsigned USB/kernel.
- `flake.nix` now deduplicates `nixpkgs` and `home-manager` via `follows` and builds hosts under `checks.x86_64-linux`. Run `nix flake lock`, `nix fmt .`, `nix flake check`, and `nix build .#options && cat result > docs/options.md` on a Nix machine.
- i3 runs on X11, so it has its own bar. Noctalia needs Wayland.
- Zotero is off and can't be turned on for now: NixOS blocks it because of an outdated Firefox inside.
- The weather on Waybar finds your place through your internet address. The manual, chapter 5, shows how to set it yourself.
- The dropdown terminal, the dock and the video wallpaper picker were left out.
