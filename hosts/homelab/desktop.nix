# Homelab-only additions to the shared graphical session. niri, PipeWire,
# the Wayland tools and fonts come from ../common/desktop.nix and the login
# screen from ../common/sddm.nix.
{ pkgs, ... }:

{
    # The AMD integrated graphics use the in-kernel amdgpu driver and Mesa,
    # which load automatically; amdgpu needs the firmware blobs from
    # linux-firmware, hence the redistributable firmware.
    hardware.enableRedistributableFirmware = true;

    # Steam has to be enabled at the system level (not via Home Manager):
    # this also turns on 32-bit graphics drivers and controller udev rules.
    programs.steam = {
        enable = true;
        # Valve's game compositor, for a game launch option: it runs a game at its own
        # resolution, such as stretched 4:3, without changing the desktop's (see docs/HOMELAB.md).
        extraPackages = [ pkgs.gamescope ];
    };
}
