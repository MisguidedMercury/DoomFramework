# Monitoring

You want to hear about a problem before your family does. Start with the first part. The graphs are nice, but optional.

## Is everything up? Uptime Kuma

<!-- test:morgott -->
```nix
services.uptime-kuma = {
  enable = true;
  settings = {
    HOST = "127.0.0.1";
    PORT = "3002";
  };
};
```

Open `https://status.home.arpa`, make an account and add your services. Under Settings, Notifications, it can send you messages through Telegram, Discord, email and many others. Add at least one.

Uptime Kuma can't tell you that Morgott itself is off. For that, use a free outside service that expects a regular sign of life, such as <https://healthchecks.io>. It gives you a private link. This calls it after every successful backup:

```nix
systemd.services.restic-backups-usb.serviceConfig.ExecStartPost =
  "${pkgs.curl}/bin/curl -fsS --retry 3 https://hc-ping.com/YOUR-LINK";
```

If the backup fails, or Morgott is dead, the call doesn't come and you get an email.

## Are the disks healthy?

<!-- test:morgott -->
```nix
services.smartd = {
  enable = true;
  notifications.wall.enable = true;
};
```

This watches the self-checks of your disks and writes problems to the log and to open terminals. Look yourself with `nix shell nixpkgs#smartmontools -c sudo smartctl -a /dev/sda`. Rising numbers for "Reallocated" or "Pending" sectors mean: replace that disk soon.

## Graphs: Prometheus and Grafana

Prometheus collects numbers, such as how warm and how busy the machine is. Grafana draws them.

<!-- test:morgott -->
```nix
services.prometheus = {
  enable = true;
  listenAddress = "127.0.0.1";
  port = 9090;
  retentionTime = "90d";
  exporters = {
    node = {
      enable = true;
      listenAddress = "127.0.0.1";
      enabledCollectors = ["systemd"];
    };
    zfs = {
      enable = true;
      listenAddress = "127.0.0.1";
    };
  };
  scrapeConfigs = [
    {
      job_name = "morgott";
      static_configs = [
        {targets = ["127.0.0.1:9100" "127.0.0.1:9134"];}
      ];
    }
  ];
};

services.grafana = {
  enable = true;
  settings = {
    server = {
      http_addr = "127.0.0.1";
      http_port = 3001;
      domain = "graphs.home.arpa";
      root_url = "https://graphs.home.arpa/";
    };
    security = {
      admin_password = "$__file{${config.sops.secrets.grafana_password.path}}";
      secret_key = "$__file{${config.sops.secrets.grafana_key.path}}";
    };
  };
  provision = {
    enable = true;
    datasources.settings.datasources = [
      {
        name = "Prometheus";
        type = "prometheus";
        url = "http://127.0.0.1:9090";
        isDefault = true;
      }
    ];
  };
};
sops.secrets.grafana_key.owner = "grafana";
```

`$__file{...}` is Grafana's own way to read a value from a file, so the password never gets into the Nix store.

Open `https://graphs.home.arpa` and log in as `admin`. Go to Dashboards, New, Import, and enter the number **1860**. That is "Node Exporter Full", a finished set of graphs for a Linux machine.

## Look with your own eyes

Once a week, for a minute:

```sh
systemctl --failed
df -h /
zpool status -x            # "all pools are healthy"
sudo restic-usb snapshots | tail -5
```
