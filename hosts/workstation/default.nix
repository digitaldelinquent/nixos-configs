# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
    # Include the results of the hardware scan.
    imports = [ ./hardware-configuration.nix ];

    # Bootloader stuffies
    boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
    };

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

        # Enable hardware acceleration
        graphics.enable = true;
    };


    # rtkit is optional but recommended
    security.rtkit.enable = true;

    # Set your time zone.
    time.timeZone = "America/Los_Angeles";

    i18n = {
        # Select internationalisation properties.
        defaultLocale = "en_US.UTF-8";

        extraLocaleSettings = {
            LC_ADDRESS = "en_US.UTF-8";
            LC_IDENTIFICATION = "en_US.UTF-8";
            LC_MEASUREMENT = "en_US.UTF-8";
            LC_MONETARY = "en_US.UTF-8";
            LC_NAME = "en_US.UTF-8";
            LC_NUMERIC = "en_US.UTF-8";
            LC_PAPER = "en_US.UTF-8";
            LC_TELEPHONE = "en_US.UTF-8";
            LC_TIME = "en_US.UTF-8";
        };
    };

    programs = {
        # Enable Niri
        niri.enable = true;

        # Enable zsh shell for use below
        zsh.enable = true;

        # Enable XWayland
        xwayland.enable = true;

        # Enable nix ld
        nix-ld.enable = true;
    };

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users = {
        angel = {
           isNormalUser = true;
           description = "Roel Mendoza";
           extraGroups = [ "networkmanager" "wheel" "docker" ];
           packages = with pkgs; [];
           shell = pkgs.zsh;
        };

        # Disable root
        root.hashedPassword = "!";
    };

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    # List packages installed in system profile.
    # User-specific packages live in home/default.nix instead.
    environment.systemPackages = with pkgs; [
        # Shell and compositor
        zsh # Shell of choice
        niri # Scrollable-tiling Wayland compositor

        # System utilities
        btop # Hardware utilization viewer (better than htop)
        fwupd # Firmware update daemon
        pstree # Lists running processes in a tree format
        killall # An easier to use kill command
        man-db # Manual pages
        man-pages # Additional manual pages
        wget # Gets stuff
        unzip # Unzips stuff
        wl-clipboard # CLI clipboard tool for wayland
        bluetui # Bluetooth TUI manager

        # Wayland/Window manager tools
        dunst # Notification daemon
        swaybg # Wallpaper setter for wayland
        swayidle # Idle management daemon for wayland
        swaylock # Screen locker for wayland
        xwayland-satellite # Xwayland integration for non-X compositors
        brightnessctl # CLI tool to configure brightness of the screen
        (catppuccin-sddm.override {
            flavor = "macchiato";
            accent = "lavender";
            font  = "Noto Sans";
            fontSize = "9";
            background = "${../../wallpapers/the_major.png}";
            loginBackground = true;
        })

        # Audio controls and plumbing
        wireplumber # Pipewire session manager
        playerctl # CLI tool to control media
        wiremix # System audio controls

        # Networking
        openssh # SSH client and server
        openvpn # Tooling for OpenVPN

        # Container and virtualization
        docker # OCI container runtime
    ];

    # Install fonts
    fonts.packages = with pkgs; [
        jetbrains-mono
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
    ];

    # Configure services
    services = {
        # Framework Firmware Service
        fwupd.enable = true;

        # Disable PulseAudio
        pulseaudio.enable = false;

        # Minimal X11 configuration (for xwayland support)
        xserver = {
            enable = true;
            videoDrivers = [ "amdgpu" ];

            xkb = {
                layout = "us";
                variant = "";
            };
        };

        # Display manager - sddm
        displayManager.sddm = {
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

        # Configure PipeWire
        pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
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

        # Tailscale VPN
        tailscale.enable = true;
    };

    # Virtualisation
    virtualisation.docker.enable = true;

    # Enable flakes bc they cool
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken.
    system.stateVersion = "24.11";
}
