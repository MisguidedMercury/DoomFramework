{
  config,
  lib,
  ...
}: let
  cfg = config.doom.virtualization.containers.oci;
  dockerEnabled = config.doom.virtualization.containers.docker.enable or false;
in {
  options.doom.virtualization.containers = {
    oci.enable = lib.mkEnableOption "oci-containers base engine";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.oci-containers = {
      # The Immich stack only works with Podman.
      backend =
        if dockerEnabled && !config.doom.virtualization.stacks.immich.enable
        then "docker"
        else "podman";
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/oci 0755 root root -"
    ];
  };
}
