# Homelab

A single-host homelab on NixOS. Services run as rootful
[Podman Quadlet](https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html)
units, secrets are managed with [secretspec](https://secretspec.dev), and the
host is deployed by hand from the `homelab` output of the flake in the repo
root (this directory lives inside my dotfiles monorepo).

## Services

- Caddy: Reverse proxy for everything with an HTTP interface. Built locally
  with the Cloudflare DNS plugin for a wildcard certificate.
- Pi-hole: Ad-blocking and local DNS.
- Vaultwarden: Backup copy of a Bitwarden vault.
- Immich: Photo library.
- Paperless-ngx: Document management.
- Gotify: Push notifications.
- Uptime Kuma: Application uptime monitoring.
- IT-Tools: Handy developer utilities.
- Restic: Daily backups of service data to a Backblaze B2 bucket.

Also configured on the host in [`nix/configuration.nix`](nix/configuration.nix):
Tailscale for remote access and the Mullvad VPN client.

Container images are kept up to date by Podman's own auto-update timer
(`AutoUpdate=registry` on each unit), not by a separate container. Caddy
(built locally) and the digest-pinned Immich Postgres and Redis images are
not auto-updated.

## Layout

```
../../flake.nix                 # repo root flake; the "homelab" output lives here
nix/configuration.nix          # host config: networking, users
nix/quadlets.nix               # Podman, Quadlet tree, secretspec, env services
nix/hardware-configuration.nix # this machine's hardware (regenerate on new hardware)
systemd/                       # the actual service definitions (portable, see below)
secretspec.toml                # declares secret names only, never values
docs/                          # setup and recovery guides
```

Run `secretspec` commands from this directory, so it finds `secretspec.toml`.

The files in [`systemd/`](systemd/) are plain Quadlet `.container`,
`.network`, `.volume` and `.build` files (plus small `*-env.service` helper
units), one directory per service, with nothing NixOS-specific in them. The
Nix side only enables Podman and links that directory to
`/etc/containers/systemd/`. On another distro with Podman and systemd you can
copy the same tree there. You would also need to copy the `*-env.service`
files to `/etc/systemd/system/`, because Quadlet ignores plain `.service`
files, and check the host-specific values (see Notes).

## Secrets

Secrets live in an age-encrypted file on the host
(`/var/lib/secretspec/store.age`), decrypted at boot into root-only tmpfs
files that the containers read. Nothing secret is in this repo. See
[`docs/SECRETS.md`](docs/SECRETS.md) for setup, adding and rotating secrets.

## Backups

See [`docs/RESTORE.md`](docs/RESTORE.md) for what is and isn't backed up and
how to restore from the bucket.

## Deploying

Deploys are manual. The host's hardware config is in this repo
(`nix/hardware-configuration.nix`), so the build is pure and needs no
`--impure`. From a checkout of the repo root, either deploy over SSH:

```sh
nixos-rebuild switch --flake .#homelab \
  --target-host admin@<homelab> --sudo --ask-sudo-password
```

or run `sudo nixos-rebuild switch --flake .#homelab` on the homelab itself.

Then follow [`docs/SECRETS.md`](docs/SECRETS.md) to create the secretspec
identity and load your secrets. Containers whose secrets don't exist yet will
fail to start until you do.

- **Containers don't restart on their own.** After a switch that changes a
  Quadlet unit, restart the affected service
  (`sudo systemctl restart <name>.service`) so it picks up the new definition.
- **Add new secrets first.** If a change needs a new secret, add it to the
  host's store before deploying, or that service's env unit fails and its
  container stays down.
- **Changing network config over SSH can cut you off.** Prefer
  `nixos-rebuild boot` plus a reboot, or keep console access handy.
- **New hardware:** regenerate `nix/hardware-configuration.nix` with
  `nixos-generate-config --show-hardware-config` on the new machine and
  commit it.
