# Backup & restore of the server data (shaarli datastore, forgejo)
# `dumpData.sh` writes into ~henri/dumps/, fetched by `just rhumbs-datafetch`
{
  flake.modules.nixos.rhumbs =
    { pkgs, ... }:
    let
      user = "henri";
      datadir = "/home/${user}";

      initData = pkgs.writeShellScriptBin "initData.sh" ''
        # Shaarli links
        sudo cp ${datadir}/initData/shaarli_datastore.php /var/lib/shaarli/datastore.php
      '';

      dumpData = pkgs.writeShellScriptBin "dumpData.sh" ''
        # Shaarli links
        cp /var/lib/shaarli/datastore.php ${datadir}/dumps/shaarli_datastore.php

        # Forgejo
        rsync -az /var/lib/forgejo/ ${datadir}/dumps/forgejo/
      '';
    in
    {
      environment.systemPackages = [ initData dumpData ];

      systemd.services.syncData = {
        description = "backup & restore";
        serviceConfig.Type = "oneshot";
        serviceConfig.RemainAfterExit = true;
        wantedBy = [ "multi-user.target" ];
        script = ''
          if ! test -e ${datadir}/initData; then
            mkdir -p ${datadir}/initData
            mkdir -p ${datadir}/dumps/forgejo
            mkdir -p ${datadir}/repositories
            mkdir -p ${datadir}/www
            chown -R ${user} ${datadir}
            chmod -R 0755 ${datadir}
          fi
        '';
      };
    };
}
