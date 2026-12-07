# DNS CHIFFRÉ (toutes les machines) : les recherches de noms (youtube.com…)
# partent en HTTPS vers FDN et Cloudflare (DNS over HTTPS), via dnscrypt-proxy
# qui écoute en local (127.0.0.1). Personne en chemin (box, opérateur, réseau
# public) ne peut les lire ni les falsifier.
#
# FDN (French Data Network) est une association française qui défend la
# neutralité du net. Ses résolveurs ne filtrent pas et ne journalisent pas.
# Cloudflare sert de secours rapide si FDN est injoignable.
#
# Les serveurs sont donnés avec leur adresse IP (« stamps ») : aucun besoin du
# DNS classique pour démarrer.
#
# Réseau de la maison (rice.homeNetwork) : les noms de tes domaines locaux
# (private.homeNetwork.domains) sont demandés à ton serveur DNS local.
#
# Pour revenir au DNS classique sur une machine : rice.encryptedDns.enable = false;
{
  config,
  lib,
  pkgs,
  private,
  ...
}:

let
  cfg = config.rice.encryptedDns;
  home = config.rice.homeNetwork.enable or false;
  homeDomains = private.homeNetwork.domains or [ ];
  homeDns = private.homeNetwork.dns or [ ];

  # Chaque domaine local → ton serveur DNS local (plusieurs adresses : séparées par des virgules).
  forwardingRules = pkgs.writeText "dnscrypt-forwarding-rules.txt" (
    lib.concatMapStringsSep "\n" (d: "${d} ${lib.concatStringsSep "," homeDns}") homeDomains + "\n"
  );
in
{
  options.rice.encryptedDns.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Recherches DNS chiffrées (DNS over HTTPS, FDN + Cloudflare) via dnscrypt-proxy.";
  };

  config = lib.mkIf cfg.enable {
    services.dnscrypt-proxy = {
      enable = true;
      upstreamDefaults = false; # config complète ci-dessous, sans listes à télécharger
      settings = {
        listen_addresses = [
          "127.0.0.1:53"
          "[::1]:53"
        ];

        # ── Priorité : FDN d'abord, Cloudflare en secours ────────────────
        # dnscrypt-proxy teste la latence et choisit le plus rapide parmi
        # les deux meilleurs (lb_strategy = p2). FDN, plus proche (France),
        # est en général le plus rapide. Si FDN tombe, Cloudflare prend le relais.
        server_names = [
          "fdn-ns0"
          "fdn-ns1"
          "cloudflare"
          "cloudflare-2"
        ];

        # DNS over HTTPS, adresse IP comprise (pas de DNS classique au démarrage).
        # Stamps générés pour DoH (protocole 0x02), DNSSEC + no-logs.
        #
        # FDN :  https://ns0.fdn.fr/dns-query  (80.67.169.12)
        #        https://ns1.fdn.fr/dns-query  (80.67.169.40)
        # CF  :  https://cloudflare-dns.com/dns-query  (1.1.1.1 / 1.0.0.1)
        static = {
          fdn-ns0.stamp = "sdns://AgMAAAAAAAAADDgwLjY3LjE2OS4xMgAKbnMwLmZkbi5mcgovZG5zLXF1ZXJ5";
          fdn-ns1.stamp = "sdns://AgMAAAAAAAAADDgwLjY3LjE2OS40MAAKbnMxLmZkbi5mcgovZG5zLXF1ZXJ5";
          cloudflare.stamp = "sdns://AgMAAAAAAAAABzEuMS4xLjEAEmNsb3VkZmxhcmUtZG5zLmNvbQovZG5zLXF1ZXJ5";
          cloudflare-2.stamp = "sdns://AgMAAAAAAAAABzEuMC4wLjEAEmNsb3VkZmxhcmUtZG5zLmNvbQovZG5zLXF1ZXJ5";
        };

        doh_servers = true;
        dnscrypt_servers = false;
        ipv4_servers = true;
        ipv6_servers = false;

        lb_strategy = "p2"; # le plus rapide des deux meilleurs

        cache = true;
        cache_size = 4096; # entrées en cache (défaut 512, augmenté pour le pentest)
        cache_min_ttl = 600; # 10 min minimum : réduit le trafic DNS
        cache_max_ttl = 86400; # 24 h maximum

        timeout = 5000;
        ignore_system_dns = true;

        # Seulement utilisés si un serveur était donné par son nom (pas le cas ici,
        # les stamps contiennent déjà l'IP). Gardés en fallback prudent.
        bootstrap_resolvers = [
          "80.67.169.12:53"
          "1.1.1.1:53"
        ];
      }
      // lib.optionalAttrs (home && homeDomains != [ ] && homeDns != [ ]) {
        forwarding_rules = "${forwardingRules}";
      };
    };

    # Toutes les recherches passent par dnscrypt-proxy (NetworkManager ne touche plus au DNS).
    networking.nameservers = lib.mkForce [
      "127.0.0.1"
      "::1"
    ];
    networking.networkmanager.dns = lib.mkForce "none";
  };
}
