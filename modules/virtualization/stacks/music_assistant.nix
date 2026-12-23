# Music Assistant server via OCI container (Podman/Docker).
# Uses the official container image because nixpkgs' native `services.music-assistant`
# is missing `pywidevine` and strips upstream's bundled Apple Music developer token.
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.virtualization.stacks.music_assistant;
in {
  options.doom.virtualization.stacks.music_assistant = {
    enable = lib.mkEnableOption "Music Assistant server (containerized for full Apple Music support)";

    image = lib.mkOption {
      type = lib.types.str;
      default = "ghcr.io/music-assistant/server:stable";
      description = "OCI image for Music Assistant Server.";
    };

    dataDir = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/music-assistant";
      description = "Host directory bind-mounted to /data inside the Music Assistant container.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8095;
      description = "Web UI port (used for firewall rule when openFirewall = true; container uses host networking).";
    };

    streamPort = lib.mkOption {
      type = lib.types.port;
      default = 8097;
      description = "Stream server port (used for firewall rule when openFirewall = true; container uses host networking).";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to open the Music Assistant web UI and stream ports on the LAN firewall. Localhost always works without this.";
    };

    autoStart = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to start the Music Assistant container automatically on boot.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.doom.virtualization.containers.oci.enable;
        message = "doom.virtualization.stacks.music_assistant requires doom.virtualization.containers.oci.enable = true;";
      }
    ];

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [
      cfg.port
      cfg.streamPort
    ];

    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0755 root root -"
    ];

    virtualisation.oci-containers.containers.music-assistant = {
      inherit (cfg) autoStart image;
      volumes = [
        "${cfg.dataDir}:/data"
      ];
      environment = lib.optionalAttrs (config.time.timeZone != null) {
        TZ = config.time.timeZone;
      };
      extraOptions = [
        "--network=host"
      ];
    };
  };
}
