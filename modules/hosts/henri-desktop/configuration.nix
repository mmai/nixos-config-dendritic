#############################################################
#
#  Henri Desktop
#  MSI MS-7A71 - i5-7600K x 4 - NVIDIA GeForce GTX 1070
#
###############################################################

{ inputs, ... }:
let
  flake.modules.nixos.henri-desktop.imports =
    [
      inputs.nixos-rocksmith.nixosModules.default
      # rs-asio (rocksmith) needs the Windows SDK, cf. https://visualstudio.microsoft.com/license-terms/mt644918/
      { nixpkgs.config.microsoftVisualStudioLicenseAccepted = true; }
    ] ++ (with inputs.self.modules.nixos; [
      # with inputs.self.modules.nixos; [
      bootable
      kvm-intel
      devices
      nvidia580
      qmk
      keyboardLafayette
      home_network
      app-cli-minimal
      henri
      # autologin

      gnome-desktop
      dankMaterialShell-desktop
      desktop
      henri-desktop-unfree
      sync-notes
      coding
      msmtp # mailtrap

      printing
      leisure
      music
      gaming
      rocksmith
      # ];
    ]);

  henri-desktop-unfree = inputs.self.lib.unfree-module [
    "nvidia-x11"
    "nvidia-settings"
    "nvidia-kernel-modules"
    "steam"
    "steam-unwrapped"
    "teamviewer"
    "hyperspeedcube"
    "win-sdk" # rs-asio (rocksmith), built with the Windows SDK via clang-cl
    "xwin-fetch-msvc" # win-sdk dependency
    "acli" # Atlassian client dependency
    "acli-unwrapped" # acli Atlassian client dependency
    "vscode"
  ];

  home_network = {
    # local network
    networking.extraHosts =
      ''
        192.168.1.10 home.rhumbs.fr
        192.168.1.20 rasp.rhumbs.fr pictures.rhumbs.fr trictrac.rhumbs.fr weblinks.rhumbs.fr rss.rhumbs.fr link.rhumbs.fr
      '';

    fileSystems."/mnt/diskstation/videos" = {
      device = "diskstation:/volume1/video";
      fsType = "nfs";
      options = [ "x-systemd.automount" "noauto" ];
    };

    fileSystems."/mnt/diskstation/music" = {
      device = "diskstation:/volume1/music";
      fsType = "nfs";
      options = [ "x-systemd.automount" "noauto" ];
    };

    fileSystems."/mnt/diskstation/data" = {
      device = "diskstation:/volume1/data";
      fsType = "nfs";
      options = [ "x-systemd.automount" "noauto" ];
    };
  };

  msmtp = { pkgs, ... }: {
    environment.etc =
      let msmtprc = pkgs.writeText "msmtprc"
        ''
          account mailtrap
          from henri@bourcereau.fr
          host smtp.mailtrap.io
          port 2525
          user 7d0baad1433da6
          password c59e56e197f524
          tls on
          auth plain

          account default : mailtrap
        '';
      in
      {
        "msmtprc".source = msmtprc;
      };
  };
in
{
  inherit flake;
}
