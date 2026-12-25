# CLAUDE.md

> **AI use level: W** on the 0RWX scale (AI collaboration; the human reviews and fixes the output). Keep changes reviewable and explain them; don't make sweeping unrequested changes. The README carries the same note.

Personal monorepo: a NixOS workstation config, shared dotfiles (NixOS + macOS), and a NixOS homelab running Podman Quadlet services. Owner/user: `angel`.

## Layout

```
flake.nix              # two outputs: nixosConfigurations.darkarmy (workstation) and .homelab
hosts/workstation/     # darkarmy: default.nix, hardware-configuration.nix
hosts/common/           # NixOS modules shared by both hosts (default.nix: base system, desktop.nix: niri/PipeWire/fonts, sddm.nix: themed login, webhid.nix: udev rules for VIA/Keychron)
hosts/homelab/         # separate host, see below (default.nix = host config, desktop.nix = homelab-only desktop extras: firmware, steam)
home/default.nix       # shared Home Manager module used by both hosts (shell, CLI, niri/GUI, dotfiles)
home/angel/            # Home Manager user config for angel on the workstation (imports ../default.nix)
home/admin/            # Home Manager user config for admin on the homelab (imports ../default.nix)
dots/                  # dotfiles shared by NixOS (via Home Manager) and macOS (via GNU stow)
  .config/{nvim,zsh,tmux,zellij,ghostty,niri,dunst,hypr,starship.toml}
  .local/bin/*.sh      # helper scripts bound from niri (volume, brightness, media, launcher, sysinfo, low_battery), plus zellij's clipboard-copy
wallpapers/            # deployed to ~/Pictures/wallpapers by Home Manager; niri/hyprlock read them from there
Brewfile               # macOS/Homebrew CLI tooling
README.md              # the only README: repo description, layout and quickstarts; everything else goes in docs/
docs/                  # HOMELAB.md (services, layout, deploy notes), SECRETS.md, RESTORE.md
```

## Workstation (`darkarmy`)

- Niri (Wayland) + Ghostty (from the `ghostty` flake input, added in the flake module) + Zellij/tmux + Neovim (lazy.nvim, `dots/.config/nvim/lua/{config,plugins}`) + zsh (vi mode, XDG-style paths) + starship.
- Home Manager is used as a NixOS module (`useGlobalPkgs`, `useUserPackages`) on **both** hosts, which run the same shell, CLI and desktop setup. All shared config lives in `home/default.nix`; each user imports it (`home/angel/default.nix` for `angel`, `home/admin/default.nix` for `admin`) and adds only per-user bits (username, `home.stateVersion`, and the workstation-only `low_battery` timer, since the homelab has no battery).
- Home Manager releases track nixpkgs; both hosts use the single `home-manager` input and the single `nixpkgs` (nixos-unstable) input.
- **Adding/removing a dotfile directory on NixOS requires an entry in the `home.file` block of `home/default.nix`**; files in `dots/` are symlinked from the nix store (read-only), so edit in the repo and rebuild rather than editing `~/.config/...`.
- On macOS the same `dots/` tree is symlinked with `stow -R --adopt dots` (zsh files: `.zshenv` only sets `ZDOTDIR`, `.profile` holds the shared environment, everything else is in `.config/zsh/`). Keep configs portable between the two where feasible.
- Rebuild: `sudo nixos-rebuild switch --flake ~/.dotfiles#darkarmy` (no `--impure`: `hosts/workstation/hardware-configuration.nix` is imported from the repo).
- Nix files use 4-space indentation in `flake.nix` and `hosts/workstation/`; `hosts/homelab/quadlets.nix` uses 2 spaces. Match the file you're editing.

## Homelab (`hosts/homelab/`)

Single NixOS host (`homelab` flake output) on the same nixos-unstable `nixpkgs` as the workstation, with the same niri desktop (system side shared via `hosts/common/desktop.nix` plus homelab extras in `hosts/homelab/desktop.nix`, user side from `home/default.nix`; the themed SDDM login is shared via `hosts/common/sddm.nix`). Keep `system.stateVersion` / `home.stateVersion` at `25.11`: those record the install release and must not be bumped with the channel.

- Services (Caddy, Pi-hole, Vaultwarden, Immich, copyparty, Syncthing, Gotify, Uptime Kuma, IT-Tools, Restic→Backblaze B2) are plain **Quadlet** files under `hosts/homelab/systemd/<service>/` (`.container`, `.network`, `.volume`, `.build`). Keep them free of NixOS-specific content: the tree is meant to be copyable to `/etc/containers/systemd` on any systemd+Podman distro. `hosts/homelab/quadlets.nix` just links the tree there.
- Secrets use **sops-nix** with the encrypted values in a **separate private repo** (`sops-files`: `homelab.yaml`, `.sops.yaml`, `secrets.example.yaml`), pulled in as the non-flake input `secrets` and passed to `hosts/homelab/` via `specialArgs`. Secret names and per-container env templates are in `hosts/homelab/secrets.nix`; `defaultSopsFile = "${secrets}/homelab.yaml"`. sops-nix renders each template to `/run/secrets/rendered/<name>.env` (tmpfs, at activation) and the `.container` files read it with `EnvironmentFile=`; renaming to container-expected variable names happens in the template. New secret → add the key to `secrets.example.yaml` and `sops.secrets`, reference it in a template, add the value with `sops homelab.yaml` in `sops-files`, push, then `nix flake update secrets` here. Test unpushed changes with `--override-input secrets path:$HOME/sops-files`. Never commit secret values, encrypted or not, to this public repo; see `docs/SECRETS.md`.
- Networking: static IP `192.168.1.241/24` via NetworkManager profile; all containers share the `proxy` Podman network (`systemd/proxy.network`); Caddy terminates TLS with a wildcard cert via Cloudflare DNS (custom `caddy.build`). Firewall ports are in `hosts/homelab/default.nix`.
- Auto-update: containers with `AutoUpdate=registry` are updated by `podman-auto-update.timer`. Caddy (local build) and digest-pinned Immich Postgres/Redis are intentionally excluded.
- Deploy is manual: `nixos-rebuild switch --flake .#homelab --target-host admin@<homelab> --sudo --ask-sudo-password` (or run locally on the host). Changed Quadlet units are **not** restarted automatically; `sudo systemctl restart <name>.service` afterwards. Be careful with network config changes over SSH.
- Backup/restore specifics are in `docs/RESTORE.md`; secrets workflow in `docs/SECRETS.md`; services, layout and deploy notes in `docs/HOMELAB.md`. If you add a service with persistent data, update the restic mounts and the RESTORE.md table.

## Working conventions

- Validate Nix changes with `nix flake check` / `nixos-rebuild build --flake .#<host>` (build, not switch) before suggesting a switch. Don't run `switch`, deploy to the homelab, or `nix flake update` unless asked.
- Commits: one-line, lowercase, imperative messages that are still descriptive enough to understand the change (e.g. `add homelab config and hardware configs to flake`); git identity uses the GitHub noreply address. Commits made by Claude must end with a `Co-Authored-By: Claude <noreply@anthropic.com>` trailer so it's clear which commits were Claude's versus the user's own.
- Gitignored/local-only: `lazy-lock.json`, zsh history/compdump, tmux plugins, `.env`.

## Ground rules

- Stay inside this repository. Reading the state of the host it configures (logs, `/sys`, `~/.local/share`, `~/.local/state`, running processes) to diagnose a problem is fine; editing or running anything outside the repo needs my ask. Other repos (e.g. `../sops-files`, `../dev/*`) are off-limits unless I ask.
- Don't read secrets: `.env` files, private keys, tokens, credentials or any other security keys. That includes the `sops-files` repo, the `secrets` flake input in the nix store, and the rendered `/run/secrets/` files on the homelab; work from `secrets.example.yaml` and `hosts/homelab/secrets.nix` for key names.

## Code style

Applies to every file in the repo: Nix modules, the shell scripts in `dots/.local/bin/`, the Neovim Lua config, the dotfile configs (zsh, tmux, zellij, niri, dunst, ...), the Quadlet units and the Brewfile.

- Only add an abstraction (a new module, helper function, `let` binding) when it is likely to be reused or keeps two hosts in sync. No abstraction for its own sake, such as a module imported by only one host that isn't useful anywhere else.
- Code should document itself. Prefer longer, descriptive names over comments; avoid large comment blocks (keep headers to 2-3 lines and put longer explanations in `docs/`). A short comment is still worth it for the non-obvious *why* (e.g. why a udev rules file is `70-*` rather than `extraRules`).
- No comments that restate the line below them (`# Enable SSH` over `openssh.enable = true;`). Short section labels in long lists and one-line descriptions of opaque package or option names are fine.
- Function/script comments describe intent (what it is for and when to use it), not a step-by-step walkthrough of how it works.
- No generated or copied boilerplate comments: NixOS installer headers, tool-generated default configs (e.g. zellij's), plugin README snippets, ASCII-art banners. `stateVersion` gets a one-line "don't bump it" note, not the stock paragraph.
- No commented-out code or alternatives; delete it, git history keeps it.
- Comments must stay accurate: fix or delete one that names the wrong tool, file or behaviour when you touch the code around it.
- No single-letter variable names, ever (shell variables, Lua locals, Nix lambda arguments like `p: ...`). Module import aliases may be short, but prefer a 2-3 letter alias that makes the module obvious over a single letter.
