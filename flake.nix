# TODO: Organize flakes better for easy overlays
# - https://github.com/lanice/nixhome/blob/c7067ad78ee9ddbae61e12ffad9f9211ad631be2/flake.nix
{
  description = "Home-manager configuration as a flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    hardware.url = "github:nixos/nixos-hardware";
    # Nix User Repository
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      # TODO: Migrate to 26.11 once home-manager catches up with nixpkgs release
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # TODO: Remove nixos-generators and iso image gen
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
    # NixOS WSL Support
    nixos-wsl = {
      url = "github:nix-community/nixos-wsl";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # For accessing `deploy-rs`'s utility Nix functions
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nixgl = {
      url = "github:guibou/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };

    # Hyprland
    hyprpicker.url = "github:hyprwm/hyprpicker";
    hyprland = {
      url = "github:hyprwm/Hyprland/v0.57.1";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    hyprexpo = {
      # hyprland-git revision verified by upstream CI against Hyprland v0.57.0.
      url = "github:sandwichfarm/hyprexpo";
      inputs.hyprland.follows = "hyprland";
    };
    hyprsplit = {
      url = "github:shezdy/hyprsplit";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.hyprland.follows = "hyprland";
      # Only the Lua module is used; do not import another Hyprland dependency graph.
      #flake = false;
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      # no inputs.nixpkgs.follows — the binary cache requires this be absent
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        # IMPORTANT: To ensure compatibility with the latest Firefox version, use nixpkgs-unstable.
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # RustUp toolchain
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secrets
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # WindowsApp and other misc, checkout at: https://github.com/emmanuelrosa/erosanix
    erosanix = {
      url = "github:emmanuelrosa/erosanix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #winapps = {
    #    url = "github:winapps-org/winapps";
    #    inputs.nixpkgs.follows = "nixpkgs";
    #};
    alacritty-theme.url = "github:alexghr/alacritty-theme.nix";
    waveforms = {
      url = "github:liff/waveforms-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    solidcraft = {
      url = "github:tangency-labs/solidcraft";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    zotero-mcp = {
      url = "github:54yyyu/zotero-mcp";
      #inputs.nixpkgs.follows = "nixpkgs";
    };
    mcp-nixos = {
      url = "github:utensils/mcp-nixos";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # TODO: https://github.com/bitbloxhub/skills-flake/blob/main/skill-list.kdl
    #skills-flake.url = "github:bitbloxhub/skills-flake";

    # Looks
    stylix = {
      url = "github:danth/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      deploy-rs,
      alacritty-theme,
      nixgl,
      nur,
      fenix,
      mcp-nixos,
      ...
    }@inputs:
    # Remove polybar-pipewire overlay
    let
      inherit (self) outputs;

      # TODO: Is this necessary? Perhaps for accessing home-manager.lib.homeManagerConfiguration easier
      lib = nixpkgs.lib // home-manager.lib;

      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];

      forEachSystem = f: lib.genAttrs systems (system: f pkgsFor.${system});
      pkgsFor = lib.genAttrs systems (
        system:
        import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
          };
        }
      );
      nixGlOverlay = { ... }: { nixpkgs.overlays = [ nixgl.overlay ]; };
      alacritty-theme-Overlay = { ... }: { nixpkgs.overlays = [ alacritty-theme.overlays.default ]; };
      deploy-rs-cache-enable = { pkgs, ... }: {
        nixpkgs.overlays = [
          deploy-rs.overlays.default # or deploy-rs.overlay
          (self: super: {
            deploy-rs = {
              inherit (pkgs) deploy-rs;
              lib = super.deploy-rs.lib;
            };
          })
        ];
      };
      rustOverlay = { ... }: { nixpkgs.overlays = [ fenix.overlays.default ]; };
      nurOverlay = { lib, ... }: { nixpkgs.overlays = [ nur.overlays.default ]; };
      mcpOverlay = { ... }: { nixpkgs.overlays = [ mcp-nixos.overlays.default ]; };

      mkHomeConfiguration =
        hostModule: system:
        home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsFor.${system};
          modules = [
            hostModule
            alacritty-theme-Overlay
            # TODO Add nixGlOverlay only to non NixOS
            nixGlOverlay
            deploy-rs-cache-enable
            rustOverlay
            nurOverlay
            mcpOverlay
          ];
          extraSpecialArgs = {
            inherit inputs outputs;
            # TODO: One day maybe when I'll have my own nix derviations organized
            #inherit declarative-cachix;
          };
        };

    in
    {
      inherit lib;
      nixosModules = import ./modules/nixos;
      homeModules = import ./modules/home-manager;

      # TODO: Add templates for languages of interest to minimize time spent on boiler plate code and project init
      # Inspire yourself from: https://github.com/Misterio77/nix-config/tree/main/templates
      #templates = import ./templates;

      overlays = import ./overlays { inherit inputs outputs; };

      packages = forEachSystem (pkgs: import ./pkgs { inherit pkgs inputs; });
      devShells = forEachSystem (pkgs: import ./shell.nix { inherit pkgs; });
      formatter = forEachSystem (pkgs: pkgs.nixpkgs-fmt);

      homeConfigurations = {
        cristi = mkHomeConfiguration ./home/cristi.nix "x86_64-linux";
        work = mkHomeConfiguration ./home/work.nix "x86_64-linux";
        tiny = mkHomeConfiguration ./home/tiny.nix "x86_64-linux";
        cruncher = mkHomeConfiguration ./home/cruncher.nix "x86_64-linux";
        uoe = mkHomeConfiguration ./home/uoe.nix "x86_64-linux";
        lab = mkHomeConfiguration ./home/lab.nix "x86_64-linux";
        wsl = mkHomeConfiguration ./home/wsl.nix "x86_64-linux";
      };

      nixosConfigurations = {
        promax= lib.nixosSystem {
          modules = [ ./hosts/promax nurOverlay ];
          specialArgs = { inherit inputs outputs; };
        };
        hydrax = lib.nixosSystem {
          modules = [ ./hosts/hydrax nurOverlay ];
          specialArgs = { inherit inputs outputs; };
        };
        uoe = lib.nixosSystem {
          modules = [ ./hosts/uoe nurOverlay ];
          specialArgs = { inherit inputs outputs; };
        };
        lab = lib.nixosSystem {
          modules = [ ./hosts/lab nurOverlay ];
          specialArgs = { inherit inputs outputs; };
        };
        wsl = lib.nixosSystem {
          modules = [ ./hosts/wsl nurOverlay ];
          specialArgs = { inherit inputs outputs; };
        };

        iso_secure_boot = lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            (nixpkgs + "/nixos/modules/installer/cd-dvd/installation-cd-minimal.ni")
            ./hosts/iso_secure_boot/configuration.nix
          ];
          specialArgs = { inherit inputs outputs; };
        };
      };

      deploy.nodes.hydrax = {
        hostname = "hydrax.go.ro";
        profiles.system = {
          sshUser = "root";
          sshOpts = [ "-p 5022" ];
          user = "root";
          path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.hydrax;
        };
      };

      # This is highly advised, and will prevent many possible mistakes
      checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;
    };
}
