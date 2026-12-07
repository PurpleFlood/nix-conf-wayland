# OSINT : renseignement en sources ouvertes (Open Source Intelligence).
# Quatre catégories activables ensemble ou séparément :
#
#   rice.osint.enable = true;          # active les 4 catégories d'un coup
#   rice.osint.people = true;          # recherche de personnes et réseaux sociaux
#   rice.osint.infra = true;           # reconnaissance d'infrastructure (domaines, IP, DNS)
#   rice.osint.data = true;            # collecte et analyse de données (métadonnées, e-mails)
#   rice.osint.frameworks = true;      # frameworks OSINT tout-en-un
#
# Tous les outils sont légers (CLI) : tourne sans problème sur le R400.
#
# Combinaison typique :
#   R400 : rice.osint.enable = true  (tout, c'est sa vocation)
#   T470 : rice.osint.infra + data  (en complément du pentest)
#
# Paquets NON disponibles dans nixpkgs (installer manuellement) :
#   pip install metagoofil spiderfoot
#   go install github.com/sundowndev/phoneinfoga/v2/cmd/phoneinfoga@latest
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.rice.osint;
  anyEnabled = cfg.enable || cfg.people || cfg.infra || cfg.data || cfg.frameworks;
in
{
  options.rice.osint = {
    enable = lib.mkEnableOption "OSINT complet (active les 4 catégories)";
    people = lib.mkEnableOption "OSINT personnes et réseaux sociaux";
    infra = lib.mkEnableOption "OSINT infrastructure (domaines, IP, DNS)";
    data = lib.mkEnableOption "OSINT collecte et analyse de données";
    frameworks = lib.mkEnableOption "frameworks OSINT tout-en-un";
  };

  config = lib.mkMerge [

    # ─── Personnes et réseaux sociaux ──────────────────────────────────────
    # Recherche de comptes, pseudonymes, e-mails associés à une personne.
    (lib.mkIf (cfg.enable || cfg.people) {
      environment.systemPackages = with pkgs; [
        sherlock          # recherche de pseudonyme sur 400+ réseaux sociaux
        maigret           # comme Sherlock mais sur 3000+ sites, dossier complet
        holehe            # vérifie si un e-mail est inscrit sur des sites (sans alerte)
        sn0int            # framework OSINT modulaire (réseaux sociaux, infra, images)
        socialscan        # vérifie la disponibilité d'un pseudo/e-mail sur les plateformes
      ];
    })

    # ─── Infrastructure (domaines, IP, DNS) ────────────────────────────────
    # Cartographie de l'infrastructure d'une cible : domaines, sous-domaines,
    # IP, certificats, technologies utilisées.
    (lib.mkIf (cfg.enable || cfg.infra) {
      environment.systemPackages = with pkgs; [
        amass             # cartographie de surface d'attaque (sous-domaines, ASN)
        theharvester      # récolte d'e-mails, sous-domaines depuis les moteurs
        dnsenum           # énumération DNS (sous-domaines, transferts de zone)
        dnsrecon          # reconnaissance DNS avancée
        fierce            # scan DNS brute-force de sous-domaines
        whois             # requêtes WHOIS (propriétaire d'un domaine/IP)
        nmap              # scan de ports et services (fingerprinting)
        masscan           # scan de ports ultra-rapide
        wafw00f           # détection de WAF
        whatweb           # fingerprinting de technologies web
        sslscan           # test des suites TLS/SSL
        nuclei            # scan de vulnérabilités avec templates
        httpx             # probe HTTP rapide (statut, titre, tech)
        subfinder         # découverte de sous-domaines passif (APIs)
      ];
    })

    # ─── Collecte et analyse de données ────────────────────────────────────
    # Métadonnées, e-mails, téléphones, images, documents.
    (lib.mkIf (cfg.enable || cfg.data) {
      environment.systemPackages = with pkgs; [
        exiftool          # lecture/écriture de métadonnées (images, PDF, documents)
        exiv2             # métadonnées EXIF (images)
        exifprobe         # analyse détaillée des métadonnées d'images
        mediainfo         # métadonnées de fichiers audio/vidéo
        pdf-parser        # analyse de la structure interne de PDF
        yara              # détection par règles (signatures personnalisées)
        binwalk           # analyse de firmwares et fichiers embarqués
        stegseek          # détection de stéganographie (messages cachés dans les images)
        foremost          # récupération de fichiers par en-têtes (carving)
        hashdeep          # hashing récursif (vérification d'intégrité)
        # metagoofil      # PAS dans nixpkgs — pip install metagoofil
        # phoneinfoga     # PAS dans nixpkgs — go install github.com/sundowndev/phoneinfoga/v2/cmd/phoneinfoga@latest
      ];
    })

    # ─── Frameworks tout-en-un ─────────────────────────────────────────────
    # Outils qui combinent plusieurs sources et automatisent la collecte.
    (lib.mkIf (cfg.enable || cfg.frameworks) {
      environment.systemPackages = with pkgs; [
        maltego           # analyse de liens visuels (personnes, domaines, infra)
        recon-ng          # framework de reconnaissance (modules, API, base de données)
        bbot              # OSINT automation pour hackers (récursif, moderne)
        theharvester      # aussi utilisable comme framework (multiples sources)
        # spiderfoot      # PAS dans nixpkgs — pip install spiderfoot
      ];
    })
  ];
}
