{
  description = "NixOS configuration with Lanzaboote";

  inputs = {
    lanzaboote = {
      url = "github:nix-community/lanzaboote/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    anotherim = {
      url = "git+https://dev.narayana.im/anotherim/anotherim-desktop.git?ref=dev";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # another.im, the Tauri client: upstream develop.
    anotherim-js = {
      url = "git+https://dev.another.im/another-im/anotherim-js.git?ref=develop&submodules=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    # No nixpkgs.follows on purpose: the flake builds against its own pinned
    # nixpkgs so its Cachix binary cache hits (README warns follows breaks it).
    nix-amd-ai.url = "github:noamsto/nix-amd-ai";
    # Only for the dev-kernel boot entry: the -small channel gets new mainline
    # RCs days before nixos-unstable. Bump with `nix flake update nixpkgs-kernel`.
    nixpkgs-kernel.url = "github:NixOS/nixpkgs/nixos-unstable-small";
  };

  outputs = { self, nixpkgs, ... }@inputs: {
    nixosConfigurations.meow = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        inputs.lanzaboote.nixosModules.lanzaboote
        inputs.sops-nix.nixosModules.sops
        inputs.nix-flatpak.nixosModules.nix-flatpak
        ./configuration.nix
      ];
    };
  };
}
