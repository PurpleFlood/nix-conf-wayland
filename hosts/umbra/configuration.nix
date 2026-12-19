# UMBRA : machine virtuelle OSINT + pentest, sur le PC fixe.
#
# Une machine à part entière, comme le T470 ou le R400 : même socle, même
# bureau (niri + Noctalia), mais elle ne tourne qu'en VM. Rien n'est partagé
# avec l'hôte (pas de /nix/store commun, pas de dossier partagé).
#
# Construction / mise à jour (sur le PC) :   umbra-image
#   → construit l'image disque depuis ce dépôt et la place dans
#     /var/lib/libvirt/images/umbra.qcow2 (réseau libvirt « umbra », interface
#     umbra0 : voir modules/umbra.nix). La première fois, on l'importe dans
#     virt-manager ; ensuite il suffit de relancer umbra-image (la VM repart
#     de zéro avec la nouvelle config).
#
# Tor : c'est la VM qui décide, l'hôte ne fait que laisser sortir le trafic.
#   sudo anon start   → tout le trafic de la VM passe par Tor
#   sudo anon stop    → retour au réseau normal
{ config, lib, modulesPath, ... }:

{
  imports = [
    # Pilotes virtio (disque, réseau, carte graphique, entropie…)
    (modulesPath + "/profiles/qemu-guest.nix")
  ];

  # ─── Modules et réglages du rice ───────────────────────────────────────
  rice = {
    keyboard = "fr";
    terminal = "ghostty";
    shell = "noctalia";

    # Mode anonyme à la demande (commande anon, Tor Browser, torsocks).
    # Pas d'accès direct au réseau local en mode anonyme : tout passe par Tor.
    tor = {
      enable = true;
      allowLan = false;
    };

    # DNS fourni par le réseau umbra (et par Tor quand anon est actif) :
    # pas de DNS chiffré vers Cloudflare depuis la VM.
    encryptedDns.enable = false;

    # ── OSINT : les 4 catégories (outils du R400) ──────────────────────
    osint.enable = true;

    # ── Pentest : toutes les catégories (outils du T470) ───────────────
    # wireless : demande de passer une clé Wi-Fi USB à la VM (virt-manager →
    # Ajouter un matériel → Périphérique USB hôte).
    pentest = {
      recon = true;
      web = true;
      exploit = true;
      wireless = true;
      passwords = true;
      reversing = true;
      forensics = true;
      postexploit = true;
    };
  };

  # ─── Session : connexion automatique ───────────────────────────────────
  # L'image est reconstruite à chaque mise à jour (mot de passe remis à
  # « nixos ») : on entre directement dans niri au démarrage de la VM.
  # Le mot de passe reste demandé pour sudo et l'écran de verrouillage.
  services.greetd.settings.initial_session = {
    command = "niri-session";
    user = config.rice.user;
  };

  # ─── Cloisonnement ─────────────────────────────────────────────────────
  # Aucun accès entrant : pas de SSH, pas d'annonce sur le réseau local.
  services.openssh.enable = lib.mkForce false;
  services.avahi.enable = lib.mkForce false;
  hardware.bluetooth.enable = lib.mkForce false;

  # ─── Outils invité (virt-manager) ──────────────────────────────────────
  services.qemuGuest.enable = true; # extinction propre, infos pour l'hôte
  services.spice-vdagentd.enable = true; # taille d'écran suivant la fenêtre

  # ─── Disque et démarrage ───────────────────────────────────────────────
  # L'image (system.build.images.qemu) fournit son propre GRUB (BIOS) et le
  # système de fichiers « nixos », agrandi automatiquement au démarrage.
  # Valeurs de secours, de priorité plus faible, pour que la machine reste
  # évaluable hors image (nixos-rebuild build .#umbra).
  boot.loader.grub = {
    enable = lib.mkOverride 1200 true;
    devices = lib.mkOverride 1200 [ "/dev/vda" ];
  };
  fileSystems."/" = lib.mkOverride 1200 {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  system.stateVersion = "26.05";
}
