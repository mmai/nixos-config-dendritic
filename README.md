# Mmai's Nix Environment

This repository is mmai's NixOS configuration

## Organisation

Every `.nix` file under `modules/` is a [flake-parts](https://flake.parts) module, loaded by
[import-tree](https://github.com/vic/import-tree) (files and folders prefixed with `_` are ignored).
Modules declare `flake.modules.nixos.<name>` / `flake.modules.homeManager.<name>`, which hosts import by name.

- `modules/flake/` : flake plumbing (systems, `nixosConfigurations` in `hosts.nix`, `lib.unfree-module`)
- `modules/features/` : reusable NixOS / home-manager features (`base` is imported by every host)
- `modules/hosts/<name>/` : one folder per machine, defining `flake.modules.nixos.<name>`

## Howto

- rebuild the current machine: `just rebuild`
- add a flake input: edit `flake.nix` directly
- add a machine: create `modules/hosts/<name>/` and declare it in `modules/flake/hosts.nix`
- allow an unfree package: add its name to the relevant `unfree-module` list
  (`modules/features/unfree.nix` for home-manager, `modules/hosts/<name>/configuration.nix` for NixOS)

Secrets:

- age keys and rules in _.sops.yaml_
- edit secrets with `nix run nixpkgs#sops modules/hosts/raspberry/_secrets/secrets.yaml`

## Troubleshooting

### How to know which package reference a broken/insecure one ?

exemple : build fails with

```sh
error: Package ‘python3.12-ecdsa-0.19.1’ in /nix/store/0fss98zylksrdnrqsws3ml39y5lwzvxj-source/pkgs/development/python-modules/ecdsa/default.nix:43 is marked as insecure, refusing to evaluate.
```

1. search package file in store : `ls /nix/store/*py*ecdsa*`
2. search referrers of the found file : `nix-store --query --referrers /nix/store/xdmqqgzz5yvaijskwqsdl8fqxgzbimgc-python3.12-ecdsa-0.19.1.drv`
