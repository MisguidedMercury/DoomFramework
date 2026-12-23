# Names, HTTPS and access from outside

Without this chapter you would type `http://192.168.1.10:2283` to see your photos. With it, you type `https://photos.home.arpa`, on every device, at home and on the road.

Three parts work together:

1. **AdGuard Home** answers "where is `photos.home.arpa`?" with Morgott's address. It also blocks ads for the whole house.
2. **Caddy** receives all requests on Morgott, takes care of HTTPS, and passes each one to the right service.
3. **Tailscale** connects your devices to Morgott from anywhere.

## AdGuard Home

<!-- test:morgott -->
```nix
doom.network.edge.adguard = {
  enable = true;
  allowedSubnets = ["192.168.1.0/24"];
  extraSettings.filtering.rewrites = [
    {
      domain = "*.home.arpa";
      answer = "192.168.1.10";
      enabled = true;
    }
  ];
};
```

Deploy it and open `http://192.168.1.10:9998`. You see what is asked and what gets blocked.

There is no login yet, so everybody in your home can change the settings. To add one, make a hash with `nix shell nixpkgs#apacheHttpd -c htpasswd -nB mercury`, and add it to `extraSettings`. The hash is the part after `mercury:`.

```nix
extraSettings.users = [
  {
    name = "mercury";
    password = "$2y$05$...";
  }
];
```

Test from your desktop:

```sh
nix shell nixpkgs#dnsutils -c dig @192.168.1.10 photos.home.arpa +short
```

It should say `192.168.1.10`. Then tell your **router** to give out `192.168.1.10` as the DNS server. The setting is usually near DHCP. Now all devices use it.

> If Morgott is off, names stop working in the whole house. Remember this when the internet "is broken", and know how to change the DNS setting in your router back.

Some devices ignore your DNS server and use their own. In Firefox and Chrome, turn off "secure DNS" if names in `home.arpa` don't open.

## Caddy

<!-- test:morgott -->
```nix
doom.network.edge.caddy = {
  enable = true;
  configDir = null; # we describe the sites in Nix instead of in a Caddyfile
  extraConfig = ''
    photos.home.arpa {
      reverse_proxy localhost:2283
    }
    films.home.arpa {
      reverse_proxy localhost:8096
    }
    passwords.home.arpa {
      reverse_proxy localhost:8222
    }
    git.home.arpa {
      reverse_proxy localhost:3000
    }
    paper.home.arpa {
      reverse_proxy localhost:28981
    }
    graphs.home.arpa {
      reverse_proxy localhost:3001
    }
    status.home.arpa {
      reverse_proxy localhost:3002
    }
  '';
};
services.caddy.globalConfig = "local_certs";
```

Each block is a site: its name, and the port of the service behind it. For a new service, add a block. The services themselves come in the next two chapters.

`local_certs` tells Caddy to make its own certificates, because public ones don't exist for `home.arpa`. Your browser doesn't know Caddy yet and shows a warning. Fetch Caddy's root certificate and make your machines trust it:

```sh
ssh -t morgott sudo cp \
  /var/lib/caddy/.local/share/caddy/pki/authorities/local/root.crt /tmp/
ssh -t morgott sudo chmod 644 /tmp/root.crt
scp morgott:/tmp/root.crt ~/DoomFramework/configs/system/home-ca.crt
```

Then in `hosts/base.nix`:

```nix
security.pki.certificateFiles = [../configs/system/home-ca.crt];
```

This file is public and may be in Git. On a phone, send the file to it and install it as a certificate authority in the security settings. Firefox has its own list: Settings, Certificates, Import.

> **Do you own a domain?** Then you can get real certificates that every device trusts, still without opening ports. Look up "Caddy DNS challenge" for your domain provider.

## Tailscale

Tailscale builds a private network between your devices, wherever they are. It is free for personal use.

Turn it on on Morgott, and in the same way on your desktops:

<!-- test:morgott -->
```nix
doom.network.vpn.tailscale.enable = true;
services.tailscale.useRoutingFeatures = "server"; # only on Morgott
```

Then join, once per machine:

```sh
sudo tailscale up                                            # on your desktops
sudo tailscale up --advertise-routes=192.168.1.0/24          # on Morgott
```

Open the link it shows and sign in. Then go to <https://login.tailscale.com/admin/machines>:

1. Open Morgott's settings and approve the route `192.168.1.0/24`. Now your devices reach your home network from outside.
2. Turn off key expiry for Morgott. Otherwise it drops out after some months, and always while you're away.
3. Under DNS, add `192.168.1.10` as a name server, restricted to the domain `home.arpa`.

Install Tailscale on your phone, switch off Wi-Fi and open `https://photos.home.arpa`. It works as if you were at home.

On a Linux desktop that should use the home network from outside, also set `services.tailscale.useRoutingFeatures = "client";` and join with `sudo tailscale up --accept-routes`.

## The firewall

NixOS blocks all incoming connections that no module opened. See what is open:

```sh
sudo nft list ruleset | grep dport
sudo ss -tulpn                  # which programs are listening?
```

To open a port yourself:

```nix
doom.network.stack.firewall.extraTCPPorts = [25565];
```

With Caddy in front you rarely need this. Only ports 80 and 443 must be open, and the services themselves listen on `localhost`.
