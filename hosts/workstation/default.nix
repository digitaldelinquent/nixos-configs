# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
    # Include the results of the hardware scan.
    imports = [
        ./hardware-configuration.nix
        ../common/default.nix
        ../common/desktop.nix
        ../common/sddm.nix
        ../common/webhid.nix
    ];

    # Configure netowrking
    networking = {
        hostName = "darkarmy"; # Define your hostname.

        networkmanager.enable = true;

        nameservers = [ "100.90.140.7" "1.1.1.1" ];

        # Firewall configuration
        firewall = {
            enable = true;
            allowedTCPPorts = [
                22 # SSH
            ];
        };
    };

    hardware = {
        # Enable bluetooth
        bluetooth = {
            enable = true; # enables support for Bluetooth
            powerOnBoot = true; # powers up the default Bluetooth controller on boot
        };
    };

    # Enable nix ld
    programs.nix-ld.enable = true;

    # Define a user account. Don't forget to set a password with ‘passwd’.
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
        bluetui # Bluetooth TUI manager

        # Networking
        openssh # SSH client and server
        openvpn # Tooling for OpenVPN

        # Container and virtualization
        docker # OCI container runtime
    ];

    # Configure services
    services = {
        # Framework Firmware Service
        fwupd.enable = true;

        # Minimal X11 configuration (for xwayland support); keymap is in ../common/default.nix
        xserver = {
            enable = true;
            videoDrivers = [ "amdgpu" ];
        };

        # Configure printing
        printing.enable = true;

        avahi = {
            enable = true;
            nssmdns4 = true;
            openFirewall = true;
        };

        # Enable fingerprint reader
        fprintd.enable = true;
    };

    # Virtualisation
    virtualisation.docker.enable = true;

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken.
    system.stateVersion = "24.11";
}
