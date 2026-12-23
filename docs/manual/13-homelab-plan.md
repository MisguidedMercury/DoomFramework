# Planning your homelab

A homelab is a machine at home that is always on and runs services for you: photos, films, passwords, backups, your own Git server. Morgott is meant for that. The next chapters build it step by step. Each step works on its own, so you can stop at any point and have something useful.

## The order

1. Install Morgott and reach it from your desktop (chapter 14).
2. Set up secrets (chapter 15).
3. Set up storage and **backups** (chapter 16).
4. Names, HTTPS, ad blocking and access from outside (chapter 17).
5. Services (chapter 18).
6. Monitoring (chapter 19).
7. Containers and virtual machines (chapter 20).
8. Upkeep (chapter 21).

Backups come before services on purpose. Later there is always something more fun to do, and then the disk fails.

## The hardware

You don't need a rack. A used office PC or a mini PC is a great first server. What to look for:

| Part | Good to start with | Why |
| --- | --- | --- |
| Processor | Intel, 8th generation or newer, or a recent AMD Ryzen | Intel's built-in graphics convert video for Jellyfin with little power |
| Memory | 16 GB, with room for 32 | Photo search and virtual machines want more |
| System disk | SSD or NVMe, 250 GB or more | Databases are slow on hard drives |
| Data disks | Two equal hard drives | One may fail without losing data |
| Network | Cable, 1 Gbit/s or more | Wi-Fi is not for servers |
| Power use | Below about 20 W when idle | It runs all year. 20 W is about 175 kWh a year |

Two more things that are worth their money: an external drive for backups, and a small UPS (a battery that keeps the server running for some minutes and lets it shut down cleanly).

For the data disks, choose drives with **CMR** recording, usually sold as NAS drives. Drives with SMR recording can be extremely slow when a mirror has to be rebuilt.

## Your network on paper

Write this down before you start. This book uses these example values. Replace them with yours everywhere:

| What | Example | How to find yours |
| --- | --- | --- |
| Your router | `192.168.1.1` | `ip route`, the address after "default via" |
| Your network | `192.168.1.0/24` | The same first three numbers, then `.0/24` |
| Morgott | `192.168.1.10` | Choose a free one outside the range your router gives out |
| Network card | `eno1` | `ip -br link`, on Morgott |
| Names | `home.arpa` | Reserved for home networks, so it never clashes with a real website |

## The most important rule

**Don't open ports on your router.** As soon as a service can be reached from the internet, strangers try to break in, all day. Chapter 17 uses Tailscale instead: your own devices reach the server from everywhere, and nobody else can even see it.
