# nginx + php-fpm, and the static/proxy virtual hosts
{
  flake.modules.nixos.rhumbs =
    { config, pkgs, ... }:
    let
      wwwUser = "www-data";
      wwwGroup = "www-data";
      fcgiSocket = config.services.phpfpm.pools.nginx.socket;
      secrets = import ./_secrets.nix;

      # single page sites
      staticSite =
        { root, logName ? null }:
        {
          enableACME = true;
          forceSSL = true;
          inherit root;
          extraConfig = ''
            location / {
              try_files $uri $uri/ /index.html;
            }
          ''
          + (
            if logName == null then
              ""
            else
              ''
                error_log /var/log/nginx/${logName}_error.log;
                access_log /var/log/nginx/${logName}_access.log;
              ''
          );
        };
    in
    {
      networking.firewall.allowedTCPPorts = [ 80 443 ];

      security.acme = {
        defaults.email = "henri.bourcereau@gmail.com";
        acceptTerms = true;
      };

      # Need a www-data user for our services.
      users.users.${wwwUser} = {
        uid = 33;
        group = wwwGroup;
        home = "/var/www";
        createHome = true;
        useDefaultShell = true;
      };
      users.groups.${wwwGroup}.gid = 33;

      services.phpfpm.phpOptions = {
        sendmail_path = "/run/current-system/sw/bin/sendmail -t -i";
        "date.timezone" = "Europe/Paris";
      };

      services.phpfpm.pools.nginx = {
        user = wwwUser;
        settings = {
          "listen.owner" = wwwUser;
          "listen.group" = wwwGroup;
          "listen.mode" = "0660";
          "pm" = "dynamic";
          "pm.max_children" = 75;
          "pm.start_servers" = 10;
          "pm.min_spare_servers" = 5;
          "pm.max_spare_servers" = 20;
          "pm.max_requests" = 500;
        };
      };

      # parce que la méthode classique ne fonctionne pas ?
      security.acme.certs."srv.rhumbs.fr".extraDomainNames = [ "misc.rhumbs.fr" "code.rhumbs.fr" ];
      security.acme.certs."bourcereau.fr".extraDomainNames = [ "mamie.bourcereau.fr" "mamy.bourcereau.fr" ];

      services.nginx = {
        enable = true;
        user = wwwUser;
        group = wwwGroup;
        recommendedTlsSettings = true;
        recommendedOptimisation = true;
        recommendedGzipSettings = true;
        recommendedProxySettings = true;
        appendHttpConfig = ''
          charset utf-8;
          source_charset utf-8;

          upstream phpfcgi {
              server unix:${fcgiSocket};
          }

          # Pour wordpress multisites :
          map $http_host $blogid {
              default       -999;
              #Ref: http://wordpress.org/extend/plugins/nginx-helper/
              #include /var/www/wordpress/wp-content/plugins/nginx-helper/map.conf ;
          }
        '';

        virtualHosts = {
          "srv.rhumbs.fr" = {
            enableACME = true;
            forceSSL = true;
            serverAliases = [ "rhumbs.fr" ];
            root = "/var/www/public/";
            default = true;
            locations."/".index = "index.html";
          };

          # Poor man's Ngrok (cf. https://jerrington.me/posts/2019-01-29-self-hosted-ngrok.html)
          "tunnel.rhumbs.fr" =
            let
              err502page = "/502.html";
            in
            {
              forceSSL = true;
              enableACME = true;
              locations."/" = {
                proxyPass = "http://localhost:3333/";
                extraConfig = ''
                  error_page 502 ${err502page};
                  proxy_set_header X-Real-IP $remote_addr;
                  proxy_set_header Host $host;
                  proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
                  proxy_set_header X-Forwarded-Proto https;
                  proxy_redirect off;
                '';
              };
              locations."${err502page}".root = pkgs.writeTextDir err502page ''
                <h1>502 Bad Gateway</h1>
                <div>
                  No active ssh tunnel.
                </div>
                <div>
                  To expose a web site running on the <b>8888</b> port of the local machine, execute :
                  <pre>ssh -N -R 3333:localhost:8888 rhumbs.fr</pre>
                </div>
              '';
            };

          # forgejo, cf. forgejo.nix
          "code.rhumbs.fr" = {
            enableACME = true;
            forceSSL = true;
            locations."/".proxyPass = "http://localhost:3000/";
          };

          # radicale, cf. configuration.nix
          "caldav.rhumbs.fr" = {
            forceSSL = true;
            enableACME = true;
            locations."/" = {
              proxyPass = "http://localhost:5232/";
              extraConfig = ''
                proxy_set_header  X-Script-Name /;
                proxy_set_header  X-Forwarded-For $proxy_add_x_forwarded_for;
                proxy_pass_header Authorization;
                proxy_headers_hash_max_size 512;
                proxy_headers_hash_bucket_size 128;
              '';
            };
          };

          "bourcereau.fr" = {
            enableACME = true;
            forceSSL = true;
            serverAliases = [ "www.bourcereau.fr" ];
            root = "/var/www/bourcereau/www/";
            extraConfig = ''
              location / {
                index index.html index.php;
              }

              location ~ (^/php/|\.php$) {
                try_files $uri =404;
                # this links to the defined upstream in 'appendHttpConfig'
                fastcgi_pass phpfcgi;
                fastcgi_index index.php;

                include ${pkgs.nginx}/conf/fastcgi_params;
                fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
                fastcgi_param DOCUMENT_ROOT $document_root;

                error_log /var/log/nginx/bourcereau_error.log;
                access_log /var/log/nginx/bourcereau_access.log;
              }
            '';
          };

          "mamie.bourcereau.fr" = staticSite {
            root = "/var/www/mamie.bourcereau.fr/";
            logName = "mamie";
          } // { basicAuth = secrets.basicAuth.mamie; };

          "mamy.bourcereau.fr" = staticSite {
            root = "/var/www/mamy.bourcereau.fr/";
          } // { basicAuth = secrets.basicAuth.mamy; };

          "misc.rhumbs.fr" = staticSite {
            root = "/var/www/misc.rhumbs.fr/";
            logName = "misc";
          } // {
            # shares the srv.rhumbs.fr certificate (cf. security.acme.certs above)
            enableACME = false;
            useACMEHost = "srv.rhumbs.fr";
          };
        };
      };
    };
}
