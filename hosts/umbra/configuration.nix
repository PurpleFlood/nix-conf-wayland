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
#     virt-manager (micrologiciel UEFI, sans Secure Boot) ; ensuite il suffit
#     de relancer umbra-image (la VM repart de zéro avec la nouvelle config).
#
# C'est une image « appliance » (systemd-repart) : on ne fait pas de
# nixos-rebuild dedans, on la régénère.
#
# Tor : c'est la VM qui décide, l'hôte ne fait que laisser sortir le trafic.
#   sudo anon start   → tout le trafic de la VM passe par Tor
#   sudo anon stop    → retour au réseau normal
{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  imports = [
    # Pilotes virtio (disque, réseau, carte graphique, entropie…)
    (modulesPath + "/profiles/qemu-guest.nix")
    # Construction de l'image disque par systemd-repart (voir plus bas)
    (modulesPath + "/image/repart.nix")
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

  # ─── Disque et démarrage : image systemd-repart ─────────────────────────
  # Deux partitions : « esp » (systemd-boot + noyau en un seul fichier UKI) et
  # « root » (le système, ext4). Construites directement par mkfs, sans VM
  # intermédiaire : rapide, même avec tous les outils OSINT/pentest.
  image.repart = {
    enable = true;
    name = "umbra";
    sectorSize = 512; # le micrologiciel UEFI de QEMU (OVMF) l'exige
    partitions = {
      "00-esp" = {
        contents =
          let
            efiArch = pkgs.stdenv.hostPlatform.efiArch;
          in
          {
            "/EFI/BOOT/BOOT${lib.toUpper efiArch}.EFI".source =
              "${config.systemd.package}/lib/systemd/boot/efi/systemd-boot${efiArch}.efi";
            "/EFI/Linux/${config.system.boot.loader.ukiFile}".source =
              "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
          };
        repartConfig = {
          Type = "esp";
          Format = "vfat";
          Label = "esp";
          SizeMinBytes = "256M";
        };
      };
      "10-root" = {
        storePaths = [ config.system.build.toplevel ];
        # Liste des chemins du système, chargée dans la base de Nix au premier
        # démarrage (sinon Nix ne connaîtrait pas ce qu'il y a dans son store).
        contents."/nix-path-registration".source = "${
          pkgs.closureInfo { rootPaths = [ config.system.build.toplevel ]; }
        }/registration";
        repartConfig = {
          Type = "root";
          Format = "ext4";
          Label = "root";
          Minimize = "guess"; # taille minimale ; agrandie au 1er démarrage
        };
      };
    };
  };

  # Machine virtuelle x86_64 (pas de hardware-configuration.nix).
  nixpkgs.hostPlatform = "x86_64-linux";

  # Pas de chargeur à gérer : systemd-boot démarre le noyau (UKI) de l'image.
  boot.loader.grub.enable = false;

  # Au démarrage, la partition « root » s'étend pour remplir le disque
  # (64 Go, voir umbra-image), puis le système de fichiers suit.
  boot.initrd.systemd.repart.enable = true;
  systemd.repart.partitions."10-root".Type = "root";
  fileSystems."/" = {
    device = "/dev/disk/by-partlabel/root";
    fsType = "ext4";
    autoResize = true;
  };

  # Premier démarrage : enregistre le système dans la base de Nix.
  boot.postBootCommands = ''
    if [ -f /nix-path-registration ]; then
      ${config.nix.package.out}/bin/nix-store --load-db < /nix-path-registration
      ${config.nix.package.out}/bin/nix-env -p /nix/var/nix/profiles/system --set /run/current-system
      rm -f /nix-path-registration
    fi
  '';

  # Image remplacée à chaque mise à jour : pas de ménage automatique de Nix.
  nix.gc.automatic = lib.mkForce false;

  # Machine (ré)installée à neuf à chaque image : version actuelle de NixOS.
  system.stateVersion = "26.11";
}
