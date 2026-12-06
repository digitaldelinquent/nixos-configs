# System config for the homelab server. Services are in ./quadlets.nix and ./systemd/.

{ config, pkgs, ... }:

{
    imports =
        [
            ./hardware-configuration.nix
            ./quadlets.nix
            ./secrets.nix
            ./desktop.nix
            ../common/default.nix
            ../common/desktop.nix
            ../common/sddm.nix
            ../common/webhid.nix
        ];

    networking = {
        hostName = "homelab";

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

        firewall = {
            enable = true;
            allowedTCPPorts = [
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

    users.users = {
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
    };

    users.groups.git.gid = 1000;

    # Home Manager's dconf.settings (dark mode, from the shared home/default.nix) needs
    # the dconf D-Bus service, or its activation fails on a headless box.
    programs.dconf.enable = true;

    # Homelab-only system packages; shared ones are in ../common/default.nix.
    environment.systemPackages = with pkgs; [
        vim
        git
    ];

    services = {
        # Kept for its host key, which sops-nix decrypts with; logins go through
        # Tailscale SSH, so sshd isn't reachable from the LAN.
        openssh = {
            enable = true;
            openFirewall = false;

            settings.PasswordAuthentication = false;
            settings.KbdInteractiveAuthentication = false;
            settings.PermitRootLogin = "no";
        };

        mullvad-vpn.enable = true;

        # Tailscale SSH: the tailnet policy's ssh rules decide who can log in, no keys.
        # OpenSSH above still serves the LAN as a fallback.
        tailscale.extraSetFlags = [ "--ssh" ];
    };


    # Lets `nixos-rebuild --target-host` copy unsigned build outputs from the
    # workstation. Trusted users are effectively root, but admin already has
    # sudo, and the SSH key is the real gate.
    nix.settings.trusted-users = [ "admin" ];

    # Release this machine was installed with; it pins stateful data layouts, so
    # never bump it along with the nixpkgs channel.
    system.stateVersion = "25.11";
}
