# From the server's /etc/nixos/hardware-configuration.nix (former deploy/hetzner/hardware-configuration.nix)
# grub is configured by the `bootable-grub` feature.
{
  flake.modules.nixos.rhumbs =
    { lib, modulesPath, ... }:
    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
        (modulesPath + "/profiles/qemu-guest.nix")
      ];

      boot.initrd.availableKernelModules = [ "ata_piix" "uhci_hcd" "virtio_pci" "sd_mod" "sr_mod" ];
      boot.kernelModules = [ ];
      boot.extraModulePackages = [ ];

      fileSystems."/" = {
        device = "/dev/disk/by-uuid/3cdae94e-e109-45e2-a1fc-dff6fe1c9548";
        fsType = "ext4";
      };

      swapDevices = [
        { device = "/dev/disk/by-uuid/c7dac4ea-8da8-486b-9106-3cc737b91d98"; }
      ];

      nix.settings.max-jobs = lib.mkDefault 1;

      # The NixOS release to be compatible with for stateful data such as databases.
      system.stateVersion = "23.11";
    };
}
