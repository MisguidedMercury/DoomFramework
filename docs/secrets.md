# Secrets

Never put a password, key or token in a `.nix` file. Everything in a Nix file ends up readable in `/nix/store`, and in Git forever. Use sops: it keeps secrets encrypted in this repository, and each machine decrypts its own with its SSH host key.

## Set it up once

1. Make your own key on your desktop:

   ```sh
   mkdir -p ~/.config/sops/age
   nix shell nixpkgs#age -c age-keygen -o ~/.config/sops/age/keys.txt
   ```

   Keep a copy of `keys.txt` somewhere safe, outside this repository.
2. Get the public key of the machine that needs the secret (doom-install also prints it):

   ```sh
   nix shell nixpkgs#ssh-to-age -c sh -c 'ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub'
   ```
3. Write `.sops.yaml` in this folder with both public keys:

   ```yaml
   keys:
     - &me age1...
     - &morgott age1...
   creation_rules:
     - path_regex: secrets/morgott\.yaml$
       key_groups:
         - age: [*me, *morgott]
   ```

## Add a secret

```sh
SOPS_AGE_KEY_FILE=~/.config/sops/age/keys.txt sops secrets/morgott.yaml
```

Your editor opens. Write `name: value` lines and save. Then use it in `hosts/Morgott/configuration.nix`:

```nix
sops.secrets.my_token = {
  sopsFile = ../../secrets/morgott.yaml;
};
# Services read the file at config.sops.secrets.my_token.path
```

Commit both `.sops.yaml` and the encrypted file.
