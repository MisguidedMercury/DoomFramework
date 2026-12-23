# Services

NixOS knows hundreds of services. Turning one on usually takes three lines. For each new service, do the same five things:

1. Search for it at <https://search.nixos.org/options>.
2. Turn it on, and let it listen only on `localhost`.
3. Give it a name in Caddy (chapter 17).
4. Check that the backup includes its data (chapter 16).
5. Commit, with a message.

> DoomFramework also has ready-made container versions of Immich and Jellyfin, below `doom.virtualization.stacks`. The ones in this chapter are NixOS's own. They update together with your system and need no containers, so I recommend them. Use one or the other, not both: they want the same ports.

## Photos: Immich

Like Google Photos, on your own disk, with search and an app for phones.

<!-- test:morgott -->
```nix
services.immich = {
  enable = true;
  host = "localhost";
  port = 2283;
  mediaLocation = "/tank/photos";
};
systemd.services.immich-server.unitConfig.RequiresMountsFor = "/tank/photos";
```

The first deployment needs a folder that Immich may write to: `sudo chown immich:immich /tank/photos`. The first start takes some minutes, and until then Caddy answers with error 502. Then open `https://photos.home.arpa` and create your account. The first one becomes the administrator.

## Films and series: Jellyfin

<!-- test:morgott -->
```nix
services.jellyfin.enable = true;

# Let it use the graphics chip to convert video
users.users.jellyfin.extraGroups = ["render" "video"];
hardware.graphics = {
  enable = true;
  extraPackages = [pkgs.intel-media-driver];
};
```

Put your files in `/tank/media`, in folders such as `films/Alien (1979)/Alien (1979).mkv`. Open `https://films.home.arpa` and follow the steps. Then go to Dashboard, Playback, and choose "Intel QuickSync" or "VAAPI" for hardware acceleration.

To copy files there as yourself: `sudo chown mercury:users /tank/media`.

## Passwords: Vaultwarden

A small server for the Bitwarden apps.

<!-- test:morgott -->
```nix
services.vaultwarden = {
  enable = true;
  config = {
    DOMAIN = "https://passwords.home.arpa";
    ROCKET_ADDRESS = "127.0.0.1";
    ROCKET_PORT = 8222;
    SIGNUPS_ALLOWED = true; # set to false after you made your account
  };
};
```

Make your account, change `SIGNUPS_ALLOWED` to `false`, and deploy again. The apps need the certificate from chapter 17. In the app, choose "self-hosted" and enter the address.

Only put your passwords here once your backups are tested.

## Git: Forgejo

Your own GitHub. It is a good second home for DoomFramework itself.

<!-- test:morgott -->
```nix
services.forgejo = {
  enable = true;
  database.type = "postgres";
  settings = {
    server = {
      DOMAIN = "git.home.arpa";
      ROOT_URL = "https://git.home.arpa/";
      HTTP_ADDR = "127.0.0.1";
      HTTP_PORT = 3000;
    };
    service.DISABLE_REGISTRATION = true;
  };
};
environment.systemPackages = [config.services.forgejo.package];
```

Nobody can register, so you make your account on Morgott:

```sh
cd /tmp
sudo -u forgejo forgejo --work-path /var/lib/forgejo \
  admin user create --username mercury --email you@example.com \
  --admin --random-password
```

## Paper: Paperless

Scan letters and find them again by searching for any word in them.

<!-- test:morgott -->
```nix
services.paperless = {
  enable = true;
  address = "127.0.0.1";
  port = 28981;
  mediaDir = "/tank/documents/paperless";
  passwordFile = config.sops.secrets.paperless_password.path;
  settings.PAPERLESS_URL = "https://paper.home.arpa";
};
sops.secrets.paperless_password = {};
```

Log in as `admin` with the password from your secrets. The first deployment may build Paperless on your own machine, which takes a while. Paperless reads English. For more languages add, for example, `settings.PAPERLESS_OCR_LANGUAGE = "eng+spa";`. That always means a longer build.

## More ideas

All of these are in NixOS. Search for the name to see their settings.

| Service | What it does |
| --- | --- |
| `services.home-assistant` | Controls lights, heating and sensors |
| `services.audiobookshelf` | Audiobooks and podcasts |
| `services.navidrome` | Your music collection |
| `services.nextcloud` | Files, calendar and contacts |
| `services.freshrss` | Reads news feeds |
| `services.miniflux` | Reads news feeds, simpler |
| `services.syncthing` | Keeps folders the same on several machines |
| `services.actual` | Household budget |
| `services.mealie` | Recipes |
| `services.samba` | Network folders for Windows and TVs |
| `services.minecraft-server` | A game server for friends |

## Find out why a service doesn't work

```sh
systemctl --failed                       # what is broken?
systemctl status immich-server           # how is this one?
journalctl -u immich-server -e           # its messages, newest at the end
journalctl -u immich-server -f           # follow them live
curl -I http://localhost:2283            # does it answer without Caddy?
journalctl -u caddy -e                   # does Caddy complain?
```

Go from the inside to the outside: first the service, then Caddy, then the name, then the device.
