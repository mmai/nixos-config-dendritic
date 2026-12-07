{ lib, ... }:
{
  options.flake.lib = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = { };
  };

  # Module autorisant une liste de paquets non libres (par nom, cf. lib.getName).
  config.flake.lib.unfree-module =
    names:
    { lib, ... }:
    {
      nixpkgs.config.allowUnfreePredicate = pkg: lib.elem (lib.getName pkg) names;
    };
}
