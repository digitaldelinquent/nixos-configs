{ ... }:

{
    imports = [ ../default.nix ];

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

    # Release this config was first deployed with; never bump it along with Home Manager.
    home.stateVersion = "23.11";
}
