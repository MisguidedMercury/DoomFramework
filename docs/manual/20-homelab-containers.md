# Containers and virtual machines

Use the first one in this list that does the job:

1. **A NixOS service** (chapter 18). Simplest, and updated with the system.
2. **A container**, for software that NixOS doesn't have.
3. **A NixOS container**, to keep one of your own services separate from the rest.
4. **A small virtual machine**, for things you don't trust.
5. **A full virtual machine**, for Windows and other systems.

## Containers

Most projects show how to run them with Docker Compose. In NixOS you write the same information in Nix. Say a project tells you to use this:

```yaml
services:
  whoami:
    image: traefik/whoami:v1.11
    ports: ["8085:80"]
    volumes: ["/var/lib/whoami:/data"]
    environment:
      NAME: morgott
```

Then you write:

<!-- test:morgott -->
```nix
doom.virtualization.containers.oci.enable = true;

virtualisation.oci-containers.containers.whoami = {
  image = "docker.io/traefik/whoami:v1.11";
  ports = ["127.0.0.1:8085:80"];
  volumes = ["/var/lib/whoami:/data"];
  environment.NAME = "morgott";
};
systemd.tmpfiles.rules = ["d /var/lib/whoami 0750 root root -"];
```

- Write `127.0.0.1:` in front of the port. Without it, the container can be reached from your whole network, past the firewall.
- Use a fixed version such as `v1.11`, never `latest`. Otherwise you don't know what runs, and can't go back.
- Put passwords in a secret and use `environmentFiles`.

It becomes a normal service: `systemctl status podman-whoami`, `journalctl -u podman-whoami`.

For big Compose files, `compose2nix` translates them. Run `nix run nixpkgs#compose2nix -- -project=myapp` in the folder with the file.

## NixOS containers

A second NixOS inside the first. It shares the kernel, starts in a second, and has its own users, services and network.

<!-- test:morgott -->
```nix
containers.lab = {
  autoStart = true;
  privateNetwork = true;
  hostAddress = "10.55.0.1";
  localAddress = "10.55.0.2";
  config = {
    services.nginx = {
      enable = true;
      virtualHosts.default.locations."/".return = "200 'hello from the lab'";
    };
    networking.firewall.allowedTCPPorts = [80];
    system.stateVersion = "27.05";
  };
};
```

Try `curl http://10.55.0.2` on Morgott, and `sudo nixos-container root-login lab` to go inside. This is a great place to try services before you use them for real.

## Small virtual machines

A **microVM** has its own kernel, so what happens inside stays inside. It starts in seconds and is described in Nix as well.

<!-- test:morgott -->
```nix
doom.virtualization.vms.microvm = {
  enable = true;
  hostBridge.enable = true;
  vms.sandbox = {
    autostart = false;
    config = {
      microvm = {
        hypervisor = "qemu";
        vcpu = 2;
        mem = 1024;
        interfaces = [
          {
            type = "tap";
            id = "vm-sandbox";
            mac = "02:00:00:00:00:01";
          }
        ];
        shares = [
          {
            proto = "9p";
            tag = "ro-store";
            source = "/nix/store";
            mountPoint = "/nix/.ro-store";
          }
        ];
      };
      networking.hostName = "sandbox";
      networking.useNetworkd = true;
      services.getty.autologinUser = "root";
      system.stateVersion = "27.05";
    };
  };
};
```

Start it with `sudo systemctl start microvm@sandbox`. It gets an address from Morgott, and names of its network card must start with `vm-`. See it with `sudo networkctl status microvm`.

## Full virtual machines

For Windows, or another Linux with a desktop:

<!-- test:morgott -->
```nix
doom.virtualization.vms.libvirt.enable = true;
```

On your desktop, set `doom.home.apps.system.virtualization.virt_manager.enable = true;` in `home.nix`. In Virtual Machine Manager choose File, Add Connection, and connect to Morgott over SSH. Then you create machines with a few clicks.

These machines are not described in Nix. Back up their disks in `/var/lib/libvirt/images` yourself.
