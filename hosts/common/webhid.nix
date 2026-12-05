# Lets VIA (Rainy75) and Keychron Launcher reach the devices over WebHID, since
# hidraw nodes are root-only by default. Shipped as a 70-* file because uaccess is
# applied in 73-seat-late.rules; services.udev.extraRules (99-local.rules) is too late.
{ pkgs, ... }:

{
    services.udev.packages = [
        (pkgs.writeTextFile {
            name = "webhid-udev-rules";
            destination = "/etc/udev/rules.d/70-webhid.rules";
            text = ''
                # Keychron (mouse and its Ultra-Link 8K receiver)
                KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", TAG+="uaccess"
                # Wobkey Rainy75 (Telink chip, wired and via its 2.4GHz receiver)
                KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="320f", TAG+="uaccess"
            '';
        })
    ];
}
