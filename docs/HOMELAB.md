# Homelab

A single-host homelab on NixOS. Services run as rootful
[Podman Quadlet](https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html)
units, secrets are managed with [sops-nix](https://github.com/Mic92/sops-nix), and the
host is deployed by hand from the `homelab` output of the flake in the repo root.

## Services

- Caddy: Reverse proxy for everything with an HTTP interface. Built locally
  with the Cloudflare DNS plugin for a wildcard certificate.
- Pi-hole: Ad-blocking and local DNS.
- Vaultwarden: Backup copy of a Bitwarden vault.
- Immich: Photo library.
- copyparty: Web file browser for `/home/admin/sync` (`copyparty.` subdomain).
- Syncthing: Receives the phone and workstation folders into `/home/admin/sync`.
- Gotify: Push notifications.
- Uptime Kuma: Application uptime monitoring.
- IT-Tools: Handy developer utilities.
- Restic: Daily backups of service data to a Backblaze B2 bucket.

Also configured on the host in
[`hosts/homelab/default.nix`](../hosts/homelab/default.nix):
Tailscale for remote access and the Mullvad VPN client.

Container images are kept up to date by Podman's own auto-update timer
(`AutoUpdate=registry` on each unit), not by a separate container. Caddy
(built locally) and the digest-pinned Immich Postgres and Redis images are
not auto-updated.

## Layout

Under `hosts/homelab/`:

```
default.nix                    # host config: networking, users
quadlets.nix                   # Podman and the Quadlet tree
desktop.nix                    # homelab-only desktop extras (firmware, Steam); the
                               # shared niri session and SDDM login are in ../common/
secrets.nix                    # sops-nix: secret names and per-container env templates
                               # (encrypted values are in the private sops-files repo)
hardware-configuration.nix     # this machine's hardware (regenerate on new hardware)
systemd/                       # the actual service definitions (portable, see below)
```

The files in [`hosts/homelab/systemd/`](../hosts/homelab/systemd/) are plain
Quadlet `.container`, `.network`, `.volume` and `.build` files, one directory
per service, with nothing NixOS-specific in them. The Nix side only enables
Podman and links that directory to `/etc/containers/systemd/`. On another
distro with Podman and systemd you can copy the same tree there, but you would
need to provide the rendered env files under `/run/secrets/rendered/` yourself
(they come from sops-nix here) and check the host-specific values, such as the
host IP in `pihole/pihole.container`.

## Secrets

Secrets are encrypted with sops (age keys) in a separate private repo, `sops-files`,
pulled in as a flake input, and decrypted by sops-nix at activation into root-only tmpfs
files that the containers read. See [`SECRETS.md`](SECRETS.md) for setup,
adding and rotating secrets.

## Files (copyparty + Syncthing)

`/home/admin/sync` holds `phone/` and `workstation/`, which Syncthing fills, and
`homelab/`, which is edited through copyparty. copyparty shows the two synced
folders read-only, because Syncthing would revert any change made on the receiving side.

Syncthing's folders are set up in its web UI (`syncthing.` subdomain), not in this repo:

- Set a GUI username and password first, since the UI is reachable through Caddy.
- The sync port only listens on the homelab's Tailscale IP. On every device, turn off
  Global Discovery, Relaying, NAT traversal and Local Discovery (Settings, Connections)
  and set each remote device's address to its tailnet one, e.g. `tcp://homelab:22000`.
- On the homelab, add each folder under `/sync/phone` or `/sync/workstation` as
  **Receive Only**, with **Staggered** file versioning. One-way sync still mirrors
  deletes, and versioning keeps the deleted copies in `.stversions/`.
- On the phone (Syncthing-Fork on Android, Möbius Sync on iOS) and the workstation,
  set the same folders to **Send Only**.

## Gaming

Games that should run at a resolution other than the desktop's, such as
stretched 4:3, go through gamescope (in Steam's environment via
`hosts/homelab/desktop.nix`). Without it, a game set to 1440x1080 on the
1920x1080 desktop can draw off-center with the cursor no longer lining up. The
game sees a 1440x1080 display and gamescope stretches it to the monitor. (niri
could switch the monitor to a custom 1440x1080 mode instead, but that changes
the whole desktop and leaves the stretching to the monitor.) Launch options for
stretched 4:3:

```
gamescope -w 1440 -h 1080 -W 1920 -H 1080 -r 144 -S stretch -f --force-grab-cursor -- %command%
```

`-r 144` matches the monitor's 144Hz mode set in the niri config.

In game, set 4:3, 1440x1080 and fullscreen.

## Backups

See [`RESTORE.md`](RESTORE.md) for what is and isn't backed up and how to
restore from the bucket.

## Deploying

The deploy commands are in the [README quickstart](../README.md#homelab-nixos).
The host's hardware config is in this repo, so the build is pure and needs no
`--impure`.

- **Containers don't restart on their own.** After a switch that changes a
  Quadlet unit, restart the affected service
  (`sudo systemctl restart <name>.service`) so it picks up the new definition.
- **Add new secrets first.** If a change needs a new secret, add it to the
  `homelab.yaml` (in `sops-files`) and `secrets.nix` before deploying, or the build
  fails. Every key listed in `secrets.nix` must exist in `homelab.yaml`.
- **Changing network config over SSH can cut you off.** Prefer
  `nixos-rebuild boot` plus a reboot, or keep console access handy.
- **New hardware:** regenerate `hosts/homelab/hardware-configuration.nix` with
  `nixos-generate-config --show-hardware-config` on the new machine and
  commit it.
