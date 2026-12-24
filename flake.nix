{
  description = "DoomFramework - Hunter's modular NixOS configuration for every machine";

  inputs = {
    #################################################################
    # Core
    #################################################################

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #################################################################
    # Homelab
    #################################################################

    compose2nix = {
      url = "github:aksiksi/compose2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #################################################################
    # Desktop
    #################################################################

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tapes = {
      url = "github:futurekismo-oss/tapes";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tapes-deck = {
      url = "github:LilaccFlowerr/tapes-deck";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.tapes.follows = "tapes";
    };

    #################################################################
    # Applications
    #################################################################

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    autofirma-nix = {
      url = "github:nix-community/autofirma-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    colab-mcp = {
      url = "github:googlecolab/colab-mcp";
      flake = false;
    };

    notebooklm-mcp-cli = {
      url = "github:jacob-bd/gemini-notebook-mcp-cli";
      flake = false;
    };

    #################################################################
    # Gaming
    #################################################################

    eacnix = {
      url = "github:samos667/eacnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs: let
    inherit (inputs.nixpkgs) lib;
    system = "x86_64-linux";
    pkgs = inputs.nixpkgs.legacyPackages.${system};

    helpers = import ./lib/helpers {inherit lib inputs;};
    inherit (helpers) mkSystem;

    installer = import ./installer {inherit pkgs inputs;};
  in {
    lib = helpers;

    nixosModules.default = {
      imports = [
        ./modules/modules.nix
        ./hosts/base.nix
        ./hosts/boot.nix
      ];
    };

    homeManagerModules.default = ./home/home.nix;

    # One line per machine. The name must match the folder in ./hosts.
    nixosConfigurations = {
      Malenia = mkSystem {host = "Malenia";};
      Radahn = mkSystem {host = "Radahn";};
      Morgott = mkSystem {host = "Morgott";};

      # Not in use yet. Uncomment once hosts/Godrick has its real hardware file.
      # Godrick = mkSystem {
      #   host = "Godrick";
      #   system = "aarch64-linux";
      # };
    };

    # Evaluate and build host toplevels as part of `nix flake check`.
    checks.${system} = lib.mapAttrs (_: cfg: cfg.config.system.build.toplevel) inputs.self.nixosConfigurations;

    packages.${system} = {
      doom-install = installer.doomInstall;
      doom-recover = installer.doomRecover;
      default = installer.doomInstall;

      # The list of all options, for docs/options.md.
      options = pkgs.callPackage ./packages/options.nix {
        inherit (inputs.self.nixosConfigurations.Radahn) options;
      };

      # The manual in docs/manual as an e-book.
      manual = pkgs.callPackage ./packages/manual.nix {};
    };

    apps.${system} = rec {
      install = {
        type = "app";
        program = "${installer.doomInstall}/bin/doom-install";
        meta.description = "Partition the disk of a host and install it (erases the disk)";
      };
      recover = {
        type = "app";
        program = "${installer.doomRecover}/bin/doom-recover";
        meta.description = "Mount an installed host at /mnt for repairs";
      };
      default = install;
    };

    formatter.${system} = pkgs.alejandra;
  };
}
