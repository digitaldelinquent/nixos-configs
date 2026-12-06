# Restoring from backup (restic -> Backblaze B2)

The `restic` container backs up service data to an S3-compatible Backblaze B2
bucket every day at 03:30 (and once on startup). Repository, bucket keys and
password come from sops (`restic_repository`, `restic_aws_access_key_id`,
`restic_aws_secret_access_key`, `restic_password` in `homelab.yaml` in the private `sops-files` repo).

## What is and isn't backed up

Backed up (snapshot paths are the container-side paths under `/backup`):

| Snapshot path | Host path |
|---|---|
| `/backup/vaultw` | `/var/vaultwarden` |
| `/backup/paperless` | `/var/paperless` |
| `/backup/immich` | `/var/immich` |
| `/backup/pihole` | `/var/pihole` |
| `/backup/pihole-dnsmasq` | `/var/pihole-dnsmasq` |
| `/backup/uptime-kuma` | `/var/uptime-kuma` |
| `/backup/gotify` | `/var/gotify` |
| `/backup/files` | `/home/admin/files` |
| `/backup/syncthing` | `/var/syncthing` |

**Not** backed up:

- `/var/caddy` - certificates and the ACME account are re-issued automatically.
- `/var/copyparty` - copyparty's file index and thumbnails, rebuilt on startup.
- The two Podman cache volumes (Immich model cache, Paperless redis).
- The age private keys: your own admin key (`~/.config/sops/age/keys.txt`) and
  the homelab's SSH host key - see below. `homelab.yaml` itself is in the private `sops-files` repo.
- `/var/lib/tailscale` - re-authenticate the node instead.
- `/etc/nixos/hardware-configuration.nix` - regenerate with
  `nixos-generate-config`.
- There is no retention policy, so snapshots accumulate in the bucket.

## Before you need it

Restoring needs the restic password and the B2 keys, and those live in the
encrypted `homelab.yaml` (in the private `sops-files` repo). Reading it needs your **admin age key
(`~/.config/sops/age/keys.txt`), which must be kept somewhere that does not
depend on this machine or the workstation** (an off-box password manager, not
the Vaultwarden running here). The homelab's own SSH host key also decrypts the
file, but a replacement machine has a new one, so the admin key is what you
rely on. If the admin key is lost and the B2 credentials and restic password
are not recorded elsewhere, the bucket cannot be read.

## Disaster recovery

1. Install NixOS on the replacement machine. Add its age key to
   `sops-files/.sops.yaml` (`ssh <host> 'cat /etc/ssh/ssh_host_ed25519_key.pub' | ssh-to-age`), run
   `sops updatekeys homelab.yaml` in `sops-files`, push it, `nix flake update secrets`, and
   deploy this repo (see the [README](../README.md#homelab-nixos)). The services start with their secrets
   in place.
2. Stop the services so nothing writes while you restore:
   ```sh
   sudo systemctl stop caddy gotify gotify-database immich-server \
     immich-machine-learning immich-redis immich-database paperless-webserver \
     paperless-database paperless-redis pihole restic uptime-kuma vaultwarden it-tools \
     copyparty syncthing
   ```
3. Load the restic credentials into a root shell. The simplest way is to read
   them from the file sops-nix already decrypted on the host:
   ```sh
   sudo -i
   nix shell nixpkgs#restic
   set -a; . /run/secrets/rendered/restic.env; set +a
   ```
   If that file isn't there, decrypt them on the workstation with
   `sops -d homelab.yaml` (in `sops-files`) and export `AWS_ACCESS_KEY_ID`,
   `AWS_SECRET_ACCESS_KEY`, `RESTIC_REPOSITORY` and `RESTIC_PASSWORD` by hand.
4. Look at what's available and pick a snapshot:
   ```sh
   restic snapshots
   ```
5. Restore into a scratch directory. **Run as root** so file ownership is
   preserved (the Postgres directories need their original UIDs):
   ```sh
   restic restore <snapshot-id|latest> --target /restore
   ```
6. Move each directory into place:
   ```sh
   rsync -a /restore/backup/vaultw/          /var/vaultwarden/
   rsync -a /restore/backup/paperless/       /var/paperless/
   rsync -a /restore/backup/immich/          /var/immich/
   rsync -a /restore/backup/pihole/          /var/pihole/
   rsync -a /restore/backup/pihole-dnsmasq/  /var/pihole-dnsmasq/
   rsync -a /restore/backup/uptime-kuma/     /var/uptime-kuma/
   rsync -a /restore/backup/gotify/          /var/gotify/
   rsync -a /restore/backup/files/           /home/admin/files/
   rsync -a /restore/backup/syncthing/       /var/syncthing/
   ```
   Restore a single service by running only its `rsync` line (or add
   `--include` to the restic command).
7. Start the services again and check each one:
   ```sh
   sudo systemctl start caddy gotify immich-server paperless-webserver \
     pihole restic uptime-kuma vaultwarden it-tools copyparty syncthing
   sudo podman ps
   ```
   Watch the database containers' logs (`sudo podman logs <name>`) on the
   first start.

## Caveats

- **Databases are copied while running.** The Postgres directories (Immich,
  Paperless, Gotify) are file-level copies of a live database, so a snapshot is
  crash-consistent rather than clean. Postgres normally recovers from that by
  replaying its log on startup, but it is the weakest part of this setup.
  Paperless can export its data (`document_exporter`, writing into
  `/var/paperless/export`) and Immich can write database dumps; use those as a
  second line of defence if the data matters.
- **Gotify tokens.** Senders such as Uptime Kuma hold Gotify app tokens. Gotify
  and Uptime Kuma are both backed up so the tokens stay consistent; restoring
  only one of them breaks alerts without an obvious error.
- **Tailscale.** A new machine gets a new node identity and IP. The pihole unit
  binds specific addresses, so update the IPs in
  `systemd/pihole/pihole.container` if they change.

## Testing a restore

Restore into a scratch directory (steps 4-6 only) and look at the files, then:

```sh
restic check
rm -rf /restore
```

Do this occasionally; a backup that has never been restored is untested.
