{
    description = "NixOS Workstation and Homelab Config";
    inputs = {
        nixpkgs.url = "nixpkgs/nixos-unstable";
        # The homelab runs a stable release, independent of the workstation.
        # Locked to the revision the homelab runs today (see flake.lock).
        nixpkgs-homelab.url = "nixpkgs/nixos-25.11";

        # Home Manager releases track nixpkgs releases, so each host gets the
        # matching one.
        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        home-manager-homelab = {
            url = "github:nix-community/home-manager/release-25.11";
            inputs.nixpkgs.follows = "nixpkgs-homelab";
        };
        ghostty = {
            url = "github:ghostty-org/ghostty";
        };
    };
    outputs = { self, nixpkgs, nixpkgs-homelab, home-manager, home-manager-homelab, ghostty, ... }@inputs:
    let
        system = "x86_64-linux";
        lib = nixpkgs.lib;
    in {
        nixosConfigurations = {
            darkarmy = lib.nixosSystem {
                inherit system;
                modules = [
                    hosts/workstation/configuration.nix
                    home-manager.nixosModules.home-manager {
                        home-manager.useGlobalPkgs = true;
                        home-manager.useUserPackages = true;
                        home-manager.users.angel = import ./hosts/workstation/home.nix;
                    }
                    {
                        environment.systemPackages = [
                            ghostty.packages.x86_64-linux.default
                        ];
                    }
                ];
            };

            homelab = nixpkgs-homelab.lib.nixosSystem {
                inherit system;
                specialArgs = {
                    # secretspec in the 25.11 package set is too old to have the
                    # age:// provider, so take it from the newer nixpkgs.
                    pkgs-unstable = nixpkgs.legacyPackages.${system};
                };
                modules = [
                    hosts/homelab/nix/configuration.nix
                    home-manager-homelab.nixosModules.home-manager {
                        home-manager.useGlobalPkgs = true;
                        home-manager.useUserPackages = true;
                        home-manager.users.admin = import ./hosts/homelab/home.nix;
                    }
                ];
            };
        };
    };
}
