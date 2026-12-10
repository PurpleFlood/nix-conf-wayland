# LIBREWOLF : navigateur axé vie privée, basé sur Firefox.
# Les réglages viennent de browser-common.nix (partagés avec Firefox et Zen).
# Tes DONNÉES (marque-pages, historique) passent par Firefox Sync.
{ config, osConfig, ... }:

let
  common = import ./browser-common.nix {
    searxng = osConfig.rice.searxng.enable;
    activitywatch = osConfig.rice.activitywatch.enable;
  };
in
{
  programs.librewolf = {
    enable = true;
    policies = common.policies;

    profiles.${config.home.username} = {
      id = 0;
      isDefault = true;
      search = common.search;
      settings = common.settings // {
        # LibreWolf active déjà ces protections, mais on les force
        # pour être sûr qu'elles ne soient jamais désactivées.
        "privacy.resistFingerprinting" = true;
        "webgl.disabled" = true; # anti-fingerprint (désactiver si un site l'exige)
        "privacy.trackingprotection.enabled" = true;
        "privacy.resistFingerprinting.exemptedDomains" = "*.youtube.com,*.googlevideo.com";
        "network.cookie.cookieBehavior" = 4; # rejette les cookies tiers (Total Cookie Protection)
        "geo.enabled" = false; # pas de géolocalisation
        "dom.battery.enabled" = false; # masque l'état de la batterie

        # ─── Durcissement supplémentaire ───────────────────────────────
        # "dom.event.clipboardevents.enabled" = false; # les sites ne détectent pas tes copier/coller
        "network.dns.disablePrefetch" = true; # pas de requêtes DNS en avance
        "network.prefetch-next" = false; # pas de préchargement de pages
        "beacon.enabled" = false; # pas d'analytiques silencieuses en quittant une page

        # Mode sombre
        "ui.systemUsesDarkTheme" = 1;
        "browser.theme.toolbar-theme" = 0;
        "browser.theme.content-theme" = 0;
        "layout.css.prefers-color-scheme.content-override" = 1;
      };
      # # Customisation visuelle
      # userChrome = builtins.readFile ./chrome/userChrome.css;
      # userContent = builtins.readFile ./chrome/userContent.css;
    };
  };

  # Stylix ne thème pas ce navigateur : il garde son mode sombre à lui.
  stylix.targets.librewolf.enable = false;
}
