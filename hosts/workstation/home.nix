{ ... }:

{
    imports = [ ../../home/home.nix ];

    home.username = "angel";
    home.homeDirectory = "/home/angel";

    # Laptop-only: the homelab is plugged into the wall and has no battery.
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

    # This value determines the Home Manager release that your
    # configuration is compatible with. This helps avoid breakage
    # when a new Home Manager release introduces backwards
    # incompatible changes.
    #
    # You can update Home Manager without changing this value. See
    # the Home Manager release notes for a list of state version
    # changes in each release.
    home.stateVersion = "23.11";
}
