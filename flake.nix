# sudo nixos-rebuild build --flake .#Work
# sudo nixos-rebuild switch --flake .#Work

# sudo flake update

{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-xr.url = "github:nix-community/nixpkgs-xr";
    rahul-config.url = "github:rrbutani/nix-config";
    flake-utils.url = "github:numtide/flake-utils";
    ragenix.url = "github:yaxitech/ragenix";
    ragenix.inputs.nixpkgs.follows = "nixpkgs";
    agenix-rekey.url = "github:oddlama/agenix-rekey";
    agenix-rekey.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    break-enforcer.url = "github:evavh/break-enforcer";
    break-enforcer.inputs.nixpkgs.follows = "nixpkgs";
    # home-automation.url = "github:yara-blue/HomeAutomation";
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix.url = "github:nix-community/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    nixcord.url = "github:FlameFlag/nixcord";
    nixcord.inputs.nixpkgs.follows = "nixpkgs";
    xremap-flake.url = "github:xremap/nix-flake";
    xremap-flake.inputs.nixpkgs.follows = "nixpkgs";

    go-to-bed.url = "path:flakes/go-to-bed";
    go-to-bed.inputs.nixpkgs.follows = "nixpkgs";
    startup-sound.url = "path:flakes/startup-sound";
    startup-sound.inputs.nixpkgs.follows = "nixpkgs";
    md-to-pdf.url = "path:flakes/md-to-pdf";
    md-to-pdf.inputs.nixpkgs.follows = "nixpkgs";
    playground.url = "path:flakes/playground";
    playground.inputs.nixpkgs.follows = "nixpkgs";
    xkcd-font.url = "path:flakes/xkcd-font";
    xkcd-font.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      ragenix,
      agenix-rekey,
      flake-utils,
      home-manager,
      rahul-config,
      nixpkgs,
      self,
      break-enforcer,
      # home-automation,
      stylix,
      niri,
      nixpkgs-xr,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;
      listDir = rahul-config.lib.util.list-dir;

      stable-packages = final: prev: {
        stable = import inputs.nixpkgs-stable {
          inherit (final) system;
          config.allowUnfree = true;
        };
      };

      unstable-packages = final: prev: {
        unstable = import inputs.nixpkgs-unstable {
          inherit (final) system;
          config.allowUnfree = true;
        };
      };

      # these are set in mixins common
      myOverlays = [
        self.overlays.default
        (import ./overlays/mandown-patch.nix)
        (import ./overlays/starship-jj-patch.nix)
        (import ./overlays/todoman-better-fish-completions.nix)
        (import ./overlays/khal-better-fish-completions.nix)
        ragenix.overlays.default
        agenix-rekey.overlays.default
        break-enforcer.overlays.default # makes break-enforcer available under pkgs
        # home-automation.overlays.default
        niri.overlays.niri
        inputs.go-to-bed.overlays.default
        inputs.startup-sound.overlays.default
        inputs.md-to-pdf.overlays.default
        inputs.xkcd-font.overlays.default
        stable-packages
        unstable-packages
        nixpkgs-xr.overlays.default
      ];

      machine =
        hostname:
        lib.nixosSystem {
          # everything is special args is passed to all the modules
          specialArgs = { inherit myOverlays inputs hostname; };
          modules = [
            ./hosts/${hostname}/main.nix
            ./mixins/common.nix
            stylix.nixosModules.stylix
            ragenix.nixosModules.default
            agenix-rekey.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.yara.imports = [
                inputs.ragenix.homeManagerModules.default
				inputs.xremap-flake.homeManagerModules.default
                ./home.nix
              ];
            }
            {
              home-manager.extraSpecialArgs = {
                inherit
                  myOverlays
                  inputs
                  hostname
                  ;
              };
            }
            # make the nixos break-enforcer module available
            break-enforcer.nixosModules.break-enforcer
            inputs.go-to-bed.nixosModules.go-to-bed
            inputs.startup-sound.nixosModules.startup-sound
          ];
        };
    in
    {
      nix.gc = {
        automatic = true;
        persistent = true;
        dates = "weekly";
        options = "--delete-older-than 30d";
      };

      nixosConfigurations = {
        Work = machine "work";
        Abydos = machine "abydos";
      };

      agenix-rekey = agenix-rekey.configure {
        userFlake = self;
        nixosConfigurations = self.nixosConfigurations;
      };

      overlays.default =
        final: _:
        listDir {
          of = ./pkgs;
          mapFunc = _: p: final.callPackage p { };
        };

    }
    // (flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system}.extend self.overlays.default;
      in
      with lib;
      {
        packages = pipe ./pkgs [
          (
            dir:
            listDir {
              of = dir;
              mapFunc = p: _: pkgs.${p};
            }
          )
          (filterAttrs (_: meta.availableOn pkgs.stdenv.hostPlatform))
          (filterAttrs (_: p: !(p.meta.broken or false)))
        ];
      }
    ))
    // (flake-utils.lib.eachDefaultSystem (system: rec {
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ agenix-rekey.overlays.default ];
      };
      devShells.default = pkgs.mkShell {
        packages = [ pkgs.agenix-rekey ];

      };
    }));

}
