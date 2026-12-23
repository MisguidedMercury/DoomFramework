# All options

Made from the modules themselves. Rebuild this page after changing a module:

```sh
nix build .#options && cat result > docs/options.md
```

## System options

These go in `hosts/<host>/configuration.nix`.

### doom.desktop

| Option | What it does | Default |
| --- | --- | --- |
| `doom.desktop.des.cinnamon.enable` | Turn on Cinnamon desktop environment. | `false` |
| `doom.desktop.des.cosmic.enable` | Turn on System76 COSMIC desktop environment. | `false` |
| `doom.desktop.des.gnome.enable` | Turn on Gnome. | `false` |
| `doom.desktop.des.plasma.enable` | Turn on KDE Plasma 6 desktop environment. | `false` |
| `doom.desktop.des.xfce.enable` | Turn on XFCE. | `false` |
| `doom.desktop.dms.cosmic_greeter.enable` | Turn on COSMIC Greeter display manager. | `false` |
| `doom.desktop.dms.defaultSession` | Default desktop session for display managers (maps to `services.displayManager.defaultSession`). Display managers may set a conditional `lib.mkDefault` only when their paired DE/WM is enabled; hosts can explicitly override this to any installed session. | `null` |
| `doom.desktop.dms.gdm.enable` | Turn on GDM. | `false` |
| `doom.desktop.dms.greetd.command` | Custom greeter command when `greeter = "custom"`. | `null` |
| `doom.desktop.dms.greetd.enable` | Turn on greetd minimal login manager. | `false` |
| `doom.desktop.dms.greetd.extraArgs` | Extra CLI arguments passed to tuigreet. | `[ ]` |
| `doom.desktop.dms.greetd.greeter` | Greeter frontend to launch under greetd. | `"tuigreet"` |
| `doom.desktop.dms.greetd.regreetCssFile` | Optional CSS file for styling ReGreet (loaded via `programs.regreet.extraCss`). | `null` |
| `doom.desktop.dms.greetd.regreetSettings` | Settings passed to `programs.regreet.settings` when `greeter = "regreet"`. | `{ }` |
| `doom.desktop.dms.lightdm.enable` | Turn on LightDM. | `false` |
| `doom.desktop.dms.ly.enable` | Turn on Ly TUI display manager. | `false` |
| `doom.desktop.dms.ly.settings` | Settings passed to `services.displayManager.ly.settings` (/etc/ly/config.ini). | `{ }` |
| `doom.desktop.dms.sddm.astronautTheme` | Embedded sddm-astronaut preset theme (set null to disable installing sddm-astronaut). | `"astronaut"` |
| `doom.desktop.dms.sddm.autoNumlock` | Enable NumLock automatically at login. | `true` |
| `doom.desktop.dms.sddm.cursorSize` | Cursor size used in SDDM. | `24` |
| `doom.desktop.dms.sddm.cursorTheme` | Cursor theme used in SDDM. | `"Bibata-Modern-Ice"` |
| `doom.desktop.dms.sddm.enable` | Turn on SDDM display manager. | `false` |
| `doom.desktop.dms.sddm.enableHidpi` | Enable HiDPI scaling for SDDM. | `true` |
| `doom.desktop.dms.sddm.extraPackages` | Additional packages exposed to SDDM themes. | `[ ]` |
| `doom.desktop.dms.sddm.extraSettings` | Extra SDDM settings merged into `services.displayManager.sddm.settings`. | `{ }` |
| `doom.desktop.dms.sddm.rememberLastUser` | Remember the last logged-in user. | `true` |
| `doom.desktop.dms.sddm.theme` | SDDM theme name. | `"sddm-astronaut-theme"` |
| `doom.desktop.dms.sddm.wayland` | Run SDDM on Wayland. | `true` |
| `doom.desktop.portals.xdg.enable` | Turn on XDG user directories and portal management. | `false` |
| `doom.desktop.portals.xdg.extraPortals` | Extra portal implementations to register with NixOS xdg.portal. | `[ ]` |
| `doom.desktop.portals.xdg.interfaceOverrides` | Explicit per-interface portal backend bindings merged into registered WM sessions. | `{ }` |
| `doom.desktop.portals.xdg.portalOrder` | Custom portal backends prioritized ahead of gtk and session-specific fallbacks. | `[ ]` |
| `doom.desktop.portals.xdg.sessions` | Map of standalone WM session names to their compositor-specific fallback portal(s). Generates <session>-portals.conf with `portalOrder ++ ["gtk"] ++ fallbacks` without emitting a global `common` portals.conf that would hijack full DEs like GNOME. | `{ }` |
| `doom.desktop.wms.hyprland.enable` | Turn on Hyprland. | `false` |
| `doom.desktop.wms.hyprland.iioOutput` | Monitor output name to rotate on accelerometer events when `doom.hardware.sensors.iio.enable = true`. If `null`, automatically selects the first `eDP-*` display (or primary monitor). | `null` |
| `doom.desktop.wms.hyprland.iioTabletModeOnly` | When enabled on 2-in-1 convertibles exposing a tablet-mode switch (`thinkpad_acpi/hotkey_tablet_mode`) or IIO `hinge` angle sensor (`in_angl0_raw >= 190°`), only rotate the display when folded into tablet/tent/stand mode and keep orientation locked to `normal` (`0`) during normal clamshell laptop use. Devices without a tablet switch or hinge sensor always rotate on accelerometer events. | `true` |
| `doom.desktop.wms.i3.enable` | Turn on i3 tiling X11 window manager. | `false` |
| `doom.desktop.wms.mango.enable` | Turn on Mango (MangoWC) dynamic tiling Wayland compositor (dwl + scenefx). | `false` |
| `doom.desktop.wms.mango.xwayland.enable` | Enable XWayland support for X11 applications under Mango. | `true` |
| `doom.desktop.wms.niri.enable` | Turn on Niri scrollable-tiling Wayland compositor. | `false` |
| `doom.desktop.wms.niri.xwayland.enable` | Install xwayland-satellite for X11 application support under Niri. | `true` |
| `doom.desktop.wms.qtile.enable` | Turn on Qtile, a tiling window manager in Python, on Wayland. | `false` |
| `doom.desktop.wms.qtile.extraPackages` | Python packages that config.py can import. | `p: []` |
| `doom.desktop.wms.qtile.package` | The qtile package to use. | `pkgs.python3.pkgs.qtile` |
| `doom.desktop.wms.river.enable` | Turn on River dynamic tiling Wayland compositor. | `false` |
| `doom.desktop.wms.sway.enable` | Turn on Sway tiling Wayland compositor. | `false` |

### doom.hardware

| Option | What it does | Default |
| --- | --- | --- |
| `doom.hardware.audio.pipewire.alsa.enable` | Turn on Enable ALSA PipeWire support.. | `false` |
| `doom.hardware.audio.pipewire.clock.allowedRates` | Allowed dynamic sample rates (Hz) for native hi-res playback without resampling. | (see the file) |
| `doom.hardware.audio.pipewire.clock.rate` | Default PipeWire graph clock sample rate (Hz). | `48000` |
| `doom.hardware.audio.pipewire.enable` | Turn on PipeWire audio daemon. | `false` |
| `doom.hardware.audio.pipewire.jack.enable` | Turn on Enable JACK PipeWire support (via `pw-jack` wrapper).. | `false` |
| `doom.hardware.audio.pipewire.pulse.enable` | Turn on Enable PulseAudio PipeWire support.. | `false` |
| `doom.hardware.graphics.intel_arc.enable` | Turn on Intel Arc graphics. | `false` |
| `doom.hardware.graphics.nvidia.enable` | Turn on NVIDIA graphics with the official driver. | `false` |
| `doom.hardware.graphics.nvidia.laptop.enable` | Turn on both graphics chips of a laptop: Intel for the desktop, NVIDIA for programs started with `nvidia-offload`. | `false` |
| `doom.hardware.graphics.nvidia.laptop.intelBusId` | Where the Intel chip is. `lspci` shows it, for example as 00:02.0. | `"PCI:0@0:2:0"` |
| `doom.hardware.graphics.nvidia.laptop.nvidiaBusId` | Where the NVIDIA chip is. `lspci` shows it, for example as 01:00.0. | `"PCI:1@0:0:0"` |
| `doom.hardware.graphics.nvidia.open` | Use NVIDIA's open kernel module. RTX 50 cards and newer need `true`. | `false` |
| `doom.hardware.graphics.nvidia.powerManagement` | Save video memory on suspend. Try `true` if the screen is corrupted after sleep. | `false` |
| `doom.hardware.peripherals.bluetooth.enable` | Turn on Bluetooth. | `false` |
| `doom.hardware.peripherals.gpu_screen_recorder.enable` | Turn on GPU Screen Recorder with KMS setcap wrappers for promptless Wayland recording. | `false` |
| `doom.hardware.peripherals.i2c.enable` | Turn on I2C bus support. | `false` |
| `doom.hardware.peripherals.printing.enable` | Turn on Printing. | `false` |
| `doom.hardware.peripherals.uinput.enable` | Turn on uinput virtual input device. | `false` |
| `doom.hardware.power.battery.chargeProtection` | Enable battery charge protection (limiting maximum charge to extend battery health). | `false` |
| `doom.hardware.power.battery.maxCharge` | Maximum battery charge percentage threshold (stops charging when reached). | `80` |
| `doom.hardware.power.battery.startCharge` | Threshold percentage where charging begins again when connected to AC. | `75` |
| `doom.hardware.power.enable` | Turn on Power management. | `false` |
| `doom.hardware.power.hibernation.delaySec` | HibernateDelaySec for suspend-then-hibernate (defaults to 30 minutes). | `"1800"` |
| `doom.hardware.power.hibernation.enable` | Enable kernel resume support for hibernation. | `false` |
| `doom.hardware.power.hibernation.resumeDevice` | Partition or device mapper containing swap for resume. | `null` |
| `doom.hardware.power.hibernation.resumeOffset` | Swapfile physical block offset (for Btrfs/Ext4 swapfiles). | `null` |
| `doom.hardware.power.lidSwitch` | Action when closing the laptop lid on battery. | `"suspend"` |
| `doom.hardware.power.lidSwitchDocked` | Action when closing the laptop lid while connected to an external display (clamshell mode). | `"ignore"` |
| `doom.hardware.power.lidSwitchExternalPower` | Action when closing the laptop lid while connected to AC power. | `"suspend"` |
| `doom.hardware.power.mode` | Default sleep action when closing the lid or triggering sleep. | `"suspend"` |
| `doom.hardware.sensors.iio.enable` | Turn on IIO sensor proxy (accelerometer and ambient light sensors). | `false` |

### doom.network

| Option | What it does | Default |
| --- | --- | --- |
| `doom.network.edge.adguard.allowedSubnets` | Subnets allowed to query DNS and access the Web UI when openFirewall is false. | (see the file) |
| `doom.network.edge.adguard.bootstrapDns` | Bootstrap DNS servers used to resolve upstream DoH/DoT resolvers. | (see the file) |
| `doom.network.edge.adguard.enable` | Turn on AdGuard Home. | `false` |
| `doom.network.edge.adguard.extraSettings` | Extra settings merged into services.adguardhome.settings. | `{ }` |
| `doom.network.edge.adguard.filtering.parental` | Enable parental control (blocking adult domains). | `false` |
| `doom.network.edge.adguard.filtering.protection` | Enable general protection and filter lists. | `true` |
| `doom.network.edge.adguard.filtering.safeSearch` | Enforce SafeSearch across search engines (Google, YouTube, Bing, etc.). | `false` |
| `doom.network.edge.adguard.filters` | List of blocklist URLs or filter attribute sets ({ name, url, enabled }). | (see the file) |
| `doom.network.edge.adguard.openFirewall` | Open DNS (port 53) and Web UI port globally in firewall instead of restricting to allowedSubnets. | `false` |
| `doom.network.edge.adguard.port` | Web UI port for AdGuard Home. | `9998` |
| `doom.network.edge.adguard.upstreamDns` | Upstream DNS resolvers for queries. | (see the file) |
| `doom.network.edge.adguard.upstreamMode` | Upstream DNS query resolution mode (fastest_addr, parallel, or load_balance). | `"fastest_addr"` |
| `doom.network.edge.caddy.configDir` | Directory containing Caddy configuration files (entrypoint and modular imports). If provided as a path (e.g. ../../../configs/system/caddy), the entire directory is copied into the store so multi-file relative imports (e.g. `import conf.d/*`) work. Defaults to `doom.system.runtime.environment.mkSource "caddy"` if set. | `"./configs/system/caddy"` |
| `doom.network.edge.caddy.configFile` | Direct path to a single Caddyfile. Used if configDir is null. | `null` |
| `doom.network.edge.caddy.enable` | Turn on Caddy web server and reverse proxy (hardened system daemon). | `false` |
| `doom.network.edge.caddy.entrypoint` | Main entrypoint file inside configDir. | `"Caddyfile"` |
| `doom.network.edge.caddy.extraConfig` | Raw Caddyfile configuration lines to use when both configDir and configFile are null. | `""` |
| `doom.network.edge.caddy.mutable` | Whether Caddy should load configuration live from filesystem (mutable) or purely from the Nix store (immutable). | `false` |
| `doom.network.edge.caddy.openFirewall` | Whether to open HTTP (80) and HTTPS (443) ports in the firewall. | `true` |
| `doom.network.edge.caddy.package` | The Caddy package to use. | `<derivation caddy-2.11.9>` |
| `doom.network.remote.kde_connect.enable` | Turn on kde connect for phone pairing.. | `false` |
| `doom.network.remote.kde_connect.openFirewall` | Whether to open KDE Connect port ranges (1714-1764) in the firewall. | `true` |
| `doom.network.remote.ssh.allowedUsers` | List of users allowed to connect via SSH. | (see the file) |
| `doom.network.remote.ssh.authorizedKeys` | SSH authorized public keys for the primary user. | `[ ]` |
| `doom.network.remote.ssh.enable` | Enable OpenSSH daemon. | `false` |
| `doom.network.remote.ssh.initrdUnlock.enable` | Enable Dropbear SSH in initrd for remote LUKS unlocking. | `false` |
| `doom.network.remote.ssh.openFirewall` | Whether to open the SSH port in the firewall. | `true` |
| `doom.network.remote.ssh.port` | SSH server port | `22` |
| `doom.network.remote.ssh.rootAuthorizedKeys` | SSH authorized public keys for root. | `[ ]` |
| `doom.network.remote.ssh.user` | The user allowed to SSH into this machine. | `"mercury"` |
| `doom.network.stack.firewall.checkReversePath` | Reverse path filtering policy. 'loose' is required for Docker, Podman, Tailscale, and MicroVM asymmetric routing. | `"loose"` |
| `doom.network.stack.firewall.enable` | Enable declarative firewall management powered by nftables. | `true` |
| `doom.network.stack.firewall.extraTCPPortRanges` | List of additional TCP port ranges to open. | `[ ]` |
| `doom.network.stack.firewall.extraTCPPortRanges.*.from` |  |  |
| `doom.network.stack.firewall.extraTCPPortRanges.*.to` |  |  |
| `doom.network.stack.firewall.extraTCPPorts` | List of additional TCP ports to open in the firewall. | `[ ]` |
| `doom.network.stack.firewall.extraUDPPortRanges` | List of additional UDP port ranges to open. | `[ ]` |
| `doom.network.stack.firewall.extraUDPPortRanges.*.from` |  |  |
| `doom.network.stack.firewall.extraUDPPortRanges.*.to` |  |  |
| `doom.network.stack.firewall.extraUDPPorts` | List of additional UDP ports to open in the firewall. | `[ ]` |
| `doom.network.stack.firewall.panicMode` | Turn on Drop all incoming ports and heavily throttle ICMP ping requests. | `false` |
| `doom.network.stack.firewall.trustedInterfaces` | Interfaces whose incoming traffic is completely trusted without packet filtering. | `[ ]` |
| `doom.network.stack.networking.backend` | Networking backend to use. | `"networkmanager"` |
| `doom.network.stack.networking.extraTCPPortRanges` | Deprecated: Use doom.network.stack.firewall.extraTCPPortRanges instead. | `[ ]` |
| `doom.network.stack.networking.extraTCPPortRanges.*.from` |  |  |
| `doom.network.stack.networking.extraTCPPortRanges.*.to` |  |  |
| `doom.network.stack.networking.extraTCPPorts` | Deprecated: Use doom.network.stack.firewall.extraTCPPorts instead. | `[ ]` |
| `doom.network.stack.networking.extraUDPPortRanges` | Deprecated: Use doom.network.stack.firewall.extraUDPPortRanges instead. | `[ ]` |
| `doom.network.stack.networking.extraUDPPortRanges.*.from` |  |  |
| `doom.network.stack.networking.extraUDPPortRanges.*.to` |  |  |
| `doom.network.stack.networking.extraUDPPorts` | Deprecated: Use doom.network.stack.firewall.extraUDPPorts instead. | `[ ]` |
| `doom.network.stack.networking.forwarding` | Pass traffic between networks, for a router or a VM host. Docker turns this on by itself. | `false` |
| `doom.network.stack.networking.hostId` | The unique 32-bit host identifier (8 hex characters) for this machine. | `null` |
| `doom.network.stack.networking.hostname` |  | `"nixos"` |
| `doom.network.stack.networking.hosts` | Extra hosts entries to add to /etc/hosts. | `{ }` |
| `doom.network.stack.networking.ipv6` | Use IPv6. | `true` |
| `doom.network.stack.networking.panicMode` | Turn on panic mode (old name of doom.network.stack.firewall.panicMode). | `false` |
| `doom.network.stack.networking.staticIp.address` |  | `null` |
| `doom.network.stack.networking.staticIp.bridge` |  | `null` |
| `doom.network.stack.networking.staticIp.extraBridgeInterfaces` |  | `[ ]` |
| `doom.network.stack.networking.staticIp.gateway` |  | `null` |
| `doom.network.stack.networking.staticIp.interface` |  | `"eno1"` |
| `doom.network.stack.networking.staticIp.matchName` | Optional glob pattern to match interface name in systemd-networkd. | `null` |
| `doom.network.stack.networking.staticIp.prefixLength` |  | `24` |
| `doom.network.stack.networking.staticIp.tapUser` |  | `"microvm"` |
| `doom.network.stack.networking.staticIp.taps` |  | `{ }` |
| `doom.network.stack.networking.staticIp.taps.<name>.address` |  |  |
| `doom.network.stack.networking.staticIp.taps.<name>.prefixLength` |  | `24` |
| `doom.network.stack.networking.staticIp.upstreamNameservers` |  | (see the file) |
| `doom.network.stack.networking.waitOnline` | Whether to block `network-online.target` on `NetworkManager-wait-online.service` or `systemd-networkd-wait-online.service` during boot. Defaults to `false` for `networkmanager` (workstations/laptops) and `true` for `networkd` (servers). | `false` |
| `doom.network.sync.google_drive.enable` | Turn on Google Drive. | `false` |
| `doom.network.sync.syncthing.configDir` | Configuration directory for Syncthing. | `"/var/lib/syncthing"` |
| `doom.network.sync.syncthing.dataDir` | Data directory for Syncthing. | `"/var/lib/syncthing"` |
| `doom.network.sync.syncthing.enable` | Turn on Syncthing. | `false` |
| `doom.network.sync.syncthing.group` | Group to run Syncthing as. | `"users"` |
| `doom.network.sync.syncthing.user` | User to run Syncthing as. | `""` |
| `doom.network.vpn.tailscale.enable` | Turn on Tailscale. | `false` |
| `doom.network.vpn.tailscale.openFirewall` | Whether to open the Tailscale UDP port in the firewall. | `true` |
| `doom.network.vpn.tailscale.port` | The UDP port on which Tailscale listens. | `41641` |
| `doom.network.vpn.tailscale.trustInterface` | Whether to trust inbound traffic on tailscale0 (private tailnet mesh). | `true` |

### doom.programs

| Option | What it does | Default |
| --- | --- | --- |
| `doom.programs.gaming.steam.enable` | Turn on Steam. | `false` |
| `doom.programs.utilities.gnome_disks.enable` | Turn on Gnome disks. | `false` |

### doom.security

| Option | What it does | Default |
| --- | --- | --- |
| `doom.security.auth.polkit.agent` | Graphical Polkit authentication agent UI started as `doom-polkit-agent.service` for standalone window managers / Wayland compositors: - `"kde"`: Qt6/Kirigami agent (`polkit-kde-agent-1`, full `pam_u2f`/biometric + `PAM_TEXT_INFO` cue support, inherits `qtengine` themes) - `"pantheon"`: Elementary GTK4/libadwaita Polkit agent (immediate `pam_u2f` touch, no inline cue text) - `"soteria"`: Lightweight Rust/GTK4 agent (password-first; does not initiate PAM until submit or display `PAM_TEXT_INFO` cues) - `"gnome"`: Classic GTK3 `polkit-gnome` agent - `"mate"`: Lightweight GTK3 `mate-polkit` agent - `"hyprpolkitagent"`: Hyprland `hyprtoolkit` agent - `"custom"`: Custom executable via `customExecStart` (e.g., a Quickshell agent) - `"none"`: Daemon/policy only — no graphical agent unit (headless servers or shell-provided agents) | `if any doom.desktop.wms.*.enable then "kde" else "none"` |
| `doom.security.auth.polkit.customExecStart` | Command executed by `doom-polkit-agent.service` when `agent = "custom"`. | `null` |
| `doom.security.auth.polkit.enable` | Turn on Polkit daemon and policy framework. | `false` |
| `doom.security.auth.polkit.skipDesktops` | `XDG_CURRENT_DESKTOP` entries (matched per colon-separated token) where `doom-polkit-agent.service` is skipped because the desktop environment already provides its own built-in Polkit agent. | (see the file) |
| `doom.security.auth.ssh_agent.addKeysToAgent` | Value for `AddKeysToAgent` in `/etc/ssh/ssh_config` when `agent = "openssh"`. Accepts `"yes"`, `"no"`, `"ask"`, `"confirm"`, or a timeout interval (e.g. `"4h"`). Defaults to `"yes"` so keys are cached in `ssh-agent` automatically on first use. | `"yes"` |
| `doom.security.auth.ssh_agent.agent` | SSH authentication agent to run for user sessions: - `"openssh"`: Native OpenSSH `ssh-agent` (`programs.ssh.startAgent = true`). Full FIDO2/`-sk` (YubiKey) and standard key support; disables `gcr-ssh-agent`. - `"gcr"`: GNOME `gcr-ssh-agent` (`services.gnome.gcr-ssh-agent.enable = true`). Integrates with GNOME Keyring for passphrase auto-unlock. - `"onepassword"`: 1Password GUI SSH agent (`~/.1password/agent.sock`). Disables both `ssh-agent` and `gcr-ssh-agent`; requires `doom.security.secrets.onepassword.enable`. - `"none"`: Explicitly disable system SSH agents (`startAgent` and `gcr-ssh-agent`). | `"openssh"` |
| `doom.security.auth.ssh_agent.enable` | Turn on SSH authentication agent management. | `false` |
| `doom.security.auth.ssh_agent.enableAskPassword` | Enable `programs.ssh.enableAskPassword` when `agent = "openssh"` for graphical passphrase/PIN prompts. | `true` |
| `doom.security.disk.tpm_unlock.enable` | Turn on unlocking the encrypted disk with the TPM chip instead of a password. Run `sudo doom-tpm-unlock` once after the install. The password stays as a fallback . | `false` |
| `doom.security.secrets.gnome_keyring.enable` | Turn on Keyring. | `false` |
| `doom.security.secrets.onepassword.allowedBrowsers` | Additional custom browser binaries to whitelist in 1Password. | `[ ]` |
| `doom.security.secrets.onepassword.enable` | Turn on 1Password. | `false` |
| `doom.security.secrets.onepassword.enableZenIntegration` | Allow Zen browser binaries to integrate with 1Password. | `false` |
| `doom.security.secrets.onepassword.polkitOwners` | List of users authorized to use 1Password polkit integration. | `[ ]` |
| `doom.security.secrets.sops_nix.defaultSopsFile` | The default path to the encrypted SOPS file. | `null` |
| `doom.security.secrets.sops_nix.enable` | Enable SOPS-nix secret management. | `true` |
| `doom.security.secrets.sops_nix.keyFile` | Path to the age identities file. | `"/etc/sops/identities.txt"` |
| `doom.security.secrets.sops_nix.sshKeyPaths` | Paths to SSH host keys for age decryption. | (see the file) |

### doom.system

| Option | What it does | Default |
| --- | --- | --- |
| `doom.system.boot.console.keymap` | Keyboard layout for the system console. | `"us"` |
| `doom.system.boot.plymouth.custom.backgroundColor` | RGB background color as three floats in `[0.0, 1.0]`. | (see the file) |
| `doom.system.boot.plymouth.custom.fit` | How Plymouth scales frames onto the display at boot: - `contain`: fill screen while preserving aspect ratio (recommended, no cropping or distortion). - `cover`: fill screen edge-to-edge (crops slight edges if aspect ratios differ). - `native`: draw at unscaled pixel size, centered on screen. | `"contain"` |
| `doom.system.boot.plymouth.custom.fps` | Frame extraction and playback rate (frames per second) for custom animations. | `30` |
| `doom.system.boot.plymouth.custom.loop` | Whether the custom animation loops continuously or holds on the last frame. | `true` |
| `doom.system.boot.plymouth.custom.maxHeight` | Vertical resolution target (in px) when pre-scaling video/GIF frames at build time. | `1080` |
| `doom.system.boot.plymouth.custom.maxWidth` | Optional horizontal resolution target (in px) when pre-scaling video/GIF frames at build time. Defaults to `maxHeight * 16 / 9` (1920 when `maxHeight = 1080`). | `null` |
| `doom.system.boot.plymouth.custom.media` | Path to a video (`.mp4`/`.webm`), `.gif`, or directory of `.png` frames when `source = "custom"`. | `null` |
| `doom.system.boot.plymouth.enable` | Turn on Plymouth boot splash animation. | `false` |
| `doom.system.boot.plymouth.logo` | Optional custom PNG logo for `boot.plymouth.logo` (used by `bgrt`/`spinner`). | `null` |
| `doom.system.boot.plymouth.source` | Theme provider for Plymouth: - `adi1090x`: prebuilt animated pack (`adi1090x-plymouth-themes`, default theme `"rings"`). - `bgrt`: seamless UEFI OEM logo + NixOS spinner (`nixos-bgrt-plymouth`). - `catppuccin`: Catppuccin Plymouth pack (`catppuccin-plymouth`). - `builtin`: stock Plymouth themes (`bgrt`, `spinner`, `fade-in`, `details`). - `custom`: compile a video (`.mp4`/`.webm`), `.gif`, or directory of `.png` frames into an animated Plymouth script theme. | `"adi1090x"` |
| `doom.system.boot.plymouth.theme` | Selected Plymouth theme name. | `"rings"` |
| `doom.system.boot.plymouth.themePackages` | Theme packages to install for Plymouth (auto-populated from `source`). | (see the file) |
| `doom.system.locale.datetime.autoTimezone` | Enable automatic network-based timezone switching (tzupdate) | `false` |
| `doom.system.locale.datetime.timezone` | Fallback time zone for the system if dynamic detection fails | `"America/Chicago"` |
| `doom.system.locale.fonts.enable` | Turn on fonts for all languages, emoji, documents and code. | `false` |
| `doom.system.locale.fonts.extra` | More font packages. | `[ ]` |
| `doom.system.locale.fonts.microsoft` | Turn on Microsoft's own fonts (Arial, Calibri and others). They are not free software. | `false` |
| `doom.system.locale.locales.locale` | Default system locale. | `"en_US.UTF-8"` |
| `doom.system.runtime.auto_upgrade.allowReboot` | Restart by itself when the new system has a new kernel. | `false` |
| `doom.system.runtime.auto_upgrade.enable` | Turn on nightly rebuilds from the flake in `flake`. | `false` |
| `doom.system.runtime.auto_upgrade.flake` | Where the nightly rebuild finds the configuration. | `"path:/home/mercury/DoomFramework"` |
| `doom.system.runtime.environment.configsPath` | Global filesystem base path or flake directory path for OS/system daemon configs. Set to `null` by default. Point this to your system config directory (e.g. `configs/system`) so system services can auto-discover their modular config directories. | `null` |
| `doom.system.runtime.environment.mkSource` | Helper function to resolve system daemon config paths according to global `configsPath` and `mutable`. | `<function>` |
| `doom.system.runtime.environment.mutable` | Whether system daemon configs should be mutable (live out-of-store symlinking) or immutable (pure in-store builds). Defaults to true if `configsPath` is a string path (filesystem), false if it is a Nix path (store). | `false` |
| `doom.system.runtime.fhs.enable` | Turn on FHS. | `false` |
| `doom.system.runtime.home_manager.enable` | Turn on Home Manager, which manages apps and dotfiles for the user. | `false` |
| `doom.system.runtime.nh.clean.dates` | Systemd calendar interval for `nh clean all`. | `"weekly"` |
| `doom.system.runtime.nh.clean.enable` | Enable periodic garbage collection via `nh clean all` (disables `nix.gc.automatic` to avoid NixOS assertion conflicts). | `false` |
| `doom.system.runtime.nh.clean.extraArgs` | Extra arguments passed to `nh clean all`. | `"--keep-since 7d --keep 5"` |
| `doom.system.runtime.nh.enable` | Turn on nh (Yet another Nix CLI helper with bundled nom & nvd). | `false` |
| `doom.system.runtime.nh.flake` | Default flake path exported as NH_FLAKE. | `"/home/mercury/DoomFramework"` |
| `doom.system.runtime.nh.package` | The nh package to install. | `<derivation nh-4.5.2>` |
| `doom.system.storage.trash.enable` | Turn on Trash. | `false` |
| `doom.system.storage.zfs.autoScrub` | Turn on periodic ZFS pool scrubbing. | `true` |
| `doom.system.storage.zfs.autoTrim` | Turn on periodic ZFS pool trimming. | `true` |
| `doom.system.storage.zfs.enable` | Turn on ZFS Support. | `false` |
| `doom.system.storage.zfs.extraPools` | List of extra ZFS pools to import automatically on boot. | `[ ]` |

### doom.user

| Option | What it does | Default |
| --- | --- | --- |
| `doom.user.email` | Email address used for Git commits. | `"hxnterwelch@icloud.com"` |
| `doom.user.extraGroups` | Groups on top of the usual ones. | `[ ]` |
| `doom.user.fullName` | Full name, also used for Git commits. | `"Hunter Welch"` |
| `doom.user.hashedPassword` | Login password, as a hash from `mkpasswd`. `passwd` cannot change it. | `"$y$j9T$FgLHdnZZEwfPwFu2GZ6sp1$uw9INKFu/JUeYR4Ldv1lNajyat4L5PsnLiEweuInFXB"` |
| `doom.user.name` | Login name. | `"mercury"` |

### doom.virtualization

| Option | What it does | Default |
| --- | --- | --- |
| `doom.virtualization.containers.compose2nix.enable` | Turn on Compose2nix. | `false` |
| `doom.virtualization.containers.docker.autoPrune.dates` | Systemd timer schedule (`OnCalendar`) for safe Docker cache pruning. | `"weekly"` |
| `doom.virtualization.containers.docker.autoPrune.enable` | Turn on safe weekly pruning of stale Docker BuildKit cache and dangling images (preserves stopped containers such as Distrobox). | `false` |
| `doom.virtualization.containers.docker.autoPrune.maxAge` | Minimum age of BuildKit cache entries before pruning (e.g. `168h` = 7 days). | `"168h"` |
| `doom.virtualization.containers.docker.enable` | Turn on Docker. | `false` |
| `doom.virtualization.containers.docker.enableOnBoot` | Whether to start `docker.service` unconditionally at boot. Set to `false` on workstations/laptops to use systemd socket activation (`docker.socket`), avoiding multi-second BuildKit initialization during graphical boot. | `true` |
| `doom.virtualization.containers.oci.enable` | Turn on oci-containers base engine. | `false` |
| `doom.virtualization.stacks.immich.enable` | Turn on Immich. | `false` |
| `doom.virtualization.stacks.immich.openFirewall` | Whether to open the Immich port in the firewall. | `true` |
| `doom.virtualization.stacks.immich.port` | Host HTTP port for Immich. | `2283` |
| `doom.virtualization.stacks.immich.sopsFile` | SOPS file containing immich environment secrets. | `null` |
| `doom.virtualization.stacks.jellyfin.cacheDir` | Host path bind-mounted to /cache inside the Jellyfin container. | `"/mnt/services/jellyfin/cache"` |
| `doom.virtualization.stacks.jellyfin.configDir` | Host path bind-mounted to /config inside the Jellyfin container (SQLite DB, metadata, settings). | `"/mnt/services/jellyfin/config"` |
| `doom.virtualization.stacks.jellyfin.enable` | Turn on Jellyfin. | `false` |
| `doom.virtualization.stacks.jellyfin.extraMediaDir` | Optional secondary read-only media path bind-mounted to /media2. | `"/mnt/services/jellyfin/media2"` |
| `doom.virtualization.stacks.jellyfin.fontsDir` | Optional custom fonts directory bind-mounted read-only to /usr/local/share/fonts/custom. | `"/mnt/services/jellyfin/fonts"` |
| `doom.virtualization.stacks.jellyfin.mediaDir` | Host path bind-mounted to /media inside the Jellyfin container. | `"/mnt/services/jellyfin/media"` |
| `doom.virtualization.stacks.jellyfin.openFirewall` | Whether to open the Jellyfin port in the firewall. | `true` |
| `doom.virtualization.stacks.jellyfin.port` | Host HTTP port for Jellyfin. | `8096` |
| `doom.virtualization.stacks.jellyfin.publishedServerUrl` | The published server URL for Jellyfin (optional override). | `null` |
| `doom.virtualization.stacks.jellyfin.sopsFile` | SOPS file containing jellyfin-url secret. | `null` |
| `doom.virtualization.stacks.pgadmin.autoStart` | Whether to start the pgAdmin container automatically on boot (set `false` on laptops to avoid pulling `docker.service` at boot). | `true` |
| `doom.virtualization.stacks.pgadmin.dataPath` | Host directory path for persistent pgAdmin data. Must be writable by UID/GID 5050. | `/var/lib/pgadmin` |
| `doom.virtualization.stacks.pgadmin.enable` | Turn on pgAdmin 4 web interface. | `false` |
| `doom.virtualization.stacks.pgadmin.openFirewall` | Whether to open the pgAdmin port in the firewall. | `true` |
| `doom.virtualization.stacks.pgadmin.port` | Host HTTP port for pgAdmin. | `9999` |
| `doom.virtualization.stacks.pgadmin.sopsFile` | SOPS file containing pgadmin credentials. | `null` |
| `doom.virtualization.vms.libvirt.dbus.enable` | Enable D-Bus support for libvirtd. | `false` |
| `doom.virtualization.vms.libvirt.enable` | Turn on Libvirt. | `false` |
| `doom.virtualization.vms.libvirt.nss.enable` | Turn on Libvirt NSS hostname resolution on the host. | `false` |
| `doom.virtualization.vms.libvirt.nss.enableGuest` | Resolve guest-reported hostnames in addition to libvirt DHCP leases. | `true` |
| `doom.virtualization.vms.libvirt.runAsRoot` | Run libvirt QEMU processes as root instead of an unprivileged user. | `false` |
| `doom.virtualization.vms.libvirt.usbRedirection.enable` | Turn on SPICE USB redirection for guests. | `false` |
| `doom.virtualization.vms.libvirt.virtiofs.enable` | Turn on VirtioFS shared folders via virtiofsd. | `false` |
| `doom.virtualization.vms.libvirt.virtiofs.sharedDir` | Host directory managed via tmpfiles for VirtioFS guest sharing (null to disable directory creation). | `"/var/lib/libvirt/share"` |
| `doom.virtualization.vms.microvm.enable` | Turn on Microvm hypervisor host support. | `false` |
| `doom.virtualization.vms.microvm.guest.optimizations.enable` | Standardized kernel, initrd, and daemon footprint optimizations tailored for headless MicroVM guests: - **Minimal Scripted Initrd**: Disables systemd-in-initrd and default host controllers to minimize initrd size and achieve sub-second boot times. - **VirtIO Only**: Embeds only necessary virtio modules (pci, blk, balloon, console, net, virtiofs) and root filesystems (ext4, erofs). - **Stripped Closure**: Omits documentation, man pages, fontconfig, and command-not-found databases to minimize disk and closure footprint. - **Bypassed Blocking Services**: Disables systemd-udev-settle (no dynamic physical hardware to wait on), systemd-oomd, and one-shot catalog updates. - **Volatile Journald**: Restricts journal logs to volatile memory (capped at 32MB) to prevent disk I/O thrashing on virtual disks. | `false` |
| `doom.virtualization.vms.microvm.hostBridge.bridgeName` | Name of the host bridge network interface. | `"microvm"` |
| `doom.virtualization.vms.microvm.hostBridge.dhcp.dns` | DNS servers announced via DHCP to guest MicroVMs. | (see the file) |
| `doom.virtualization.vms.microvm.hostBridge.dhcp.enable` | Whether to run systemd-networkd DHCP server on the bridge. | `true` |
| `doom.virtualization.vms.microvm.hostBridge.dhcp.poolOffset` | DHCP dynamic IP pool start offset. | `10` |
| `doom.virtualization.vms.microvm.hostBridge.dhcp.poolSize` | DHCP dynamic IP pool size. | `50` |
| `doom.virtualization.vms.microvm.hostBridge.enable` | Turn on Host NAT bridge with DHCP for MicroVM guests. | `false` |
| `doom.virtualization.vms.microvm.hostBridge.gateway` | Host IPv4 address on the bridge interface. | `"10.100.0.1"` |
| `doom.virtualization.vms.microvm.hostBridge.prefixLength` | Subnet prefix length (e.g. 24 for /24). | `24` |
| `doom.virtualization.vms.microvm.hostBridge.subnet` | IPv4 subnet for the MicroVM guest network. | `"10.100.0.0/24"` |
| `doom.virtualization.vms.microvm.hostBridge.tapPattern` | systemd-networkd wildcard pattern matching guest TAP interfaces. | `"vm-*"` |
| `doom.virtualization.vms.microvm.vms` | Declarative MicroVM guests to run on the host. | `{ }` |
| `doom.virtualization.vms.microvm.vms.<name>.autostart` | Whether to start this MicroVM automatically on host boot. | `false` |
| `doom.virtualization.vms.microvm.vms.<name>.config` | NixOS configuration for this MicroVM. | `{ }` |
| `doom.virtualization.vms.microvm.vms.<name>.enable` | Whether to build and enable this MicroVM. | `true` |
| `doom.virtualization.vms.microvm.vms.<name>.extraModules` | Additional NixOS modules to include in this MicroVM. | `[ ]` |
| `doom.virtualization.vms.microvm.vms.<name>.restartIfChanged` | Whether to restart the MicroVM service when its configuration changes. | `true` |
| `doom.virtualization.vms.microvm.vms.<name>.specialArgs` | Additional specialArgs passed to the MicroVM module evaluation. | `{ }` |

## Your apps and desktop

These go in `hosts/<host>/home.nix`.


