# Installing a machine

> **This erases the disk you choose.** Copy everything you want to keep to another disk first, and check that you can open the copies.

## What to save before you start

Your old user was called `vesper` and the new one is `mercury`. The install does not move anything over. Save at least:

- Documents, pictures, projects and game saves
- `~/.ssh`, if you have keys there
- Browser bookmarks and passwords, unless they sync
- Two-factor recovery codes
- Your `Wallpapers` folder, which you wanted to add later

## Make the USB drive

1. Download the graphical or minimal ISO from <https://nixos.org/download>.
2. Write it to a USB drive. On a running NixOS with Popsicle, open Popsicle and pick the ISO and the drive.
3. Restart the machine and open its firmware settings (often Delete or F2).
4. Turn UEFI on and Secure Boot off.
5. Start from the USB drive and connect to the internet.

## Get DoomFramework

The repository is private, so the installer has to sign in to GitHub. In a terminal:

```sh
nix-shell -p gh git
gh auth login
gh repo clone MisguidedMercury/DoomFramework
cd DoomFramework
```

`nix-shell -p` gives you programs without installing them. They are gone when you close the terminal.

## Decide about encryption

Open `hosts/<host>/disk.nix`. It picks one of two layouts:

- **`encrypted.nix`**: the disk is unreadable without a password, which you type at every start. This is the default for Malenia and Radahn. Malenia can do it without the password, see the end of this chapter. Choose it if someone could steal the machine.
- **`plain.nix`**: no password. This is the default for Morgott, because a server must be able to restart when nobody is there.

To change it, put `#` in front of one line and remove it from the other. You can't change this later without erasing the disk again.

## Run the installer

```sh
sudo nix --extra-experimental-features "nix-command flakes" \
  run path:.#doom-install -- Radahn
```

It shows your disks and asks which one to erase. Check the size and the model, not only the name. Then it asks you to type the host name. Until you do that, nothing has changed.

After that it works by itself:

1. It writes the disk you chose into `hosts/<host>/disk.nix`.
2. It erases the disk and makes the new partitions. An encrypted layout asks for its password here.
3. It makes the machine's own SSH key.
4. It downloads and installs the system. This can take an hour on a slow connection.
5. It copies DoomFramework to `/home/mercury/DoomFramework`.

Remove the USB drive and restart.

## The first ten minutes

1. Type the disk password, if there is one. Then log in as `mercury`.
2. Connect to the internet.
3. Open a terminal and save what the installer changed:

   ```sh
   cd ~/DoomFramework
   gh auth login
   ga
   gc "Install Radahn"
   gp
   ```

4. Change your password. It is short, and its hash is in the repository:

   ```sh
   mkpasswd
   ```

   Type a new password, and copy the line that starts with `$y$`. Put it in `hosts/<host>/configuration.nix`:

   ```nix
   doom.user.hashedPassword = "$y$j9T$...";
   ```

   Then run `update`. The command `passwd` doesn't work here, because accounts come only from the configuration.

## When the hardware changed

`hardware-configuration.nix` lists what the machine needs to start. If you put the disk in another computer or changed the mainboard, add `--detect-hardware` to the install command. Morgott does this by itself the first time, because its file is still a placeholder.

## Malenia: open the disk without a password

Malenia's disk is encrypted, but its TPM can open it for you. That is a chip that keeps a key and gives it only to this computer. In the firmware settings of an AMD board it is called **fTPM**, and it must be on.

The first start still asks for the disk password. After that, run this once:

```sh
sudo doom-tpm-unlock
```

Type the disk password. From the next start on, you go straight to the login screen.

- Keep the disk password. It still works, and you need it when the chip refuses.
- It refuses after some firmware updates and when you switch Secure Boot on or off. Type the password, then run the command again.
- `sudo doom-tpm-unlock off` brings the password back, and `sudo doom-tpm-unlock status` shows which ways to unlock exist.

> **What it protects.** Someone who takes only the disk out of Malenia can't read it. Someone who takes the whole computer has a real chance to, because without Secure Boot the chip can't tell whose system is starting. If you worry about that, keep the password.

To use this on another machine with an encrypted disk, set `doom.security.disk.tpm_unlock.enable = true;`. On a laptop, which gets stolen as a whole, I'd keep the password.

## Malenia: settings for the Arc card

The Arc B570 is much slower without **Resizable BAR**. In the firmware settings, turn CSM off, then turn on "Above 4G Decoding" and "Re-Size BAR Support". Do it before you install.

## Radahn: two graphics chips

Radahn has an Intel chip and an NVIDIA RTX 3050 Ti. Intel runs the desktop, which saves battery. NVIDIA sleeps until a program asks for it:

```sh
nvidia-offload blender
```

For a game in Steam, open Properties, Launch Options, and enter `nvidia-offload %command%`.

The configuration has to know where both chips are. Check it on Radahn, also from the installer USB:

```sh
nix-shell -p pciutils --run "lspci | grep -iE 'vga|3d|display'"
```

You should see `00:02.0` for Intel and `01:00.0` for NVIDIA. If yours differ, change `intelBusId` and `nvidiaBusId` in `hosts/Radahn/configuration.nix`. `lspci` counts in hexadecimal and the configuration in normal numbers, so `0a:00.0` becomes `PCI:10@0:0:0`.
