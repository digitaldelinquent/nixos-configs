# System side of the niri session shared by every host; the user side (niri,
# ghostty, dunst, ...) is in home/default.nix and the login screen in ./sddm.nix.
{ pkgs, ... }:

{
    hardware.graphics.enable = true;

    # Lets PipeWire use realtime scheduling, which avoids audio crackling under load.
    security.rtkit.enable = true;

    programs = {
        niri.enable = true;

        xwayland.enable = true;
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
    };

    # Tools the niri config and helper scripts call
    environment.systemPackages = with pkgs; [
        niri # Scrollable-tiling Wayland compositor
        dunst # Notification daemon
        swaybg # Wallpaper setter for wayland
        swayidle # Idle management daemon for wayland
        swaylock # Screen locker for wayland
        xwayland-satellite # Xwayland integration for non-X compositors
        wl-clipboard # CLI clipboard tool for wayland
        brightnessctl # CLI tool to configure brightness of the screen
        wireplumber # PipeWire session manager (wpctl, used by volume.sh)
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
