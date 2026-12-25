# Home Manager config shared by every user on every host; per-user bits (username,
# stateVersion, the laptop battery timer) live in home/<user>/default.nix.
{ config, lib, pkgs, ... }:

{
    # Dotfiles from ../dots (shared with macOS via stow), linked per directory so
    # other apps' files in ~/.config never end up in the repo.
    home.file = {
        ".profile".source = ../dots/.profile;
        ".zshenv".source = ../dots/.zshenv;
        ".config/zsh" = {
            source = ../dots/.config/zsh;
            recursive = true;
        };
        ".config/starship.toml".source = ../dots/.config/starship.toml;
        ".config/nvim" = {
            source = ../dots/.config/nvim;
            recursive = true;
        };
        ".config/tmux" = {
            source = ../dots/.config/tmux;
            recursive = true;
        };
        ".config/zellij" = {
            source = ../dots/.config/zellij;
            recursive = true;
        };
        ".config/ghostty" = {
            source = ../dots/.config/ghostty;
            recursive = true;
        };
        ".config/niri" = {
            source = ../dots/.config/niri;
            recursive = true;
        };
        ".config/dunst" = {
            source = ../dots/.config/dunst;
            recursive = true;
        };
        ".config/quickshell" = {
            source = ../dots/.config/quickshell;
            recursive = true;
        };
        ".config/hypr" = {
            source = ../dots/.config/hypr;
            recursive = true;
        };
        # Wallpapers live in the repo; the niri/hyprlock configs read them from here
        "Pictures/wallpapers" = {
            source = ../wallpapers;
            recursive = true;
        };
        ".local/bin" = {
            source = ../dots/.local/bin;
            recursive = true;
        };
    };

    services.hyprpolkitagent.enable = true;

    # Dunst reads the repo dunstrc linked to ~/.config/dunst above. Without the empty
    # settings, the module writes its own dunstrc (just an icon_path) over it.
    services.dunst = {
        enable = true;
        settings = lib.mkForce { };
    };

    services.hyprpaper = {
        enable = true;
        settings.wallpaper = [
            {
                monitor = "";
                path = "${config.home.homeDirectory}/Pictures/wallpapers/nagato.png";
                fit_mode = "cover";
            }
        ];
    };

    services.hypridle = {
        enable = true;
        settings = {
            general = {
                lock_cmd = "${pkgs.procps}/bin/pidof hyprlock || ${pkgs.hyprlock}/bin/hyprlock";
                before_sleep_cmd = "${pkgs.systemd}/bin/loginctl lock-session";
                # dunst leaves a stale window behind after suspend; a restart clears it
                after_sleep_cmd = "${pkgs.niri}/bin/niri msg action power-on-monitors; ${pkgs.systemd}/bin/systemctl --user restart dunst.service";
            };
            listener = [
                {
                    timeout = 300;
                    on-timeout = "${pkgs.systemd}/bin/loginctl lock-session";
                }
                {
                    timeout = 600;
                    on-timeout = "${pkgs.niri}/bin/niri msg action power-off-monitors";
                    on-resume = "${pkgs.niri}/bin/niri msg action power-on-monitors";
                }
            ];
        };
    };

    services.wlsunset = {
        enable = true;
        temperature = {
            day = 6500;
            night = 3600;
        };
        sunrise = "6:00-7:45";
        sunset = "18:35-20:15";
    };

    home.packages = with pkgs; [
        # Terminal utilities
        ghostty # Terminal of choice
        starship # Prompt
        tmux # Terminal multiplexer!
        zellij # Yet another terminal multiplexer!
        zoxide # Better cd command
        eza # Used to be exa... this is an ls alternative
        bat # Pretty cat alternative
        fzf # Cool fuzzy finding tool!
        fastfetch # Something cool to put in your shell rc
        fetch # Animated 3D fetch, spins the distro logo
        prettyping # Pretty ping alternative
        cmatrix # Terminal screensaver kinda

        # Development tools
        devenv # To install dev tools per project
        claude-code # I like writing slop
        opencode # I like using open source models to write slop
        lazygit # A better git experience
        tree-sitter # Tree-sitter CLI for neovim
        jq # JSON processor

        # Multi-Media Viewers
        mpv # CLI video viewer
        mupdf # CLI pdf viewer
        glow # CLI md viewer
        feh # CLI image viewer

        # Networking
        bind # Provides dig and other DNS utilities (dnsutils)
        remmina # RDP tool

        # GUI applications
        brave # wow does firefox still have issues on linux... ironically
        localsend # Share files across devices
        nemo # File manager
        quickshell # QML desktop shell: the top-right bar and the app launcher

        # Theme and appearance
        gnome-themes-extra # Additional GTK themes

        # DBMS
        pgcli # PostgreSQL CLI
        duckdb # Large dataset processing
    ];

    programs = {
        neovim = {
            enable = true;
            withPython3 = true;
            withRuby = true;
            withNodeJs = true; # Some stuff relies on this awful thing (some neovim plugins)
            extraPackages = with pkgs; [
                luarocks # Lua package manager
            ];
        };
        git = {
            enable = true;
            settings.user.email = "185047221+digitaldelinquent@users.noreply.github.com";
            settings.user.name = "digitaldelinquent";
        };

        home-manager.enable = true;
    };

    # Force modern GTK4/Libadwaita apps to prefer dark mode
    dconf.settings = {
        "org/gnome/desktop/interface" = {
            color-scheme = "prefer-dark";
        };
    };

    # Force traditional GTK3 apps to use a dark theme
    gtk = {
        enable = true;
        theme = {
            name = "Adwaita-dark";
            package = pkgs.gnome-themes-extra;
        };
        gtk4.theme = null;
    };

    # Force Qt apps (KDE, VLC, etc.) to mirror the dark GTK settings
    qt = {
        enable = true;
        platformTheme.name = "gtk3";
        style.name = "adwaita-dark";
    };
}
