# Secrets

Services need passwords and keys. Two facts decide how you handle them:

- Everything written in a `.nix` file ends up in `/nix/store`, where every user and program on the machine can read it.
- Everything in Git stays in its history forever.

So secrets never go into `.nix` files. DoomFramework uses **sops**. It keeps secrets in the repository, but encrypted. Each machine decrypts its own when it starts, and puts them in `/run/secrets`, which only exists in memory.

## Set it up once

You need two keys: yours, to edit the secrets, and Morgott's, so that it can read them.

**Yours**, on your desktop:

```sh
mkdir -p ~/.config/sops/age
nix shell nixpkgs#age -c age-keygen -o ~/.config/sops/age/keys.txt
```

It prints a public key that starts with `age1`. Copy `keys.txt` to a safe place outside this folder, such as a USB drive in a drawer. Without it you can't change your secrets any more.

**Morgott's** is made from its SSH key:

```sh
ssh morgott cat /etc/ssh/ssh_host_ed25519_key.pub \
  | nix shell nixpkgs#ssh-to-age -c ssh-to-age
```

Then create the file `.sops.yaml` in `~/DoomFramework`, with both public keys:

```yaml
keys:
  - &me age1yourkey...
  - &morgott age1morgottskey...
creation_rules:
  - path_regex: secrets/morgott\.yaml$
    key_groups:
      - age: [*me, *morgott]
```

## Write secrets

```sh
cd ~/DoomFramework
mkdir -p secrets
SOPS_AGE_KEY_FILE=~/.config/sops/age/keys.txt sops secrets/morgott.yaml
```

Your editor opens with an example. Replace all of it with your own names and values. These are the ones the next chapters use:

```yaml
restic_password: a long random text
grafana_password: another one
grafana_key: and another one
paperless_password: and one more
```

Make good random values with `openssl rand -base64 32`. When you save and close, sops encrypts the file. Look at it with `cat`: the names are readable, the values are not.

**Write `restic_password` down on paper as well.** It opens your backups. If the house burns down, it must not have been only inside it.

## Use secrets

<!-- test:morgott -->
```nix
sops = {
  defaultSopsFile = ../../secrets/morgott.yaml;
  secrets.restic_password = {};
};
```

After the next deployment, the value is in the file `/run/secrets/restic_password`. In other settings you write `config.sops.secrets.restic_password.path`. Most services have an option that ends in `File` for this, such as `passwordFile`.

By default only root can read a secret. If a service runs as its own user, say so:

<!-- test:morgott -->
```nix
sops.secrets.grafana_password.owner = "grafana";
```

## When you replace a machine

A new installation has a new SSH key. Put its new public key in `.sops.yaml` and run this on your desktop:

```sh
SOPS_AGE_KEY_FILE=~/.config/sops/age/keys.txt sops updatekeys secrets/morgott.yaml
```

If a secret ever gets out, changing the file is not enough. Change the password in the service too.
