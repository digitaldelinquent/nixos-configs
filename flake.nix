{
    description = "NixOS Workstation and Homelab Config";
    inputs = {
        nixpkgs.url = "nixpkgs/nixos-unstable";

        # Home Manager releases track nixpkgs releases; both hosts are on unstable.
        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        sops-nix = {
            url = "github:Mic92/sops-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        # Encrypted secrets live in a separate private repo (sops-files).
        secrets = {
            url = "git+ssh://git@github.com/digitaldelinquent/sops-files.git";
            flake = false;
        };
        ghostty = {
            url = "github:ghostty-org/ghostty";
        };
    };
    outputs = { self, nixpkgs, home-manager, sops-nix, secrets, ghostty, ... }@inputs:
    let
        system = "x86_64-linux";
        lib = nixpkgs.lib;
    in {
        nixosConfigurations = {
            darkarmy = lib.nixosSystem {
                inherit system;
                modules = [
                    hosts/workstation/default.nix
                    home-manager.nixosModules.home-manager {
                        home-manager.useGlobalPkgs = true;
                        home-manager.useUserPackages = true;
                        home-manager.users.angel = import ./home/angel;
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
                specialArgs = { inherit secrets; };
                modules = [
                    sops-nix.nixosModules.sops
                    hosts/homelab/default.nix
                    home-manager.nixosModules.home-manager {
                        home-manager.useGlobalPkgs = true;
                        home-manager.useUserPackages = true;
                        home-manager.users.admin = import ./home/admin;
                    }
                ];
            };
        };
    };
}
