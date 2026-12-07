# Shaarli links management (links.rhumbs.fr)
# local module: nixpkgs has a `shaarli` package but no `services.shaarli` module
let
  secrets = import ./_secrets.nix;

  shaarliModule =
    { config, lib, pkgs, ... }:
    let
      inherit (lib) mkEnableOption mkOption mkIf types;
      cfg = config.services.shaarli;
      datadir = "/var/lib/shaarli";
      configfile = pkgs.writeText "shaarli_config.json.php" ''
    <?php /*
       {
           "credentials": {
               "login": "${cfg.login}",
               "hash": "${cfg.hash}",
               "salt": "${cfg.salt}"
           },
           "resource": {
               "data_dir": "${datadir}",
               "datastore": "${datadir}/datastore.php",
               "config": "${datadir}/config.json.php",
               "ban_file": "${datadir}/ipbans.php",
               "updates": "${datadir}/updates.txt",
               "log": "${datadir}/log.txt",
               "update_check": "${datadir}/lastupdatecheck.txt",
               "raintpl_tmp": "${datadir}/tmp",
               "thumbnails_cache": "${datadir}/cache",
               "page_cache": "${datadir}/pagecache",
               "history": "${datadir}/data/history"
           },
           "updates": {
               "check_updates": false,
               "check_updates_branch": "latest",
               "check_updates_interval": 86400
           },
           "security": {
               "markdown_escape": true
           },
           "api": {
               "enabled": true,
               "secret": "${cfg.api_secret}"
           }
       }
    */ ?>
        '';
        configPrefix = lib.removeSuffix ".json.php" configfile;
    in
    {
      options = {
      services.shaarli = {
        enable = mkEnableOption "shaarli";
    
        virtualHost = mkOption {
          type = types.nullOr types.str;
          default = "shaarli";
          description = ''
              Name of the nginx virtualhost to use and setup. If null, do not setup any virtualhost.
          '';
        };
        login = mkOption {
          type = types.str;
          default = "admin";
          description = ''
                Authentication login used to connect to Shaarli.
          '';
        };
        hash = mkOption {
          type = types.str;
          default = "";
          description = ''
                Hashed password
          '';
        };
        salt = mkOption {
          type = types.str;
          default = "";
          description = ''
                Salt
          '';
        };
        api_secret = mkOption {
          type = types.str;
          default = "";
          description = ''
                Api secret
          '';
        };
      };
      };
      config = mkIf cfg.enable {
    
        services.nginx.virtualHosts."${cfg.virtualHost}" = mkIf (cfg.virtualHost != null) {
          root = "${pkgs.shaarli}/";
          extraConfig = ''
            location ~ (\.png|\.js|\.woff|\.ttf|\.css) {
              try_files $uri =404;
            }
            location / {
            try_files $uri /index.php$is_args$args;
    
            # this links to the defined upstream in 'appendHttpConfig'
            fastcgi_pass phpfcgi;
            fastcgi_index index.php;
    
            include ${pkgs.nginx}/conf/fastcgi_params;
            fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
            fastcgi_param DOCUMENT_ROOT $document_root;
            fastcgi_param SHAARLI_CONFIG  "${datadir}/shaarli_config";
    
            error_log /var/log/nginx/links_error.log;
            }
          '';
        };
    
        systemd.services.shaarli = {
          description = "Shaarli links sharing web app";
          serviceConfig.Type = "oneshot";
          serviceConfig.RemainAfterExit = true;
          wantedBy = [ "multi-user.target" ];
          script = ''
            if ! test -e ${datadir}; then
              mkdir -m 0755 -p ${datadir}
              chown "www-data.www-data" ${datadir}
            fi
            cp ${configfile} ${datadir}/shaarli_config.json.php
            chown "www-data.www-data" ${datadir}/shaarli_config.json.php
          '';
        };
      };
    };
in
{
  flake.modules.nixos.rhumbs = {
    imports = [ shaarliModule ];
    services.shaarli = {
      enable = true;
      virtualHost = "links.rhumbs.fr";
      inherit (secrets.shaarli) login hash salt api_secret;
    };
  };
}
