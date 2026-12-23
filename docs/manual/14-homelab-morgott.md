# Morgott's first day

## Make your SSH key

SSH lets you work on Morgott from your desktop. DoomFramework only accepts keys, because passwords can be guessed. On Radahn or Malenia:

```sh
ssh-keygen -t ed25519
cat ~/.ssh/id_ed25519.pub
```

Accept the suggested place, and choose a password for the key. The second command shows the public half. It is safe to share. The file without `.pub` is the private half and never leaves your machine.

Paste the public key into `hosts/Morgott/configuration.nix`:

```nix
remote.ssh = {
  enable = true;
  authorizedKeys = [
    "ssh-ed25519 AAAAC3... mercury@Radahn"
  ];
};
```

Do the same on your second desktop and add its key as another line. If one machine breaks, you still get in with the other.

Save this **before** you install: `ga`, `gc "Add my SSH keys"`, `gp`.

## Install

Follow chapter 2 with `Morgott` as the host. Three differences:

- The installer detects the hardware by itself, because the hardware file is still a placeholder.
- The disk is not encrypted, so that the server starts again by itself after a power cut. Someone who steals it can read the disk. If that worries you more, choose the encrypted layout and accept that you have to type a password at every start.
- Choose the **system disk**, not one of the data disks. Unplug the data disks if you're not sure.

In the firmware settings, look for "Restore on AC power loss" and set it to "Power on".

After the first start, log in on the machine itself and push what the installer found out:

```sh
cd ~/DoomFramework
gh auth login
ga
gc "Install Morgott"
gp
ip -br address      # note the network card and the address
```

## Give it a fixed address

Services need an address that doesn't change. In `configuration.nix` of Morgott, inside `network = { ... };`:

<!-- test:morgott -->
```nix
doom.network.stack.networking = {
  backend = "networkd";
  staticIp = {
    interface = "eno1";
    address = "192.168.1.10";
    prefixLength = 24;
    gateway = "192.168.1.1";
  };
};
```

This example shows the full path from `doom` on, and so do all others in the homelab chapters. You can paste them as they are at the end of the file, above `system.stateVersion`.

**Set each option only once.** Morgott's file already has switches such as `caddy.enable = false;` and `zfs.enable = false;`. When an example turns one of them on, delete the old line. Otherwise the build stops with "conflicting definition values", because one place says `true` and the other `false`.

Do this step with a keyboard and a screen on Morgott. If you make a mistake in the address, you can't reach it over the network any more.

## Work from your desktop

Try the connection:

```sh
ssh mercury@192.168.1.10
```

To use the name instead of the number, add this to `hosts/base.nix`:

<!-- test:morgott -->
```nix
networking.hosts."192.168.1.10" = ["morgott"];
```

Now comes the good part. You don't need to work on Morgott any more. Change the configuration on your desktop, then send it over:

```sh
cd ~/DoomFramework
nixos-rebuild switch --flake .#Morgott \
  --target-host mercury@morgott --sudo --ask-sudo-password
```

Your desktop builds everything, and Morgott only receives the result. To type less, make it an alias in your desktop's `home.nix`:

<!-- test:home -->
```nix
programs.zsh.shellAliases.deploy-morgott =
  "nixos-rebuild switch --flake ~/DoomFramework#Morgott --target-host mercury@morgott --sudo --ask-sudo-password";
```

If you changed something about the network or SSH, test it first with `test` in place of `switch`. If you lock yourself out, restarting the machine brings the old version back.

## Keep the files tidy

Morgott's configuration will grow. Make a folder with one file per topic:

```text
hosts/Morgott/
├── configuration.nix
├── storage.nix
├── backup.nix
├── web.nix
├── photos.nix
└── ...
```

Each file is a normal module that sets options:

```nix
{config, pkgs, ...}: {
  # settings
}
```

And `configuration.nix` lists them:

```nix
imports = [
  ./hardware-configuration.nix
  ./disk.nix
  ./storage.nix
  ./backup.nix
];
```

To turn a whole topic off, put `#` in front of its line.
