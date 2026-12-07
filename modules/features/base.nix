# Socle commun à tous les hôtes (le bootloader est choisi par chaque hôte,
# cf. bootable.nix).
{ inputs, ... }:
{
  flake.modules.nixos.base.imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.self.modules.nixos.locale
    inputs.self.modules.nixos.zsh
    inputs.self.modules.nixos.nix-settings
  ];
}
