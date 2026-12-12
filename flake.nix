{
  description = "Home manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvchad-config = {
      url = "path:./nvim";
      flake = false;
    };

    nix4nvchad = {
      url = "github:nix-community/nix4nvchad";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nvchad-starter.follows = "nvchad-config";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nix4nvchad,
      ...
    }:
    let
      mkHome =
        {
          system ? "x86_64-linux",
          username,
          extraModules ? [ ],
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate =
              pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [
                "nvidia-x11"
              ];
            config.nvidia.acceptLicense = true;
          };

          modules = [
            ./home.nix
            nix4nvchad.homeManagerModules.default

            {
              home.username = username;
              home.homeDirectory = "/home/${username}";
            }
          ]
          ++ extraModules;
        };
    in
    {
      homeConfigurations = {
        # Generic configuration
        alex = mkHome {
          username = "alex";
        };

        "alex@ubuntu-desktop" = mkHome {
          username = "alex";
          extraModules = [
            ./hosts/ubuntu-desktop.nix
          ];
        };
      };
    };
}
