{
  description = "lahoda.xyz";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    codex-nix = {
      url = "github:SecBear/codex-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixgl = {
      url = "github:guibou/nixGL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agy-conductor = {
      url = "github:gemini-cli-extensions/conductor";
      flake = false;
    };
    agy-postgres = {
      url = "github:gemini-cli-extensions/postgres";
      flake = false;
    };
    codex-agy-plugin = {
      url = "github:sysCat64/codex-agy-plugin";
      flake = false;
    };
    helix = {
      url = "github:helix-editor/helix/25.07.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    inputs@{
      self,
      flake-parts,
      nixpkgs,
      rust-overlay,
      nixgl,
      nixpkgs-unstable,
      helix,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      perSystem =
        {
          config,
          self',
          inputs',
          pkgs,
          system,
          ...
        }:

        let
          unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
          overlays = [
            (import rust-overlay)
            inputs.codex-nix.overlays.default
            (final: prev: {
              nixgl = nixgl.packages.${system};
              rust-toolchain = pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
              jujutsu = unstable.jujutsu;
              ledger-live-desktop = unstable.ledger-live-desktop;
            })
          ];
          pkgs = import nixpkgs {
            inherit system overlays;
          };
        in
        {
          _module.args.pkgs = import nixpkgs {
            inherit system;
          };
          formatter = pkgs.nixfmt;
          packages = {
            activate = pkgs.writeShellApplication {
              name = "activate";
              runtimeInputs = with pkgs; [ home-manager ];
              text = builtins.readFile ./nix/activate.sh;
            };
          };
        };

      flake =
        let
          unstable-pkgs = import nixpkgs-unstable {
            inherit system;
            config = {
              allowUnfree = true; # must set this because these has own config, not shared with nixpkgs.
              allowUnfreePredicate =
                pkg:
                builtins.elem (pkgs.lib.getName pkg) [
                  "claude-code"
                ];
            };
          };
          system = "x86_64-linux";
          overlays = [
            (import rust-overlay)
            inputs.codex-nix.overlays.default
            (final: prev: {
              nixgl = nixgl.packages.${system};
              rust-toolchain = pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
              jujutsu = inputs.nixpkgs-unstable.legacyPackages.${system}.jujutsu;
              ledger-live-desktop = inputs.nixpkgs-unstable.legacyPackages.${system}.ledger-live-desktop;              
              typst = unstable-pkgs.typst;
              google-chrome = unstable-pkgs.google-chrome;
            })
          ];
          pkgs = import nixpkgs {
            inherit system overlays;
            config = {
              allowUnfree = true;
              allowUnfreePredicate =
                pkg:
                builtins.elem (pkgs.lib.getName pkg) [
                  "vscode"
                  "vscode-extension-github-copilot"
                  "vscode-extension-ms-vscode-remote-remote-ssh"
                  "slack"
                  "gh"
                  "nvidia"
                  "vscode-extensions.reditorsupport.r"
                  "vscode-extensions.davidlday.languagetool-linter"
                  "claude-code"
                ];
              packageOverrides = pkgs: {
                vscode = nixpkgs.legacyPackages.${system}.vscode;
                brave = nixpkgs.legacyPackages.${system}.brave;
                nix = nixpkgs.legacyPackages.${system}.nix;
                rust-toolchain =
                  nixpkgs.legacyPackages.${system}.rust-bin.fromRustupToolchainFile
                    ./rust-toolchain.toml;
              };
            };
          };
        in
        {
          homeConfigurations.dz = inputs.home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            extraSpecialArgs = {
              inherit (inputs) antigravity-nix agy-conductor agy-postgres;
            };
            modules = [ ./nix/home ];
          };
        };
    };
}
