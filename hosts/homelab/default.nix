# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
    imports =
        [ # Include the results of the hardware scan.
            ./hardware-configuration.nix
            ./quadlets.nix
            ./secrets.nix
            ./desktop.nix
            ../common/sddm.nix
            ../common/webhid.nix
        ];

    # Bootloader Stuffies
    boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
    };

    # Configure netowrking
    networking = {
        hostName = "homelab"; # Define your hostname.

        # Enable networking
        networkmanager = {
            enable = true;

            # Don't let NetworkManager invent its own "Wired connection N" DHCP
            # profiles: they raced with (and beat) the static profile below.
            settings.main.no-auto-default = "*";

            # Static IPv4 address, gateway and DNS. The profile doesn't name an
            # interface, so it applies to whichever ethernet NIC the machine has
            # (this host has exactly one) and survives a hardware swap.
            ensureProfiles.profiles.lan = {
                connection = {
                    id = "lan";
                    type = "ethernet";
                    autoconnect = true;
                    # Win over any other profile that matches the NIC. With
                    # equal priority NetworkManager prefers whichever profile
                    # was used most recently, so a never-used one never wins.
                    autoconnect-priority = 100;
                };
                ipv4 = {
                    method = "manual";
                    address1 = "192.168.1.241/24,192.168.1.1"; # address/prefix,gateway
                    dns = "1.1.1.1;";
                };
            };
        };

        # Firewall configuration
        firewall = {
            enable = true;
            allowedTCPPorts = [ 
                22 # SSH
                80 # HTTP
                443 # HTTPS
                53 # DNS
                22000 # Syncthing
            ];
            allowedUDPPorts = [
                53 # DNS
                22000 # Syncthing
                21027 # Syncthing
            ];
        };
    };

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

    users.users = {
        # Define a user account. Don't forget to set a password with ‘passwd’.
        admin = {
            isNormalUser = true;
            description = "admin";
            extraGroups = [ "networkmanager" "wheel" ];
            shell = pkgs.zsh; # picks up the shared Home Manager zsh config
        };

        git = {
            isNormalUser = true;
            home = "/home/git";
            description = "git";
            extraGroups = [ "networkmanager" ];
            uid = 1000;
        };

        # Disable root
        root.hashedPassword = "!";
    };

    users.groups.git.gid = 1000;

    # Needed so zsh is a valid login shell (the dotfiles themselves come from Home Manager)
    programs.zsh.enable = true;

    # Home Manager's dconf.settings (dark mode, from the shared home/default.nix) needs
    # the dconf D-Bus service, or its activation fails on a headless box.
    programs.dconf.enable = true;

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    # List packages installed in system profile.
    environment.systemPackages = with pkgs; [
        btop
        vim
        wget
        unzip # Mason extracts zipped language servers (e.g. terraform-ls)
        gcc # C compiler; nvim-treesitter compiles parsers with `cc`
        git
    ];

    services = {
        # Configure keymap in X11
        xserver.xkb = {
            layout = "us";
            variant = "";
        };

        # List services that you want to enable:
        openssh = {
            # Enable SSH
            enable = true;

            # Require public key authentication for better security
            settings.PasswordAuthentication = false;
            settings.KbdInteractiveAuthentication = false;
            settings.PermitRootLogin = "no";
        };
        
        # Enable tailscale
        tailscale.enable = true;

        # Enable mullvad VPN
        mullvad-vpn.enable = true;
    };

    # Podman + Quadlet config lives in ./quadlets.nix

    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    # Lets `nixos-rebuild --target-host` copy unsigned build outputs from the
    # workstation. Trusted users are effectively root, but admin already has
    # sudo, and the SSH key is the real gate.
    nix.settings.trusted-users = [ "admin" ];

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken.
    system.stateVersion = "25.11";
}
