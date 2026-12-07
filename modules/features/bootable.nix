{
  # systemd-boot (UEFI)
  flake.modules.nixos.bootable =
    { modulesPath, ... }:
    {
      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
    };

  # grub (when no /boot partition is available)
  flake.modules.nixos.bootable-grub = {
    boot.loader.grub.enable = true;
    boot.loader.grub.device = "/dev/sda"; # or "nodev" for efi only
  };

  # extlinux (for raspberry-pi)
  # Use the extlinux boot loader. (NixOS wants to enable GRUB by default)
  flake.modules.nixos.bootable-extlinux.boot.loader = {
    grub.enable = false;
    systemd-boot.enable = false;
    generic-extlinux-compatible.enable = true;
  };
}
