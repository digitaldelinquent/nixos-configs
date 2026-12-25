# System config for the workstation (darkarmy).

{ config, pkgs, ... }:

{
    imports = [
        ./hardware-configuration.nix
        ../common/default.nix
        ../common/desktop.nix
        ../common/sddm.nix
        ../common/webhid.nix
    ];

    networking = {
        hostName = "darkarmy";

        networkmanager.enable = true;

        nameservers = [ "100.90.140.7" "1.1.1.1" ];

        firewall = {
            enable = true;
            allowedTCPPorts = [
                22 # SSH
            ];
        };
    };

    programs.nix-ld.enable = true;

    users.users = {
        angel = {
           isNormalUser = true;
           description = "Roel Mendoza";
           extraGroups = [ "networkmanager" "wheel" "docker" ];
           packages = with pkgs; [];
           shell = pkgs.zsh;
        };
    };

    # Workstation-only system packages. Shared ones are in ../common/{default,desktop}.nix
    # and user-specific packages live in home/default.nix.
    environment.systemPackages = with pkgs; [
        zsh # Shell of choice

        # System utilities
        fwupd # Firmware update daemon
        pstree # Lists running processes in a tree format
        killall # An easier to use kill command
        man-db # Manual pages
        man-pages # Additional manual pages

        # Networking
        openssh # SSH client and server
        openvpn # Tooling for OpenVPN

        # Container and virtualization
        docker # OCI container runtime
    ];

    services = {
        fwupd.enable = true;

        # Minimal X11 configuration (for xwayland support); keymap is in ../common/default.nix
        xserver = {
            enable = true;
            videoDrivers = [ "amdgpu" ];
        };

        printing.enable = true;

        avahi = {
            enable = true;
            nssmdns4 = true;
            openFirewall = true;
        };

        fprintd.enable = true;
    };

    # Hyprlock reads the fingerprint from fprintd itself; the PAM module would
    # make its password prompt wait for the sensor first.
    security.pam.services.hyprlock.fprintAuth = false;

    # The first login (SDDM and TTYs, which share the login stack) needs the password,
    # which also unlocks the GNOME keyring; fingerprint stays for hyprlock, sudo and polkit.
    security.pam.services.login.fprintAuth = false;

    virtualisation.docker.enable = true;

    # Release this machine was installed with; it pins stateful data layouts, so
    # never bump it along with the nixpkgs channel.
    system.stateVersion = "24.11";
}
