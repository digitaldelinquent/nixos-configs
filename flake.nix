{
    description = "NixOS Workstation and Homelab Config";
    inputs = {
        nixpkgs.url = "nixpkgs/nixos-unstable";

        # Home Manager releases track nixpkgs releases; both hosts are on unstable.
        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        ghostty = {
            url = "github:ghostty-org/ghostty";
        };
    };
    outputs = { self, nixpkgs, home-manager, ghostty, ... }@inputs:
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

            homelab = nixpkgs.lib.nixosSystem {
                inherit system;
                modules = [
                    hosts/homelab/nix/configuration.nix
                    home-manager.nixosModules.home-manager {
                        home-manager.useGlobalPkgs = true;
                        home-manager.useUserPackages = true;
                        home-manager.users.admin = import ./hosts/homelab/home.nix;
                    }
                ];
            };
        };
    };
}
