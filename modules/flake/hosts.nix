{ inputs, lib, ... }:
let
  # Chaque hôte importe le module `base` commun et le module portant son nom
  # (défini dans modules/hosts/<nom>/).
  mkNixos =
    system: name:
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        inputs.self.modules.nixos.base
        inputs.self.modules.nixos.${name}
        {
          networking.hostName = lib.mkDefault name;
          nixpkgs.hostPlatform = lib.mkDefault system;
          system.stateVersion = lib.mkDefault "25.11";
        }
      ];
    };
in
{
  flake.nixosConfigurations = {
    henri-desktop = mkNixos "x86_64-linux" "henri-desktop";
    henri-atixnet-laptop = mkNixos "x86_64-linux" "henri-atixnet-laptop";
    activitypub = mkNixos "x86_64-linux" "activitypub";
    raspberry = mkNixos "aarch64-linux" "raspberry";
    rhumbs = mkNixos "x86_64-linux" "rhumbs";
  };
}
