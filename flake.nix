{
  description = "JLC Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };

    
    luciole = {
      url = "github:noctalia-dev/luciole";
    };

    vicinae = {
      url = "github:vicinaehq/vicinae";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    nix-gaming = {
      url = "github:fufexan/nix-gaming";
    };

    naviterm = {
      url = "gitlab:detoxify92/naviterm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lazyvim = {
      url = "github:pfassina/lazyvim-nix";
    };


    nirimod = {
      url = "github:srinivasr/NiriMod";
    };

    horizon = {
      url = "github:Fchat-Horizon/Horizon?ref=development";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
   artcraft = {
      url = "github:devitek/artcraft-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #affinity-nix.url = "github:mrshmllow/affinity-nix";
  };

  outputs = {
    self,
    nixpkgs,
    nixpkgs-stable,
    home-manager,
    vicinae,
    vicinae-extensions,
    lazyvim,
    nirimod,
    artcraft,
    horizon,
    luciole,
    #affinity-nix,
    ...
  } @ inputs: let
    # users = "jlc";
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
    specialArgs = {inherit inputs system;};
  in {
    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.alejandra;
    nixosConfigurations.blkedn =
      nixpkgs.lib.nixosSystem
      {
        system = system;
        specialArgs = specialArgs;
        modules = [
          ./configuration.nix

          inputs.home-manager.nixosModules.home-manager
          inputs.noctalia.nixosModules.default

          {
            #environment.systemPackages = [affinity-nix.packages.x86_64-linux.v3];
          }
        ];
      };

    homeConfigurations = let
      # pkgs = nixpkgs.legacyPackages.${system};
      config = {
        inherit pkgs;
        extraSpecialArgs = specialArgs;
      };
    in {
      homeConfigurations = {
        "jlc" =
          home-manager.lib.homeManagerConfiguration
          {
            pkgs = pkgs;
            modules = [
              ./home.nix
              vicinae.homeManagerModules.default
              lazyvim.homeManagerModules.default
            ];
          };
      };
    };
  };
}
