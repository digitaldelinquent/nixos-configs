> **AI use level: W** on the [0RWX scale](https://www.youtube.com/watch?v=E6-1u_savRs).
> AI collaborated on this repo, and I review and fix what it produces.

# Nixos Configs

My personal monorepo: the NixOS config for my workstation (`darkarmy`), the
NixOS config for my homelab, and the dotfiles both of them share with my Mac.

- **Workstation:** a laptop running niri (Wayland), Ghostty, Zellij/tmux,
  Neovim and zsh.
- **Homelab:** a single NixOS server running self-hosted services (Caddy,
  Pi-hole, Vaultwarden, Immich, copyparty, Syncthing, ...) as Podman Quadlet units,
  with the same niri desktop as the workstation. See
  [`docs/HOMELAB.md`](docs/HOMELAB.md).
- **Dotfiles:** everything under `dots/`, linked into place by Home Manager on
  NixOS and by GNU stow on macOS.

## Layout

```
flake.nix            # two outputs: nixosConfigurations.darkarmy and .homelab
hosts/workstation/   # workstation system config
hosts/homelab/       # homelab system config and its Quadlet services
hosts/common/        # system config shared by both hosts
home/                # Home Manager config (shared module plus one dir per user)
dots/                # dotfiles shared by NixOS and macOS
wallpapers/          # deployed to ~/Pictures/wallpapers
Brewfile             # macOS/Homebrew CLI tooling
docs/                # guides: homelab, secrets, backups and restore
```

## Quickstart

### Workstation (NixOS)

On a fresh NixOS install, flakes are not enabled and git may be missing.

1. Get git with flakes enabled for this shell:

   ```sh
   nix-shell -p git --extra-experimental-features 'nix-command flakes'
   ```

2. Clone this repo:

   ```sh
   git clone <repo-url> ~/.dotfiles
   ```

3. Switch to the workstation config. Once this finishes, flakes and git are
   available permanently:

   ```sh
   sudo nixos-rebuild switch --flake ~/.dotfiles#darkarmy
   ```

After that, pull and rerun the same `nixos-rebuild switch` command to apply changes.

On new hardware, first regenerate `hosts/workstation/hardware-configuration.nix`
with `nixos-generate-config --show-hardware-config` and commit it.

### Homelab (NixOS)

The first time, set up the encrypted secrets as described in
[`docs/SECRETS.md`](docs/SECRETS.md); the build fails without them.

Then, from a checkout of this repo, deploy over SSH:

```sh
nixos-rebuild switch --flake .#homelab \
  --target-host admin@<homelab> --sudo --ask-sudo-password
```

or run `sudo nixos-rebuild switch --flake .#homelab` on the homelab itself.
Read the deploy notes in [`docs/HOMELAB.md`](docs/HOMELAB.md#deploying)
before your first deploy: changed containers don't restart on their own.

### macOS

1. Install the CLI tools listed in the `Brewfile`:

   ```sh
   brew bundle install
   ```

2. Symlink the dotfiles into your home directory:

   ```sh
   stow -R --adopt dots
   ```

## Docs

- [`docs/HOMELAB.md`](docs/HOMELAB.md): homelab services, layout and deploy notes.
- [`docs/SECRETS.md`](docs/SECRETS.md): setting up, adding and rotating secrets.
- [`docs/RESTORE.md`](docs/RESTORE.md): what is backed up and how to restore it.
