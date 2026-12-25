# System side of the niri session shared by every host; the user side (niri,
# ghostty, quickshell, ...) is in home/default.nix and the login screen in ./sddm.nix.
{ pkgs, ... }:

{
    hardware = {
        graphics.enable = true;

        bluetooth = {
            enable = true;
            powerOnBoot = true;
        };
    };

    # Lets PipeWire use realtime scheduling, which avoids audio crackling under load.
    security.rtkit.enable = true;

    programs = {
        niri.enable = true;

        xwayland.enable = true;

        hyprlock.enable = true;
    };

    services = {
        pulseaudio.enable = false;

        # Audio, so the volume keybinds in the niri config work
        pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
        };

        # Battery level for the Quickshell bar
        upower.enable = true;
    };

    # Tools the niri config and helper scripts call
    environment.systemPackages = with pkgs; [
        niri # Scrollable-tiling Wayland compositor
        libnotify # notify-send, for notifications from scripts; Quickshell shows them
        xwayland-satellite # Xwayland integration for non-X compositors
        wl-clipboard # CLI clipboard tool for wayland
        brightnessctl # Screen brightness, for the niri brightness keys and the Quickshell bar
        wireplumber # PipeWire session manager (wpctl, used by the niri volume keys)
        playerctl # CLI tool to control media
        wiremix # TUI audio mixer (per-app volume, device selection)
    ];

    fonts.packages = with pkgs; [
        jetbrains-mono
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
    ];
}
