# Wires up Podman + Quadlet and secretspec. The actual service definitions
# live as plain Podman Quadlet unit files under ../systemd, not here - that
# directory is a self-contained tree that also works, unmodified, on any
# other systemd + Podman distro by copying it to /etc/containers/systemd.
{ pkgs, pkgs-unstable, ... }:

{
  virtualisation.podman.enable = true;

  # Replaces watchtower: containers with AutoUpdate=registry get pulled and
  # restarted by podman's own daily timer. NixOS ignores [Install] sections,
  # so the timer has to be enabled explicitly.
  systemd.timers.podman-auto-update.wantedBy = [ "timers.target" ];
  virtualisation.docker.enable = false;

  environment.systemPackages = [
    # nixos-25.11 ships secretspec 0.3.3, which has no age:// provider.
    pkgs-unstable.secretspec
    pkgs.age # age-keygen / manual re-encryption of the secretspec store
  ];

  # The whole tree is copied verbatim (symlinked via the nix store) into
  # /etc/containers/systemd, which is where Podman's Quadlet generator reads
  # from by default - so ../systemd is the same content you'd rsync to
  # /etc/containers/systemd on a non-NixOS box.
  environment.etc."containers/systemd".source = ../systemd;

  # The manifest is safe to publish (it only declares names/descriptions,
  # never values) - see ../secretspec.toml and docs/SECRETS.md.
  environment.etc."secretspec/secretspec.toml".source = ../secretspec.toml;

  # The age store + identity themselves are host-specific and NEVER checked
  # into this repo - provisioned once by hand per docs/SECRETS.md.
  systemd.tmpfiles.rules = [
    "d /var/lib/secretspec 0700 root root -"
  ];

  # Quadlet's generator only reads .container/.network/.volume/.build files
  # out of /etc/containers/systemd - the *-env.service oneshots (plain
  # systemd units that render secrets before their container starts) have to
  # be registered as real units instead. They're still sourced from the same
  # portable files under ../systemd; NixOS just needs to know about them.
  # No `wantedBy` is needed here - each *.container unit's `Requires=` on
  # its *-env.service pulls this in automatically when the container starts.
  systemd.units = builtins.listToAttrs (map
    (path: {
      name = builtins.baseNameOf path;
      value.text = builtins.readFile path;
    })
    [
      ../systemd/caddy/caddy-env.service
      ../systemd/gotify/gotify-env.service
      ../systemd/immich/immich-env.service
      ../systemd/paperless/paperless-env.service
      ../systemd/restic/restic-env.service
      ../systemd/vaultwarden/vaultwarden-env.service
    ]);
}
