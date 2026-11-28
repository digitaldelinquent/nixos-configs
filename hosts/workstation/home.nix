{ config, pkgs, ... }:

{
    # Home Manager needs a bit of information about you and the
    # paths it should manage.
    home.username = "angel";
    home.homeDirectory = "/home/angel";

    # Dotfiles from ../../dots directory (shared with macOS via stow)
    # Symlink individual config dirs to avoid polluting the git repo
    home.file = {
        ".profile".source = ../../dots/.profile;
        ".zprofile".source = ../../dots/.zprofile;
        ".config/zsh" = {
            source = ../../dots/.config/zsh;
            recursive = true;
        };
        ".config/starship.toml".source = ../../dots/.config/starship.toml;
        ".config/nvim" = {
            source = ../../dots/.config/nvim;
            recursive = true;
        };
        ".config/tmux" = {
            source = ../../dots/.config/tmux;
            recursive = true;
        };
        ".config/zellij" = {
            source = ../../dots/.config/zellij;
            recursive = true;
        };
        ".config/ghostty" = {
            source = ../../dots/.config/ghostty;
            recursive = true;
        };
        ".config/niri" = {
            source = ../../dots/.config/niri;
            recursive = true;
        };
        ".config/dunst" = {
            source = ../../dots/.config/dunst;
            recursive = true;
        };
        ".config/swaylock" = {
            source = ../../dots/.config/swaylock;
            recursive = true;
        };
        ".local/bin" = {
            source = ../../dots/.local/bin;
            recursive = true;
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

    systemd.user.services.low_battery = {
        Unit = {
            Description = "Battery Low Notification";
            After = [ "graphical-session.target" ];
        };
        Service = {
            Type = "oneshot";
            ExecStart = "%h/.local/bin/low_battery.sh";
        };
        Install = {
            WantedBy = [ "default.target" ];
        };
    };

    systemd.user.timers.low_battery = {
        Unit = {
            Description = "Check battery level every 30 seconds";
            Requires = [ "low_battery.service" ];
        };
        Timer = {
            OnBootSec = "1min";
            OnUnitActiveSec = "30sec";
            Unit = "low_battery.service";
        };
        Install = {
            WantedBy = [ "timers.target" ];
        };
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

        # Theme and appearance
        lxappearance # GTK theme switcher
        qt6Packages.qt6ct # QT6 configuration tool
        gnome-themes-extra # Additional GTK themes

        # DBMS
        pgcli # PostgreSQL CLI
        duckdb # Large dataset processing
    ];

    programs = {
        # Editor of choice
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
    };

    # FORCE DARK MODE
    ## Force modern GTK4/Libadwaita apps to prefer dark mode
    dconf.settings = {
        "org/gnome/desktop/interface" = {
            color-scheme = "prefer-dark";
        };
    };

    ## Force traditional GTK3 apps to use a dark theme
    gtk = {
        enable = true;
        theme = {
            name = "Adwaita-dark";
            package = pkgs.gnome-themes-extra;
        };
        gtk4.theme = null; 
    };

    ## Force Qt apps (KDE, VLC, etc.) to mirror the dark GTK settings
    qt = {
        enable = true;
        platformTheme.name = "gtk3";
        style.name = "adwaita-dark";
    };

    # This value determines the Home Manager release that your
    # configuration is compatible with. This helps avoid breakage
    # when a new Home Manager release introduces backwards
    # incompatible changes.
    #
    # You can update Home Manager without changing this value. See
    # the Home Manager release notes for a list of state version
    # changes in each release.
    home.stateVersion = "23.11";

    # Let Home Manager install and manage itself.
    programs.home-manager.enable = true;
}
