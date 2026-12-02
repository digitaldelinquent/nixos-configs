# Graphical session for the homelab: niri on Wayland, same as the workstation.
# The user-level config (niri, ghostty, dunst, ...) comes from home/default.nix;
# this module only provides what has to exist at the system level. The login
# screen (SDDM + theme) is shared with the workstation in ../common/sddm.nix.
{ pkgs, ... }:

{
    # GPU acceleration. The AMD integrated graphics use the in-kernel amdgpu
    # driver and Mesa, which load automatically; amdgpu needs the firmware
    # blobs from linux-firmware, hence the redistributable firmware below.
    hardware.graphics.enable = true;
    hardware.enableRedistributableFirmware = true;

    # rtkit is optional but recommended for PipeWire
    security.rtkit.enable = true;

    programs = {
        niri.enable = true;
        xwayland.enable = true;
        # Steam has to be enabled at the system level (not via Home Manager):
        # this also turns on 32-bit graphics drivers and controller udev rules.
        steam.enable = true;
    };

    services = {
        # Audio, so the volume keybinds in the niri config work
        pulseaudio.enable = false;
        pipewire = {
            enable = true;
            alsa.enable = true;
            pulse.enable = true;
        };
    };

    # Tools the niri config calls
    environment.systemPackages = with pkgs; [
        niri
        dunst # Notification daemon
        swaybg # Wallpaper setter
        swayidle # Idle management
        swaylock # Screen locker
        xwayland-satellite # Xwayland integration for niri
        wl-clipboard # CLI clipboard tool
        brightnessctl # Screen brightness (the keybinds call it)
        wireplumber # PipeWire session manager (wpctl, used by volume.sh)
        playerctl # Media key control
        wiremix # TUI audio mixer (per-app volume, device selection)
    ];

    fonts.packages = with pkgs; [
        jetbrains-mono
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
    ];
}
