# CLAUDE.md

> **AI use level: W** on the 0RWX scale (AI collaboration; the human reviews and fixes the output). Keep changes reviewable and explain them; don't make sweeping unrequested changes. The README carries the same note.

Personal monorepo: a NixOS workstation config, shared dotfiles (NixOS + macOS), and a NixOS homelab running Podman Quadlet services. Owner/user: `angel`.

## Layout

```
flake.nix              # two outputs: nixosConfigurations.darkarmy (workstation) and .homelab
hosts/workstation/     # darkarmy: configuration.nix, hardware-configuration.nix, home.nix
hosts/homelab/         # separate host, see below (home.nix = Home Manager user for admin)
home/home.nix          # shared Home Manager module used by both hosts (shell, CLI, niri/GUI, dotfiles)
dots/                  # dotfiles shared by NixOS (via Home Manager) and macOS (via GNU stow)
  .config/{nvim,zsh,tmux,zellij,ghostty,niri,dunst,swaylock,starship.toml}
  .local/bin/*.sh      # helper scripts bound from niri (volume, brightness, media, launcher, sysinfo, notifications, low_battery)
wallpapers/            # referenced by absolute path ($HOME/.dotfiles/wallpapers/...) from niri/swaylock
Brewfile               # macOS/Homebrew CLI tooling
```

## Workstation (`darkarmy`)

- Niri (Wayland) + Ghostty (from the `ghostty` flake input, added in the flake module) + Zellij/tmux + Neovim (lazy.nvim, `dots/.config/nvim/lua/{config,plugins}`) + zsh (vi mode, XDG-style paths) + starship.
- Home Manager is used as a NixOS module (`useGlobalPkgs`, `useUserPackages`) on **both** hosts, which run the same shell, CLI and desktop setup. All shared config lives in `home/home.nix`; `hosts/<host>/home.nix` imports it and adds only per-host bits (username, `home.stateVersion`, and the workstation-only `low_battery` timer, since the homelab has no battery).
- Home Manager releases track nixpkgs: the workstation uses the `home-manager` input (unstable), the homelab uses `home-manager-homelab` (`release-25.11`). Bump them together with their nixpkgs.
- **Adding/removing a dotfile directory on NixOS requires an entry in the `home.file` block of `home/home.nix`**; files in `dots/` are symlinked from the nix store (read-only), so edit in the repo and rebuild rather than editing `~/.config/...`.
- On macOS the same `dots/` tree is symlinked with `stow -R --adopt dots`; `dots/.stow-local-ignore` excludes `.zprofile`. Keep configs portable between the two where feasible.
- Rebuild: `sudo nixos-rebuild switch --flake ~/.dotfiles#darkarmy` (README still mentions `--impure` for `/etc/nixos/hardware-configuration.nix`, but `hosts/workstation/hardware-configuration.nix` is now imported from the repo).
- Nix files use 4-space indentation in `flake.nix` and `hosts/workstation/`; `hosts/homelab/nix/quadlets.nix` uses 2 spaces. Match the file you're editing.

## Homelab (`hosts/homelab/`)

Single NixOS host (`homelab` flake output) pinned to **nixos-25.11** via the separate `nixpkgs-homelab` input, independent of the workstation's nixos-unstable. `pkgs-unstable` is passed via `specialArgs` solely to get a `secretspec` new enough for the `age://` provider.

- Services (Caddy, Pi-hole, Vaultwarden, Immich, Paperless-ngx, Gotify, Uptime Kuma, IT-Tools, Restic→Backblaze B2) are plain **Quadlet** files under `hosts/homelab/systemd/<service>/` (`.container`, `.network`, `.volume`, `.build`). Keep them free of NixOS-specific content: the tree is meant to be copyable to `/etc/containers/systemd` on any systemd+Podman distro. `hosts/homelab/nix/quadlets.nix` just links the tree there.
- **Each `*-env.service` must also be listed explicitly in the `systemd.units` list in `hosts/homelab/nix/quadlets.nix`** (Quadlet ignores plain `.service` files). When adding a new service that needs secrets, create `<svc>-env.service`, add it to that list, and have the `.container` use `Requires=`/`After=` on it plus `EnvironmentFile=/run/secretspec/<svc>.env`.
- Secrets: names/descriptions only in `hosts/homelab/secretspec.toml`; values live in an age store on the host (`/var/lib/secretspec/store.age` + `identity.txt`), never in the repo. `systemd/scripts/secretspec-render-env OUT_FILE [TARGET=SECRET | SECRET]...` renders them to tmpfs at boot. Never commit values or `.env` files (`.env` is gitignored). New secret → add to `secretspec.toml`, to the host store *before* deploying, and to the relevant `*-env.service` ExecStart.
- Networking: static IP `192.168.1.241/24` via NetworkManager profile; all containers share the `proxy` Podman network (`systemd/proxy.network`); Caddy terminates TLS with a wildcard cert via Cloudflare DNS (custom `caddy.build`). Firewall ports are in `hosts/homelab/nix/configuration.nix`.
- Auto-update: containers with `AutoUpdate=registry` are updated by `podman-auto-update.timer`. Caddy (local build) and digest-pinned Immich Postgres/Redis are intentionally excluded.
- Deploy is manual: `nixos-rebuild switch --flake .#homelab --target-host admin@<homelab> --sudo --ask-sudo-password` (or run locally on the host). Changed Quadlet units are **not** restarted automatically; `sudo systemctl restart <name>.service` afterwards. Be careful with network config changes over SSH.
- Backup/restore specifics are in `hosts/homelab/docs/RESTORE.md`; secrets workflow in `hosts/homelab/docs/SECRETS.md`. If you add a service with persistent data, update the restic mounts and the RESTORE.md table.
- Run `secretspec` commands from `hosts/homelab/`.

## Working conventions

- Validate Nix changes with `nix flake check` / `nixos-rebuild build --flake .#<host>` (build, not switch) before suggesting a switch. Don't run `switch`, deploy to the homelab, or `nix flake update` unless asked.
- Commits: one-line, lowercase, imperative messages that are still descriptive enough to understand the change (e.g. `add homelab config and hardware configs to flake`); git identity uses the GitHub noreply address. Commits made by Claude must end with a `Co-Authored-By: Claude <noreply@anthropic.com>` trailer so it's clear which commits were Claude's versus the user's own.
- Gitignored/local-only: `lazy-lock.json`, zsh history/compdump, tmux plugins, `.env`.

## Known issues

- On the homelab (nixos-25.11, devenv 1.11.1) the `devenv hook zsh` line in `dots/.config/zsh/.zshrc` prints `unrecognized subcommand 'hook'` at shell start; the hook needs devenv 2.x (the workstation has 2.4.0). Harmless. Fix by guarding the call or taking devenv from `pkgs-unstable` on the homelab.
