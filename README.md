> **AI use level: W** on the [0RWX scale](https://www.youtube.com/watch?v=E6-1u_savRs).
> AI collaborated on this repo, and I review and fix what it produces.

# Nixos Configs

## First-time setup

On a fresh NixOS install, flakes are not enabled by default and git may not be available.

1. Enable flakes temporarily for this session and install git:

   ```sh
   nix-shell -p git --extra-experimental-features 'nix-command flakes'
   ```

2. Clone this repo to your home directory:

   ```sh
   git clone <repo-url> <target_dir>
   ```

3. Run `nixos-rebuild switch` with the flake, passing `--impure` because the config imports
   `/etc/nixos/hardware-configuration.nix` from outside the flake:

   ```sh
   sudo nixos-rebuild switch --flake <target_dir>#darkarmy --impure
   ```

   Once the rebuild completes, flakes will be permanently enabled via the NixOS configuration and
   git will be available in your environment going forward.

## Subsequent rebuilds

1. Clone this repo to your home directory.

2. Run `nixos-rebuild switch` with the flake, passing `--impure` because the config imports
   `/etc/nixos/hardware-configuration.nix` from outside the flake:

   ```sh
   sudo nixos-rebuild switch --flake ~/.dotfiles#darkarmy --impure
   ```

# MacOS

1. Install all cli-based packages by running `brew bundle install` to re-install all the 
   packages listed in the brewfile

2. Next run `stow -R --adopt dots` to symlink all config files to your home directory.
