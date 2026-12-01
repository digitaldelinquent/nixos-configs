# Shared login screen: SDDM on Wayland launching niri, themed with Catppuccin
# Macchiato and the repo's wallpaper. Imported by every host that runs the
# niri desktop (workstation and homelab).
{ pkgs, ... }:

{
    environment.systemPackages = [
        (pkgs.catppuccin-sddm.override {
            flavor = "macchiato";
            accent = "lavender";
            font = "Noto Sans";
            fontSize = "9";
            background = "${../../wallpapers/the_major.png}";
            loginBackground = true;
        })
    ];

    services.displayManager.sddm = {
        enable = true;
        theme = "catppuccin-macchiato-lavender";
        wayland = {
            enable = true;
            compositorCommand = "${pkgs.niri}/bin/niri --session";
        };
        extraPackages = with pkgs; [
            kdePackages.qtsvg
            kdePackages.qtmultimedia
            kdePackages.qtvirtualkeyboard
        ];
    };
}
