# Plomberie flake-parts : chaque fichier de ./modules est un module flake-parts
# (chargé par import-tree, cf. flake.nix). Les fichiers/dossiers préfixés par `_`
# sont ignorés.
{ inputs, ... }:
{
  # fournit l'option `flake.modules.<classe>.<nom>` (nixos, homeManager)
  imports = [ inputs.flake-parts.flakeModules.modules ];

  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];
}
