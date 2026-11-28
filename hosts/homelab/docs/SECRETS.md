# Secrets (secretspec)

Secrets are no longer a `.env` file loaded by `docker compose`. They're
declared (names + descriptions only, no values) in
[`secretspec.toml`](../secretspec.toml), which is safe to
commit, and the actual values live in a single **age-encrypted file** on the
homelab host at `/var/lib/secretspec/store.age`, decrypted with an identity
key at `/var/lib/secretspec/identity.txt`. Neither of those two files is ever
committed to this repo.

At boot, a small `*-env.service` oneshot unit per service (e.g.
`gotify-env.service`) decrypts just the secrets that service needs and writes
them to a root-only file under `/run/secretspec/` (tmpfs - gone on reboot).
The matching `.container` Quadlet unit picks them up via
`EnvironmentFile=/run/secretspec/<service>.env` and depends on that oneshot
via `Requires=`/`After=`, so a container can't start with stale or missing
secrets.

This is a **local** provider on purpose - no cloud account, no network
dependency to start a container. If you later want a real secrets manager
(1Password, Vault, Bitwarden Secrets Manager, etc.), secretspec supports
those providers too (`onepassword://`, `vault://`, `bws://`, ...) - you'd
change `SECRETSPEC_PROVIDER` in each `*-env.service` unit and re-run
`secretspec import` to move the values over. The manifest
(`secretspec.toml`) doesn't change.

## One-time host setup

Run these on the actual homelab machine (not this workstation) after
`nixos-rebuild switch` has installed `secretspec` and `age`:

```sh
# 1. Generate the age identity that decrypts the store. Keep this file
#    backed up somewhere other than the homelab itself - if you lose it,
#    every secret is unrecoverable.
sudo install -d -m 0700 /var/lib/secretspec
sudo age-keygen -o /var/lib/secretspec/identity.txt
sudo chmod 0600 /var/lib/secretspec/identity.txt

# 2. Point secretspec at the deployed manifest + provider for the rest of
#    this session.
export SECRETSPEC_FILE=/etc/secretspec/secretspec.toml
export SECRETSPEC_PROVIDER='age:///var/lib/secretspec/store.age?identity=/var/lib/secretspec/identity.txt'

# 3. Interactively set every secret the manifest declares (prompts for
#    each one, hidden input). Needs root so it can create store.age.
sudo -E secretspec check
```

`secretspec check` walks every `required = true` entry in
`secretspec.toml` and prompts for anything missing - that's every
value that used to live in the old root `.env`:

- `CLOUDFLARE_API_TOKEN`
- `GOTIFY_DB_DATABASE_NAME`, `GOTIFY_DB_USERNAME`, `GOTIFY_DB_PASSWORD`, `GOTIFY_ADMIN_USER`, `GOTIFY_ADMIN_PASSWORD`
- `IMMICH_DB_DATABASE_NAME`, `IMMICH_DB_USERNAME`, `IMMICH_DB_PASSWORD`
- `PAPERLESS_DB_DATABASE_NAME`, `PAPERLESS_DB_USERNAME`, `PAPERLESS_DB_PASSWORD`, `PAPERLESS_SECRET_KEY`
- `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `RESTIC_REPOSITORY`, `RESTIC_PASSWORD`
- `VAULTW_ADMIN_TOKEN`

If you're migrating values out of the old `.env` rather than typing them
fresh, `secretspec set NAME` also accepts the value as a second argument
(`secretspec set NAME 'value'`) - handy for a one-off migration script, just
don't leave it in your shell history.

Once `secretspec check` reports everything present, start the services:

```sh
sudo systemctl daemon-reload
sudo systemctl start proxy-network.service
sudo systemctl start caddy.service gotify.service immich-server.service \
    paperless-webserver.service pihole.service restic.service \
    uptime-kuma.service vaultwarden.service watchtower.service it-tools.service
```

(Quadlet-generated units are picked up automatically after
`daemon-reload`; the `Requires=` chains bring up databases, redis, and the
`*-env.service` renderers on their own.)

## Adding a new secret

1. Add it to `secretspec.toml` under `[profiles.default]`.
2. Add its name to the relevant `*-env.service`'s `ExecStart=` line (use
   `TARGET_VAR=SECRET_NAME` if the container expects a different env var
   name than the one declared in the manifest - see `gotify-env.service`
   for an example).
3. On the host: `sudo -E secretspec set THE_NEW_NAME`.
4. `sudo systemctl restart <service>-env.service <service>.service`.

## Rotating a secret

`sudo -E secretspec set NAME` overwrites the value in `store.age`, then
restart whichever `*-env.service` + `.container` units consume it.

## Inspecting what's stored

`secretspec` never prints values by accident - `secretspec check` and
`secretspec check --explain` only show which names resolve and from where,
not the values themselves. Use `secretspec get NAME` to print one value
when you actually need it.
