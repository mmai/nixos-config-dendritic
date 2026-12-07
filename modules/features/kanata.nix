# Keyboard remapping: Arsenik keymap (https://github.com/OneDeadKey/kanata-config-aekeynox)
# implemented with kanata, via the NixOS module from nixpkgs.
{
  flake.modules.nixos.kanata = {
    services.kanata-config-aekeynox = {
      enable = true;
      devices = [
        "/dev/input/by-path/platform-i8042-serio-0-event-kbd" # thinkpad
        "/dev/input/by-id/usb-Microsoft_Comfort_Curve_Keyboard_2000-event-kbd" # msCurve
      ];
      geometry = "iso";
      fingerAssignment = "layout_anglemod"; # ZXCVB shifted to the left
      flavor = "flavor_hrm"; # thumb taps + home row mods
      hostLayout = "qwerty";
      symbols = "symbols"; # programming symbols layer
      numbers = "numrow"; # numbers on the home row (Sym+Shift)
      navigation = "navigation_vim"; # arrows on HJKL
      quickTap = 200;
      holdingTerm = 200; # upstream default: 150
      tappingTerm = 300;
    };
  };
}
