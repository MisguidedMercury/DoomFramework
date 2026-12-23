# NixOS

## Every day
- update: build and start using your configuration
- garbage: delete old versions except the last 3, and free disk space
- nix flake update: get newer versions of everything (then run update)

## Try before you keep
- nh os test: use it until the next restart
- nh os boot: use it from the next restart
- nh os build: only build it
- nix shell nixpkgs#name: use an app without installing it

## When something breaks
- sudo nixos-rebuild switch --rollback: go back one version
- Pick an older version in the menu when the machine starts
- journalctl -b -p err: errors since the last start
- systemctl --failed: services that failed
- systemctl --user --failed: the same for your desktop

## Finding things
- nix search nixpkgs name: find a package
- https://search.nixos.org: packages and options
