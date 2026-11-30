# Wires up Podman + Quadlet. The actual service definitions live as plain
# Podman Quadlet unit files under ./systemd, not here - that directory is a
# self-contained tree that also works, unmodified, on any other systemd +
# Podman distro by copying it to /etc/containers/systemd. Secrets are
# provided by ./secrets.nix (sops-nix), which renders the env files the
# containers read from /run/secrets/rendered/.
{ pkgs, ... }:

{
  virtualisation.podman.enable = true;

  # Replaces watchtower: containers with AutoUpdate=registry get pulled and
  # restarted by podman's own daily timer. NixOS ignores [Install] sections,
  # so the timer has to be enabled explicitly.
  systemd.timers.podman-auto-update.wantedBy = [ "timers.target" ];
  virtualisation.docker.enable = false;

  environment.systemPackages = [
    pkgs.sops # edit/inspect secrets.yaml on the host if needed
    pkgs.age # age-keygen, key handling
  ];

  # The whole tree is copied verbatim (symlinked via the nix store) into
  # /etc/containers/systemd, which is where Podman's Quadlet generator reads
  # from by default - so ./systemd is the same content you'd rsync to
  # /etc/containers/systemd on a non-NixOS box.
  environment.etc."containers/systemd".source = ./systemd;
}
