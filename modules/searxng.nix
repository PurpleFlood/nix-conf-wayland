# SearXNG : moteur de recherche local, sur http://localhost:8889.
# Devient le moteur par défaut de Firefox et Zen quand il est actif.
#
#   rice.searxng.enable = true;
{
  config,
  lib,
  pkgs-unstable,
  private,
  ...
}:

{
  options.rice.searxng.enable = lib.mkEnableOption "le moteur de recherche local SearXNG";

  config = lib.mkIf config.rice.searxng.enable {
    services.searx = {
      enable = true;
      package = pkgs-unstable.searxng;
      # Petit cache local (Valkey/Redis) : SearXNG est plus rapide avec.
      redisCreateLocally = true;

      settings = {
        server = {
          bind_address = "127.0.0.1"; # accessible seulement depuis ce PC
          port = 8889;
          secret_key = private.searxngSecretKey; # dans le dépôt privé
          limiter = false; # inutile en usage perso
          image_proxy = true; # les images passent par SearXNG (vie privée)
          outgoing.source_ips = [ "0.0.0.0" ];
        };
        search = {
          safe_search = 0;
          autocomplete = "duckduckgo";
          default_lang = "fr";
        };
        engines = [
          {
            name = "brave";
            disabled = true;
          }
          {
            name = "qwant";
            disabled = false;
          }
          {
            name = "yandex";
            disabled = false;
          }
          {
            name = "duckduckgo";
            disabled = false;
          }
        ];
        ui = {
          default_locale = "fr";
          theme_args.simple_style = "dark";
        };
      };
    };
  };
}
