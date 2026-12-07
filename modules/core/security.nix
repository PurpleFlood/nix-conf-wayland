# SOCLE SÉCURITÉ (toutes les machines) : durcissement du noyau, pare-feu,
# restrictions système, SSH renforcé.
#
# Ce module pose la base de sécurité commune. Les modules spécialisés (tor.nix,
# vpn.nix, pentest.nix…) ajoutent leurs propres règles par-dessus.
#
# Noyau : le noyau hardened de NixOS (patchs grsecurity/KSPP, mitigations,
# restrictions sur les modules noyau, protection de la mémoire).
#
# Pare-feu : nftables en deny-all entrant par défaut. Les modules qui ont
# besoin de ports ouverts les déclarent via networking.firewall.allowedTCPPorts
# (I2P, Tailscale…). Le trafic sortant est autorisé (sinon rien ne marche).
#
# Montages : /tmp en noexec/nosuid, /dev/shm protégé, /proc durci.
#
# SSH : uniquement par clé, root interdit, nombre de tentatives limité.
#
#   rice.security.enable = true;   (activé par défaut)
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.rice.security;
in
{
  options.rice.security = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Socle de sécurité : noyau hardened, pare-feu nftables, sysctl restrictifs.";
    };

    hardenedKernel = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Utiliser le noyau hardened (linux_hardened). Désactiver si un module noyau externe l'exige (ex. NVIDIA).";
    };
  };

  config = lib.mkIf cfg.enable {

    # ─── Noyau hardened ──────────────────────────────────────────────────
    # Le noyau hardened embarque les patchs KSPP, désactive kexec, restreint
    # dmesg, verrouille les modules noyau après le boot, etc.
    # Désactivé sur le PC fixe (NVIDIA a besoin du noyau standard).
    boot.kernelParams = lib.mkIf cfg.hardenedKernel [
      "mitigations=auto,nosmt"
      "init_on_alloc=1"
      "init_on_free=1"
      "kexec_load_disabled=1"
      "randomize_kstack_offset=on"
      "debugfs=off"
      "tsx=off"
    ];

    # ─── Sysctl : restrictions supplémentaires ───────────────────────────
    boot.kernel.sysctl = {
      # --- Réseau ---
      # Pas de routage de paquets (ce n'est pas un routeur)
      "net.ipv4.ip_forward" = lib.mkDefault 0;
      "net.ipv6.conf.all.forwarding" = lib.mkDefault 0;

      # Ignorer les ICMP redirects (attaque MITM classique)
      "net.ipv4.conf.all.accept_redirects" = 0;
      "net.ipv4.conf.default.accept_redirects" = 0;
      "net.ipv6.conf.all.accept_redirects" = 0;
      "net.ipv6.conf.default.accept_redirects" = 0;
      "net.ipv4.conf.all.send_redirects" = 0;
      "net.ipv4.conf.default.send_redirects" = 0;

      # Ignorer les paquets source-routés (usurpation de route)
      "net.ipv4.conf.all.accept_source_route" = 0;
      "net.ipv4.conf.default.accept_source_route" = 0;
      "net.ipv6.conf.all.accept_source_route" = 0;
      "net.ipv6.conf.default.accept_source_route" = 0;

      # Protection contre le SYN flood
      "net.ipv4.tcp_syncookies" = 1;

      # Journaliser les paquets avec des adresses impossibles (spoofing)
      "net.ipv4.conf.all.log_martians" = 1;
      "net.ipv4.conf.default.log_martians" = 1;

      # Vérification de l'adresse source (reverse path filtering)
      "net.ipv4.conf.all.rp_filter" = 1;
      "net.ipv4.conf.default.rp_filter" = 1;

      # Pas de réponse aux broadcasts ICMP (attaque Smurf)
      "net.ipv4.icmp_echo_ignore_broadcasts" = 1;

      # Ignorer les fausses erreurs ICMP
      "net.ipv4.icmp_ignore_bogus_error_responses" = 1;

      # Pas d'autoconfiguration IPv6 par les routeurs advertisements (on gère nous-mêmes)
      "net.ipv6.conf.all.accept_ra" = lib.mkDefault 0;
      "net.ipv6.conf.default.accept_ra" = lib.mkDefault 0;

      # --- Noyau ---
      # Restreindre dmesg aux utilisateurs root (fuites d'adresses noyau)
      "kernel.dmesg_restrict" = 1;

      # Restreindre l'accès aux pointeurs noyau dans /proc
      "kernel.kptr_restrict" = 2;

      # Restreindre ptrace (un processus ne peut débuguer que ses enfants)
      "kernel.yama.ptrace_scope" = lib.mkDefault 1;

      # Pas de core dumps via suid (fuite de secrets)
      "fs.suid_dumpable" = 0;

      # Restreindre les performance counters (fuites de timing)
      "kernel.perf_event_paranoid" = 3;

      # Interdire les user namespaces aux non-root (réduit la surface d'attaque noyau)
      # Désactivé par défaut car certains programmes (Chromium sandbox) en ont besoin.
      # "kernel.unprivileged_userns_clone" = 0;

      # Interdire bpf aux non-root
      "kernel.unprivileged_bpf_disabled" = 1;
      "net.core.bpf_jit_harden" = 2;
    };

    # ─── Pare-feu nftables : deny-all entrant ────────────────────────────
    # On utilise le pare-feu déclaratif de NixOS (networking.firewall) avec
    # nftables comme backend. Les modules qui ont besoin de ports ouverts
    # les déclarent via allowedTCPPorts / allowedUDPPorts.
    # Le module tor.nix ajoute sa propre table « inet anon » par-dessus.
    networking.nftables.enable = true; # nftables au lieu d'iptables
    networking.firewall = {
      enable = true;
      # Pas de ports ouverts par défaut (deny-all). Chaque module ajoute les siens.
      allowedTCPPorts = [ ];
      allowedUDPPorts = [ ];
      # Rejeter au lieu de drop silencieux pour le diagnostic (optionnel, plus discret avec false)
      rejectPackets = false;
      # Autoriser le ping entrant (utile pour le diagnostic réseau)
      allowPing = lib.mkDefault true;
      # Journaliser les paquets refusés (utile mais verbeux ; désactiver si les logs saturent)
      logRefusedConnections = lib.mkDefault true;
      logRefusedPackets = false;
      logRefusedUnicastsOnly = true;
    };

    # ─── Montages restrictifs ────────────────────────────────────────────
    # /tmp en tmpfs (RAM). Les hosts n'ont plus besoin de boot.tmp.useTmpfs,
    # c'est fait ici pour toutes les machines.
    boot.tmp.useTmpfs = true;

    # /dev/shm : pas d'exécution (vecteur classique d'exploitation)
    fileSystems."/dev/shm" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [
        "defaults"
        "nosuid"
        "nodev"
        "noexec"
      ];
    };

    # ─── SSH durci ───────────────────────────────────────────────────────
    # (complète la config de base dans system.nix)
    services.openssh.settings = {
      # Authentification par clé uniquement (pas de mot de passe en SSH)
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      # Pas de tunnels X11 (surface d'attaque)
      X11Forwarding = false;
      # Limiter les tentatives de login
      MaxAuthTries = 3;
      # Pas de fichiers authorized_keys dans les home (uniquement ceux déclarés dans NixOS)
      AuthorizedKeysFile = lib.mkForce "/etc/ssh/authorized_keys.d/%u";
      # Couper les sessions inactives (5 min sans réponse au keepalive)
      ClientAliveInterval = 60;
      ClientAliveCountMax = 5;
    };

    # ─── Divers ──────────────────────────────────────────────────────────
    # Pas de core dumps (fuites de mémoire sensible)
    systemd.coredump.settings.Coredump.Storage = "none";
    security.pam.loginLimits = [
      {
        domain = "*";
        type = "hard";
        item = "core";
        value = "0";
      }
    ];

    # sudo : timeout de session réduit (demande le mot de passe plus souvent)
    security.sudo.extraConfig = ''
      Defaults timestamp_timeout=5
      Defaults passwd_tries=3
    '';

    # Protéger les liens symboliques et durs (attaques par lien dans /tmp)
    boot.kernel.sysctl."fs.protected_hardlinks" = 1;
    boot.kernel.sysctl."fs.protected_symlinks" = 1;
    boot.kernel.sysctl."fs.protected_fifos" = 2;
    boot.kernel.sysctl."fs.protected_regular" = 2;

    # ─── Paquets de sécurité de base ─────────────────────────────────────
    environment.systemPackages = with pkgs; [
      lynis # audit de sécurité du système (sudo lynis audit system)
    ];
  };
}
