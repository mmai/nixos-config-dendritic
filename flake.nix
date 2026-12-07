{
  description = "Mmai's Nix Environment";

  # Chaque fichier .nix de ./modules est un module flake-parts (cf. README).
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  nixConfig = {
    allow-import-from-derivation = true;
    extra-substituters = [ "https://mmai.cachix.org" ];
    extra-trusted-public-keys = [
      "mmai.cachix.org-1:Tsm/Qy4nL22PplBmJCWhE8CorgfO4NGy+mRPF85EEeQ="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    # nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-tree.url = "github:vic/import-tree";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    sops-nix.url = "github:Mic92/sops-nix";
    trictrac.url = "github:mmai/trictrac";
    webtarot.url = "github:mmai/webtarot";
    nixos-rocksmith = {
      # "release" branch: PipeASIO-based patch (programs.steam.rocksmithPatch),
      # cf. https://codeberg.org/nizo/linux-rocksmith/src/branch/main/guides/setup/nixos.md
      url = "github:re1n0/nixos-rocksmith/release";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
