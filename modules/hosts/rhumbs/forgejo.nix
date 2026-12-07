# Git forge, cf. the code.rhumbs.fr vhost in nginx.nix
{
  flake.modules.nixos.rhumbs.services.forgejo = {
    enable = true;
    repositoryRoot = "/var/forgejo/repositories";
    settings = {
      service.DISABLE_REGISTRATION = true;
      server = {
        ROOT_URL = "https://code.rhumbs.fr/";
        LANDING_PAGE = "explore";
        HTTP_PORT = 3000;
      };
    };
  };
}
