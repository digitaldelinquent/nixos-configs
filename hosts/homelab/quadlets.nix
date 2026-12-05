# Podman + Quadlet. The services are plain Quadlet units in ./systemd, kept free of
# NixOS specifics so the tree works on any systemd + Podman distro (docs/HOMELAB.md).
{ pkgs, ... }:

{
  virtualisation.podman.enable = true;

  # Replaces watchtower: containers with AutoUpdate=registry get pulled and
  # restarted by podman's own daily timer. NixOS ignores [Install] sections,
  # so the timer has to be enabled explicitly.
  systemd.timers.podman-auto-update.wantedBy = [ "timers.target" ];
  virtualisation.docker.enable = false;

  environment.systemPackages = [
    pkgs.sops # edit/inspect homelab.yaml on the host if needed
    pkgs.age # age-keygen, key handling
  ];

  # Quadlet's generator reads /etc/containers/systemd, so the tree is linked there verbatim.
  environment.etc."containers/systemd".source = ./systemd;
}
