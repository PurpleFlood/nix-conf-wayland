# THINKPAD T470 : ce qui est propre à cette machine + les modules allumés.
# Le socle vient de modules/core, le rice du profil niri (modules/profiles/niri + home/).
{ lib, ... }:

{
  imports = [
    # Disques et modules de démarrage, générés à l'installation du T470.
    ./hardware-configuration.nix
  ];

  # ─── Modules et réglages du rice ───────────────────────────────────────
  rice = {
    keyboard = "us"; # clavier physique en QWERTY
    terminal = "ghostty";
    shell = "noctalia"; # Dux Modular Shell
    tailscale.enable = true;
    apps.enable = true;
    dev.enable = true;
    # music : coupée sur le T470 (sur le PC fixe uniquement)
    virtualisation.enable = true;
    zen.enable = true;
    searxng.enable = true;
    # i2p.enable = true;
    tor.enable = true;
    vpn.enable = true;
    activitywatch.enable = true;
    homeNetwork.enable = true;
    macRandomization = true;

    # ── Pentest : toutes les catégories ─────────────────────────────────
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

    # ── OSINT : infra et données (en complément du pentest) ────────────
    osint = {
      infra = true;
      data = true;
    };
  };

  # SSH installé mais pas démarré au boot.
  # Pour l'activer ponctuellement : sudo systemctl start sshd
  systemd.services.sshd.wantedBy = lib.mkForce [ ];

  # ─── Démarrage : Limine (thème et fond appliqués par Stylix) ────────────
  boot.loader.limine = {
    enable = true;
    maxGenerations = 10; # entrées dans le menu
    enableEditor = false; # empêche de modifier les entrées au démarrage
  };
  boot.loader.efi.canTouchEfiVariables = true;
  # boot.tmp.useTmpfs géré par le socle sécurité (modules/core/security.nix)

  rice.security.hardenedKernel = false;

  # on supprime les builds plus vieux de 3 jours
  nix.gc.options = "--delete-older-than 3d";
  # Version de la PREMIÈRE installation du T470 : ne pas changer.
  system.stateVersion = "26.05";
}
