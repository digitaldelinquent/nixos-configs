# Home Manager profile for the homelab's admin user: the same shared
# environment as the workstation (home/default.nix).
{ ... }:

{
    imports = [ ../default.nix ];

    home.username = "admin";
    home.homeDirectory = "/home/admin";

    home.stateVersion = "25.11";
}
