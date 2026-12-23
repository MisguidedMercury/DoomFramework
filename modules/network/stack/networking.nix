{
  config,
  lib,
  ...
}: let
  cfg = config.doom.network.stack.networking;

  isNetworkd = cfg.backend == "networkd";
  isNM = cfg.backend == "networkmanager";
  isStatic = cfg.staticIp.address != null;

  tailscaleEnabled =
    lib.attrByPath ["doom" "network" "vpn" "tailscale" "enable"] false config;

  containerIfaces = [
    "microvm"
    "vm-*"
    "docker0"
    "br-*"
    "podman*"
    "ve-*"
  ];

  publicDns = ["1.1.1.2" "8.8.8.8"];
  tailDns = ["100.100.100.100"];

  mkCidr = addr: prefix: "${addr}/${toString prefix}";
in {
  options.doom.network.stack.networking = {
    hostname = lib.mkOption {
      type = lib.types.str;
      default = "nixos";
    };

    hostId = lib.mkOption {
      type = lib.types.nullOr (lib.types.strMatching "[0-9a-fA-F]{8}");
      default = null;
      example = "4e37bc2c";
      description = "The unique 32-bit host identifier (8 hex characters) for this machine.";
    };

    backend = lib.mkOption {
      type = lib.types.enum ["networkmanager" "networkd"];
      default = "networkmanager";
      description = "Networking backend to use.";
    };

    ipv6 = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Use IPv6.";
    };

    forwarding = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Pass traffic between networks, for a router or a VM host. Docker turns this on by itself.";
    };

    waitOnline = lib.mkOption {
      type = lib.types.bool;
      default = !isNM;
      description = ''
        Whether to block `network-online.target` on `NetworkManager-wait-online.service`
        or `systemd-networkd-wait-online.service` during boot.
        Defaults to `false` for `networkmanager` (workstations/laptops) and `true` for `networkd` (servers).
      '';
    };

    hosts = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.str);
      default = {};
      description = "Extra hosts entries to add to /etc/hosts.";
    };

    extraTCPPorts = lib.mkOption {
      type = lib.types.listOf lib.types.port;
      default = [];
      description = "Deprecated: Use doom.network.stack.firewall.extraTCPPorts instead.";
    };

    extraTCPPortRanges = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          from = lib.mkOption {type = lib.types.port;};
          to = lib.mkOption {type = lib.types.port;};
        };
      });
      default = [];
      description = "Deprecated: Use doom.network.stack.firewall.extraTCPPortRanges instead.";
    };

    extraUDPPorts = lib.mkOption {
      type = lib.types.listOf lib.types.port;
      default = [];
      description = "Deprecated: Use doom.network.stack.firewall.extraUDPPorts instead.";
    };

    extraUDPPortRanges = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          from = lib.mkOption {type = lib.types.port;};
          to = lib.mkOption {type = lib.types.port;};
        };
      });
      default = [];
      description = "Deprecated: Use doom.network.stack.firewall.extraUDPPortRanges instead.";
    };

    panicMode = lib.mkEnableOption "panic mode (old name of doom.network.stack.firewall.panicMode)";

    staticIp = {
      address = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
      };

      prefixLength = lib.mkOption {
        type = lib.types.int;
        default = 24;
      };

      gateway = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
      };

      interface = lib.mkOption {
        type = lib.types.str;
        default = "eno1";
      };

      matchName = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional glob pattern to match interface name in systemd-networkd.";
      };

      upstreamNameservers = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = publicDns;
      };

      bridge = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
      };

      tapUser = lib.mkOption {
        type = lib.types.str;
        default = "microvm";
      };

      taps = lib.mkOption {
        type = lib.types.attrsOf (lib.types.submodule {
          options = {
            address = lib.mkOption {type = lib.types.str;};
            prefixLength = lib.mkOption {
              type = lib.types.int;
              default = 24;
            };
          };
        });
        default = {};
      };
    };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !(isNM && isStatic);
          message = "Static IP configuration requires networkd backend.";
        }
      ];
    }
    ########################################
    # ALWAYS APPLIED
    ########################################
    {
      boot.kernel.sysctl =
        {
          "net.core.default_qdisc" = "cake";
          "net.ipv4.tcp_congestion_control" = "bbr";
        }
        // lib.optionalAttrs cfg.forwarding {"net.ipv4.ip_forward" = 1;};

      networking = {
        hostName = lib.mkDefault cfg.hostname;
        hostId = lib.mkIf (cfg.hostId != null) (lib.mkDefault cfg.hostId);
        hosts = cfg.hosts;
        enableIPv6 = lib.mkDefault cfg.ipv6;
        firewall.trustedInterfaces =
          lib.optional (cfg.staticIp.bridge != null) cfg.staticIp.bridge
          ++ lib.attrNames cfg.staticIp.taps;
      };
    }

    # Backward compatibility forwarding to doom.network.stack.firewall
    (lib.mkIf (cfg.extraTCPPorts != [] || cfg.extraTCPPortRanges != [] || cfg.extraUDPPorts != [] || cfg.extraUDPPortRanges != [] || cfg.panicMode) {
      doom.network.stack.firewall = {
        extraTCPPorts = cfg.extraTCPPorts;
        extraTCPPortRanges = cfg.extraTCPPortRanges;
        extraUDPPorts = cfg.extraUDPPorts;
        extraUDPPortRanges = cfg.extraUDPPortRanges;
        inherit (cfg) panicMode;
      };
    })

    ########################################
    # NetworkManager backend
    ########################################
    (lib.mkIf isNM {
      networking.networkmanager = {
        enable = lib.mkDefault true;
        unmanaged = containerIfaces;
      };
      systemd.services.NetworkManager-wait-online.enable = lib.mkDefault cfg.waitOnline;
      systemd.network.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = cfg.staticIp.bridge == null;
          message = "Bridges require networkd backend.";
        }
        {
          assertion = cfg.staticIp.taps == {};
          message = "TAP interfaces require networkd backend.";
        }
      ];
    })

    ########################################
    # systemd-networkd backend
    ########################################
    (lib.mkIf isNetworkd {
      networking = {
        networkmanager.enable = lib.mkDefault false;
        useDHCP = lib.mkDefault false;
        nat = lib.mkIf (cfg.staticIp.taps != {} && cfg.staticIp.bridge == null) {
          enable = true;
          internalInterfaces = lib.attrNames cfg.staticIp.taps;
          externalInterface = cfg.staticIp.interface;
        };
      };

      services.resolved.enable = lib.mkDefault true;
      systemd.network.enable = lib.mkDefault true;
      systemd.network.wait-online = {
        enable = lib.mkDefault cfg.waitOnline;
        anyInterface = lib.mkDefault true;
        timeout = lib.mkDefault 15;
        ignoredInterfaces = containerIfaces;
      };

      systemd.network = {
        netdevs = lib.mkMerge [
          (lib.mkIf (cfg.staticIp.bridge != null) {
            "10-${cfg.staticIp.bridge}" = {
              netdevConfig = {
                Name = cfg.staticIp.bridge;
                Kind = "bridge";
              };
            };
          })
          (lib.mapAttrs' (name: tapCfg:
              lib.nameValuePair "20-${name}" {
                netdevConfig = {
                  Name = name;
                  Kind = "tap";
                };
                tapConfig.User = cfg.staticIp.tapUser;
              })
            cfg.staticIp.taps)
        ];

        networks = lib.mkMerge [
          # Container virtual interfaces (keep unmanaged by systemd-networkd)
          {
            "01-container-virtual-unmanaged" = {
              matchConfig.Name = "ve-* veth* podman* docker0 br-*";
              linkConfig.Unmanaged = "yes";
            };
          }

          # UNIFIED PHYSICAL INTERFACE LOGIC
          {
            "10-${cfg.staticIp.interface}" = {
              matchConfig.Name =
                if cfg.staticIp.matchName != null
                then cfg.staticIp.matchName
                else cfg.staticIp.interface;
              # Relaxed check to prevent the 'degraded' hang
              linkConfig.RequiredForOnline = "routable";

              networkConfig = lib.mkMerge [
                {
                  IPv4Forwarding =
                    if cfg.forwarding
                    then "yes"
                    else "no";
                  LinkLocalAddressing =
                    if cfg.ipv6
                    then "ipv6"
                    else "no";
                  IPv6AcceptRA =
                    if cfg.ipv6 && cfg.staticIp.bridge == null
                    then "yes"
                    else "no";
                  DHCP =
                    if isStatic || cfg.staticIp.bridge != null
                    then "no"
                    else "yes";
                }
                (lib.mkIf (cfg.staticIp.bridge != null) {Bridge = cfg.staticIp.bridge;})
              ];

              # IP goes here only if NOT bridged
              address = lib.mkIf (isStatic && cfg.staticIp.bridge == null) [
                (mkCidr cfg.staticIp.address cfg.staticIp.prefixLength)
              ];
              gateway =
                lib.mkIf (isStatic && cfg.staticIp.bridge == null && cfg.staticIp.gateway != null)
                [cfg.staticIp.gateway];
              dns =
                lib.mkIf (isStatic && cfg.staticIp.bridge == null)
                (cfg.staticIp.upstreamNameservers ++ lib.optionals tailscaleEnabled tailDns);
            };
          }

          # BRIDGE (IP Owner if it exists)
          (lib.mkIf (isStatic && cfg.staticIp.bridge != null) {
            "20-${cfg.staticIp.bridge}" = {
              matchConfig.Name = cfg.staticIp.bridge;
              address = [(mkCidr cfg.staticIp.address cfg.staticIp.prefixLength)];
              gateway = lib.mkIf (cfg.staticIp.gateway != null) [cfg.staticIp.gateway];
              dns = cfg.staticIp.upstreamNameservers ++ lib.optionals tailscaleEnabled tailDns;
              networkConfig = {
                IPv4Forwarding =
                  if cfg.forwarding
                  then "yes"
                  else "no";
                LinkLocalAddressing =
                  if cfg.ipv6
                  then "ipv6"
                  else "no";
                IPv6AcceptRA =
                  if cfg.ipv6
                  then "yes"
                  else "no";
              };
            };
          })

          # TAPS
          (lib.mapAttrs' (name: tapCfg:
              lib.nameValuePair "30-${name}" {
                matchConfig.Name = name;
                linkConfig.RequiredForOnline = "no";
                networkConfig = lib.mkMerge [
                  {
                    IPv4Forwarding =
                      if cfg.forwarding
                      then "yes"
                      else "no";
                  }
                  (lib.mkIf (cfg.staticIp.bridge != null) {Bridge = cfg.staticIp.bridge;})
                ];
                address = lib.mkIf (cfg.staticIp.bridge == null) [
                  (mkCidr tapCfg.address tapCfg.prefixLength)
                ];
              })
            cfg.staticIp.taps)

          # Fallback plug-and-play DHCP for any other physical ethernet NICs
          {
            "99-ethernet-default" = {
              matchConfig.Type = "ether";
              networkConfig.DHCP = "yes";
              linkConfig.RequiredForOnline = "no";
            };
          }
        ];
      };
    })
  ];
}
