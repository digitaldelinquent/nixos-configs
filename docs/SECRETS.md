# Secrets (sops-nix, private repo)

Secrets are encrypted with [sops](https://github.com/getsops/sops) using
[age](https://age-encryption.org) keys and decrypted on the host by
[sops-nix](https://github.com/Mic92/sops-nix). The encrypted values are **not
in this repo**. They live in a separate private repo, `sops-files`, which this
flake pulls in as the non-flake input `secrets` (see `flake.nix`). That repo
holds:

- `homelab.yaml`: the encrypted secret values.
- `.sops.yaml`: the age public keys allowed to decrypt it, plus the creation rules.
- `secrets.example.yaml`: a template listing every key name.

The names of every secret, and the per-container env templates, are declared
in [`secrets.nix`](../hosts/homelab/secrets.nix) and are safe to publish. `flake.lock` only
records which commit of `sops-files` is in use.

At activation (every `nixos-rebuild switch`, and at boot) sops-nix decrypts
the secrets with the homelab's SSH host key (`/etc/ssh/ssh_host_ed25519_key`)
and renders one env file per container into tmpfs, at
`/run/secrets/rendered/<name>.env` (root-only, gone on reboot). Each
Quadlet `.container` unit reads its file with
`EnvironmentFile=/run/secrets/rendered/<name>.env`. The templates in
`secrets.nix` are also where variables are renamed to what a container
expects (for example `POSTGRES_USER` from `gotify_db_username`) and where
Gotify's single database connection string is composed.

Two keys can decrypt `homelab.yaml` (set in `sops-files/.sops.yaml`):

- **admin**: your own age key, on the workstation
  (`~/.config/sops/age/keys.txt`), used to edit the file.
- **homelab**: the host's SSH host key converted to an age key, used by
  sops-nix at activation.

Nix fetches `sops-files` over SSH with your normal key, so the workstation
deploys fine. `nixos-rebuild --target-host` builds on the workstation, so the
homelab itself never needs access to the private repo.

## One-time setup

```sh
# Your own age key for editing (skip if you already have one). Back it up
# somewhere other than the homelab and workstation; the public key is printed.
mkdir -p ~/.config/sops/age
nix shell nixpkgs#age -c age-keygen -o ~/.config/sops/age/keys.txt

# The homelab's age public key, from its SSH host key (fetched over
# authenticated SSH, not an unauthenticated ssh-keyscan).
ssh admin@digitaldelinquency.xyz 'cat /etc/ssh/ssh_host_ed25519_key.pub' \
  | nix run nixpkgs#ssh-to-age
```

Put both public keys into `sops-files/.sops.yaml`, then create and fill the
file from the example, inside the `sops-files` clone:

```sh
cp secrets.example.yaml homelab.yaml
nix run nixpkgs#sops -- --encrypt --in-place homelab.yaml   # encrypt the empty template
nix run nixpkgs#sops -- homelab.yaml                        # opens $EDITOR; fill in every value
git add homelab.yaml .sops.yaml && git commit && git push
```

Then in this repo, pick up the new commit (the first time this also adds the
input to `flake.lock`):

```sh
nix flake update secrets
```

Every key in `secrets.example.yaml` must be present in `homelab.yaml`, or the
build fails. Deploy as described in the [README](../README.md#homelab-nixos).

## Testing a change before pushing it

Point the input at your local clone instead of GitHub:

```sh
nixos-rebuild build --flake .#homelab --override-input secrets path:$HOME/sops-files
```

Note that this reads the working tree of the clone, committed or not.

## Adding a new secret

1. Add the key to `secrets.example.yaml` (in `sops-files`) and to
   `sops.secrets` in `secrets.nix` (in this repo).
2. Add a line to the relevant template in `secrets.nix`, using the name the
   container expects on the left: `NAME=${ph.your_key}`.
3. Add the value in `sops-files`: `sops homelab.yaml`, then commit and push.
4. In this repo run `nix flake update secrets`, deploy, then restart the
   affected container(s): `sudo systemctl restart <name>.service`.

## Rotating a secret

Edit the value with `sops homelab.yaml` in `sops-files`, commit and push, run
`nix flake update secrets` here, deploy, then restart whichever containers
consume it. Containers don't restart on their own when a rendered file
changes.

## Rotating or adding keys

After changing the recipients in `sops-files/.sops.yaml`, re-encrypt with
`sops updatekeys homelab.yaml`. A replacement homelab gets a new SSH host key,
so add its age key and run `updatekeys` before deploying.

## Inspecting what's stored

`sops -d homelab.yaml` in `sops-files` prints every value (needs your admin
key). On the host, decrypted single values are in `/run/secrets/` and the
rendered env files in `/run/secrets/rendered/`, readable by root only.
