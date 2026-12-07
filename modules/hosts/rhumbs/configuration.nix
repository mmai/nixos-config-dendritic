#############################################################
#
#  rhumbs.fr : VPS Hetzner (web, forge, links, caldav, ftp, webtarot)
#  imported from the former `server_install_nixos` repository
#
###############################################################

{ inputs, ... }:
let
  sshPort = 2822;
  secrets = import ./_secrets.nix;

  # nginx, phpfpm, shaarli, forgejo & sync-data are defined in the other files of this folder
  flake.modules.nixos.rhumbs.imports = [
    inputs.webtarot.nixosModule
  ]
  ++ (with inputs.self.modules.nixos; [
    bootable-grub
    optimize-space
    server-ssh
    server-security
    server-monitoring
    nix-legacy
    mail
    ftp
    webtarot
    radicale
    packages
  ]);

  henri-ssh-keys = [
    # desktop
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCVKKqG2/2Vi3KS5PrBIRLZ8m6J4thXCWY2bsuBWHOQ67RSYzEufCD9ygcN0foXEYN5e2+Mqo8BquVbtFLXFsBD5RfMcN93SmP/XjeMI9IbKIikZ8qkpxgnh4XF8e6aRpaCao/hio3X+uY0OWBcwSqveOf26ou5C5fMDFSvDpMRwQTpalT8hsoQC3KiHSuenFrzDkwEscXSioecmkBG/brVEBMyYfUcMOFUWmq9lFmfsDRC4dfS3sAFxthnVhQ8Yl4Lzox5v8uRFpROy4/vHcelbZDsXVl59uQnoJblhoIJob5NWnp33x3vPRz1ycPcGxNSZLUHCBf01f00ueYNU5EB henri@henri-desktop"
    # laptop
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC3TrbolMIPXyP7/kb06hNL5meec5MhAsYLbSb2XFyzToTCduLYRsI+hQhbTO5KmeH6WY72NXJWxEYn+iUWcrG39e6gLjVDIoDXSU6DYRamU3GdnZ3Vj5tNXCDxv7ISXLJWwvL9oAESn73Vb2GLBrrGK7JqIUAdv7ow9YFKL50HmKu9BZqYyfdpqGLNEL2edjGFpsFTDqeDGle0AOsl5Pey0TFPAfG7omV4/wJMHMWhjk+YuLdAZq3L118Q597CCv+RRYdUZWz/pu2sHzrdG0ZudYcS+JHSbQRR00YtqmJRI5JwL3s9v6IqvcL8W5ULNS5z9V0zoQrt69j2Soz4/Fe/ henri@henri-UX31A"
    # Diskstation (pour backups)
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDsNVOt0BWFlLTTj1I+9UU5lJe/D/dhTQxfQRVArh2dm9mYAyb4xQOZ4W+6Zu49atJdArEHhzbMJ8utyYpHRYhHwVvBSliuVxSFxOxqSfX96teK+hHHs6OQYVOZUVOjISK6GEL9U6NC7l0UrwaApMXWJYfyxHNlV6iudjrECFmfOHBp5biSLhUdMKo7Pqvhe0yBUupi9gf6ba+GuoDtrL0KdZQmUC4Itzs0lNUKbswev5T1NApBqPlXN29jnwC4nQIiYy3dT55xhXuWmkXBdLZChtunLLsnrjIrPJZKOjNTmeSXieYwNxhmK73W+NkDNA1JO85rhVJjfxkakLyyHqnF admin@DiskStation"
  ];

  optimize-space = {
    # Clean /tmp on boot.
    boot.tmp.cleanOnBoot = true;
    # Automatically optimize the Nix store to save space by hard-linking identical files together.
    nix.settings.auto-optimise-store = true;
    # Limit the systemd journal to 100 MB of disk or the last 7 days of logs, whichever happens first.
    services.journald.settings.Journal = {
      SystemMaxUse = "100M";
      MaxFileSec = "7day";
    };
    console.font = "Lat2-Terminus16";
  };

  server-ssh = {
    networking.hostName = "srv";
    networking.firewall.allowedTCPPorts = [ sshPort ];
    services.openssh = {
      enable = true;
      listenAddresses = [
        { addr = "0.0.0.0"; port = sshPort; }
      ];
    };
    users.users.root.openssh.authorizedKeys.keys = henri-ssh-keys;
    users.users.henri = {
      isNormalUser = true;
      home = "/home/henri";
      description = "Me, myself and I";
      extraGroups = [ "wheel" "networkmanager" ];
      openssh.authorizedKeys.keys = henri-ssh-keys;
    };
  };

  server-security = {
    services.fail2ban.enable = true;
    services.ntp.enable = true;
  };

  server-monitoring = {
    networking.firewall.allowedTCPPorts = [ 8090 ]; # beszel hub
    services.beszel.hub = {
      enable = true;
      host = "0.0.0.0";
      # port = 8090; # default
    };
    services.beszel.agent = {
      enable = true;
      environment = {
        HUB_URL = secrets.beszel_agent.hub;
        KEY = secrets.beszel_agent.key;
        TOKEN = secrets.beszel_agent.token;
      };
    };
  };

  nix-legacy =
    { pkgs, ... }:
    {
      nix.package = pkgs.nixVersions.stable;
      nixpkgs.config.allowUnfree = true;
      services.cron = {
        enable = true;
        mailto = "henri@rhumbs.fr";
        systemCronJobs = [
          "00 02 * * * root nix-collect-garbage -d > /dev/null"
        ];
      };
    };

  mail =
    { pkgs, ... }:
    {
      environment.etc."msmtprc".source = pkgs.writeText "msmtprc" ''
        account rhumbs.fr
        from rhumbs@rhumbs.fr
        host ${secrets.mail.smtp}
        user ${secrets.mail.user}
        password ${secrets.mail.pass}
        port 465
        tls on
        auth on
        tls_starttls on
        tls_certcheck on
        tls_trust_file /etc/ssl/certs/ca-certificates.crt
        # other mail addresses at the same service
        account bourcereau : rhumbs.fr
        from henri@bourcereau.fr

        account default : rhumbs.fr
      '';
    };

  # ftp (webcam uploads)
  ftp = {
    networking.firewall.allowedTCPPorts = [ 21 ];
    networking.firewall.allowedTCPPortRanges = [
      { from = 51000; to = 51999; } # dynamic ftp for passive mode
    ];
    services.vsftpd = {
      enable = true;
      #   cannot chroot && write
      #    chrootlocalUser = true;
      writeEnable = true;
      localUsers = true;
      userlist = [ "maman" ];
      userlistEnable = true;
      extraConfig = ''
        pasv_min_port=51000
        pasv_max_port=51999
      '';
    };
    users.users.maman = {
      isNormalUser = true;
      home = "/home/maman";
      description = "Utilisé pour ftp webcam";
    };
  };

  webtarot = {
    nixpkgs.overlays = [ inputs.webtarot.overlay ];
    services.webtarot = {
      enable = true;
      protocol = "http";
      hostname = "tarot.rhumbs.fr";
    };
    users.users.webtarot.isSystemUser = true;
  };

  # caldav, see the caldav.rhumbs.fr vhost in nginx.nix
  # htpasswd generated with `htpasswd -c -B radicale.htpasswd radicale`
  radicale = {
    services.radicale = {
      enable = true;
      settings.auth = {
        type = "htpasswd";
        htpasswd_filename = "htpasswd";
        htpasswd_encryption = "bcrypt";
      };
    };
  };

  packages =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        mailutils
        msmtp
        wget
        curl
        rsync
        unzip
        git
        tig
        zsh
        tmux
        htop
        silver-searcher-ng # fork of silver-searcher (`ag`), removed in 26.11
        git-annex
        git-crypt
        vim
        ctags
        php
        goaccess # cli web stats with html report `goaccess /var/log/nginx/mamie_access.log --log-format=COMBINED -o /var/www/mamie.bourcereau.fr/webstats.html`
      ];
    };
in
{
  inherit flake;
}
