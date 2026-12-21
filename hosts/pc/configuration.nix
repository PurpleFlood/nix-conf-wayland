# PC FIXE : ce qui est propre à cette machine (matériel) + les modules allumés.
# Le socle vient de modules/core, le rice du profil niri (modules/profiles/niri + home/) ;
# les réglages utilisateur propres au PC (écrans…) sont dans ./home.nix.
{ config, ... }:

{
  imports = [
    # Disques et modules de démarrage, générés à l'installation du PC.
    ./hardware-configuration.nix

    # Clé Wi-Fi USB Realtek (pilote morrownr, liste noire, usb-modeswitch).
    ./wifi.nix
  ];

  # ─── Modules et réglages du rice ───────────────────────────────────────
  rice = {
    terminal = "ghostty";
    shell = "noctalia"; # Dux Modular Shell (remplace Noctalia)
    greeterDisabledOutputs = [
      "DP-1"
      "HDMI-A-2"
    ]; # ReGreet seulement sur l'écran HDMI

    apps.enable = true;
    dev.enable = true;
    music.enable = true;
    gaming.enable = true;
    vr.enable = true;
    ai.enable = true;
    virtualisation.enable = true;
    zen.enable = true;
    searxng.enable = true;
    # i2p.enable = true;
    tor.enable = true;
    vpn.enable = true;
    activitywatch.enable = true;
    homeNetwork.enable = true;
    # Le noyau hardened est incompatible avec le pilote propriétaire NVIDIA.
    security.hardenedKernel = false;
    umbra.enable = true;
  };

  # Écrans, bureaux et réglages utilisateur propres au PC
  home-manager.users.${config.rice.user}.imports = [ ./home.nix ];

  # ─── Démarrage : Limine (thème et fond appliqués par Stylix) ────────────
  boot.loader.limine = {
    enable = true;
    maxGenerations = 10;
    enableEditor = false;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  # boot.tmp.useTmpfs géré par le socle sécurité (modules/core/security.nix)

  # # ─── NVIDIA RTX 3050 ───────────────────────────────────────────────────
  # services.xserver.videoDrivers = [ "nvidia" ]; # charge le pilote (aussi sous Wayland)
  # hardware.nvidia = {
  #   modesetting.enable = true; # indispensable pour Wayland
  #   open = false;
  #   nvidiaSettings = true;
  #   package = config.boot.kernelPackages.nvidiaPackages.stable;
  # };

  # ─── AMD RX 6600 XT (RDNA 2, driver amdgpu intégré au noyau) ──────────
  services.xserver.videoDrivers = [ "amdgpu" ];
  hardware.graphics.enable = true;

  # Recommandé par niri : évite que le pilote NVIDIA garde des centaines
  # de Mo de mémoire vidéo en réserve pour le compositeur.
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text =
    builtins.toJSON {
      rules = [
        {
          pattern = {
            feature = "procname";
            matches = "niri";
          };
          profile = "Limit Free Buffer Pool On Wayland Compositors";
        }
      ];
      profiles = [
        {
          name = "Limit Free Buffer Pool On Wayland Compositors";
          settings = [
            {
              key = "GLVidHeapReuseRatio";
              value = 0;
            }
          ];
        }
      ];
    };

  boot.kernelParams = [
    "iommu=pt"
  ];

  boot.kernelModules = [
    "ip_tables"
    "iptable_filter"
    "iptable_nat"
  ];

  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-id/ata-SanDisk_SD9SB8W128G_194482800554-part1";
    fsType = "ext4";
    options = [
      "defaults"
      "noatime"
      "nofail"
      "x-systemd.device-timeout=10s"
    ];
  };

  # Lien ~/data -> /mnt/data (uniquement sur le PC)
  systemd.tmpfiles.rules = [
    "L /home/asap/data - - - - /mnt/data"
  ];

  nix.gc.options = "--delete-older-than 7d";
  # Version de la PREMIÈRE installation du PC : ne pas changer.

  nixpkgs.config.permittedInsecurePackages = [
    "python3.13-python-jose-3.5.0"
  ];
  system.stateVersion = "26.05";
}
