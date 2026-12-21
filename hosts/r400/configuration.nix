# THINKPAD R400 : machine légère (Core 2 Duo, 3 Go, GMA 4500).
# OSINT + pentest léger, sécurité maximale, ultra-léger.
{ lib, ... }:

{
  imports = [ ./hardware-configuration.nix ]; # généré à l'installation

  # ─── Profil et modules du rice ─────────────────────────────────────────
  rice = {
    # Sway : rice léger adapté des dotfiles Gentoo (Ayu Dark, Waybar, Wofi).
    profile = "sway";

    dev = {
      enable = true;
      aiAgents = false; # Claude Code / opencode : pas d'AVX sur le Core 2 Duo
    };
    vpn.enable = true;
    tor.enable = true;
    homeNetwork.enable = true;
    # MAC aléatoire à chaque connexion (café, bibliothèque, gare…).
    macRandomization = true;

    # ── OSINT : vocation principale du R400 ────────────────────────────
    osint.enable = true; # les 4 catégories (tout est léger, CLI)

    # ── Pentest : reconnaissance seule (outils légers pour le Core 2 Duo)
    pentest.recon = true;
  };

  # SSH : désactivé par défaut (l'activer manuellement avec systemctl pour
  # les mises à jour à distance depuis le PC fixe).
  systemd.services.sshd.wantedBy = lib.mkForce [ ];
  # Bluetooth : pas d'usage sur cette machine, identifiant en moins.
  hardware.bluetooth.enable = lib.mkForce false;

  # BIOS classique (pas d'UEFI) : GRUB sur le disque entier.
  boot.loader.grub = {
    enable = true;
    device = "/dev/disk/by-id/ata-M4-CT128M4SSD2_00000000114803222595";
    configurationLimit = 5;
  };

  hardware.cpu.intel.updateMicrocode = true;

  # Peu de RAM : plus de mémoire compressée (zram et earlyoom sont dans la base).
  zramSwap.memoryPercent = 50;

  # Petit disque : ménage plus fréquent.
  nix.gc.options = "--delete-older-than 7d";

  # IPv6 désactivé (comme sur le Gentoo R400).
  networking.enableIPv6 = false;

  # Ajout du disque dans le caddy
  fileSystems."/home/asap/data" = {
    device = "/dev/disk/by-label/data";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  system.stateVersion = "26.05";
}
