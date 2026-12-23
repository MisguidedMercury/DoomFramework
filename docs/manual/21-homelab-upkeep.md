# Upkeep and safety

## Updates

Security holes are found all the time, so update at least twice a month. On your desktop:

```sh
cd ~/DoomFramework
nix flake update
update                          # your desktop first
deploy-morgott                  # then the server
ga && gc "Update" && gp
```

Afterwards, look at Morgott: `systemctl --failed`. If something broke, go back:

```sh
ssh -t morgott sudo nixos-rebuild switch --rollback
```

Then you have time to find out why. One warning: a service that changed its database can sometimes not go back to the older version. That is what the backup from last night is for. Before large updates of important services, start a backup by hand.

A new kernel only runs after a restart. Restart Morgott now and then, when nobody is watching a film.

## Major database updates

`services.postgresql.package` decides the version of PostgreSQL. NixOS chooses it from `system.stateVersion` and does not change it by itself, because the data has to be converted. When an old version runs out of support, follow "Upgrading" in the PostgreSQL chapter of the NixOS manual.

## Clean up

Old versions of the system need space. `garbage` removes them and keeps the last three. DoomFramework does this by itself as well. If the disk is full anyway:

```sh
sudo du -xh --max-depth=2 /var | sort -h | tail
nix shell nixpkgs#nix-tree -c nix-tree      # what makes the system big?
```

## Safety checklist

- [ ] No ports are open on the router. Check in the router, also under "UPnP".
- [ ] SSH accepts only keys. DoomFramework does that.
- [ ] Your login password is long. The password protects `sudo`, and its hash is in the repository.
- [ ] Your accounts at GitHub, Tailscale and your storage provider use two-factor login.
- [ ] Signups are off in Vaultwarden and Forgejo.
- [ ] AdGuard Home has a login.
- [ ] Your sops key and the Restic password exist outside the house.
- [ ] You restored a file from the backup in the last three months.

## If you want to share something with the world

A website for everybody has to be reachable. Safer ways than opening a port to your home network:

- **Tailscale Funnel** makes one single service public.
- **Cloudflare Tunnel** does the same with your own domain.
- **A small rented server** with NixOS, as another host in DoomFramework.

Put whatever is public in a container or microVM, without access to your data.

## If Morgott dies

This is why you did all of this. The way back:

1. Get another machine and put the data disks in.
2. Install Morgott on it from the USB drive (chapter 14), with `--detect-hardware`.
3. Put its new key in `.sops.yaml` and run `sops updatekeys` (chapter 15). Deploy.
4. If the data disks are fine, ZFS finds them. If it complains that the pool belongs to another system, run `sudo zpool import -f tank`.
5. If not, make a new pool and run `sudo restic-usb restore latest --target /`, with the services stopped.
6. Restore the databases from `/var/backup/postgresql`:
   `zcat all.sql.gz | sudo -u postgres psql`.

The configuration itself is safe on GitHub. An afternoon, and everything is back.

## Where to go from here

Once this runs, some directions a homelab can grow in:

- A second server that takes over the backups, at a friend's house.
- `colmena` or `deploy-rs`, to deploy many machines with one command.
- Your own build cache with `services.harmonia`, so that each package is built only once.
- Automatic checks with Forgejo Actions: every change is tested before you deploy it.
- Separate networks (VLANs) for guests and smart devices.
- Kubernetes with `services.k3s`, if you want to learn what companies use. You don't need it at home.
