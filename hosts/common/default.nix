# Base system config shared by every host (workstation and homelab): boot
# loader, locale, shell, nix settings and the CLI packages both machines need.
# Host-specific bits (networking, users, services) stay in each host's default.nix.
{ pkgs, ... }:

{
    # Bootloader stuffies
    boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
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

    # Needed so zsh is a valid login shell (the dotfiles themselves come from Home Manager)
    programs.zsh.enable = true;

    # Disable root
    users.users.root.hashedPassword = "!";

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    # Enable flakes bc they cool
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    services = {
        # Tailscale VPN
        tailscale.enable = true;

        # Configure keymap in X11
        xserver.xkb = {
            layout = "us";
            variant = "";
        };
    };

    # System packages both hosts need. User-specific packages live in home/default.nix.
    environment.systemPackages = with pkgs; [
        btop # Hardware utilization viewer (better than htop)
        wget # Gets stuff
        unzip # Unzips stuff; Mason extracts zipped language servers (e.g. terraform-ls)
        gcc # C compiler; nvim-treesitter compiles parsers with `cc`
    ];
}
