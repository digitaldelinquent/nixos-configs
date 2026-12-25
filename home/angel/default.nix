{ ... }:

{
    imports = [ ../default.nix ];

    home.username = "angel";
    home.homeDirectory = "/home/angel";

    # Release this config was first deployed with; never bump it along with Home Manager.
    home.stateVersion = "23.11";
}
