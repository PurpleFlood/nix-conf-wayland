# BUREAU DU PROFIL SWAY (côté système) : Sway, greetd, Swaylock, Thunar,
# TLP (gestion d'énergie), USBGuard (sécurité USB).
# Le thème Stylix utilise Ayu Dark statique : pas de matugen.
{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf (config.rice.profile == "sway") {
    # ─── Compositeur ─────────────────────────────────────────────────────
    programs.sway = {
      enable = true;
      wrapperFeatures.gtk = true;
    };

    # Portails XDG pour Sway (partage d'écran, sélecteur de fichiers…)
    xdg.portal = {
      enable = true;
      wlr.enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    };

    # Outils Sway disponibles partout.
    environment.systemPackages = with pkgs; [
      grim # captures d'écran
      slurp # sélection de zone
      wl-clipboard # copier-coller Wayland
      swayidle # veille automatique
      udiskie # montage USB automatique
    ];

    # ─── Écran de connexion : greetd + tuigreet ──────────────────────────
    # tuigreet : léger (texte), pas de dépendance graphique lourde.
    services.greetd = {
      enable = true;
      settings.default_session = {
        command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --cmd sway";
        user = "greeter";
      };
    };

    # ─── Verrouillage : swaylock ─────────────────────────────────────────
    security.pam.services.swaylock = { };

    # ─── Fichiers : Thunar ───────────────────────────────────────────────
    programs.thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-volman
      ];
    };
    services.gvfs.enable = true;
    services.tumbler.enable = true;

    # ─── Gestion d'énergie : TLP ─────────────────────────────────────────
    services.tlp.enable = true;
    services.power-profiles-daemon.enable = lib.mkForce false; # conflit avec TLP

    # ─── Sécurité USB : USBGuard ─────────────────────────────────────────
    services.usbguard = {
      enable = true;
      presentDevicePolicy = "apply-policy";
      insertedDevicePolicy = "apply-policy";
      presentControllerPolicy = "keep";
      IPCAllowedUsers = [
        "root"
        config.rice.admin
      ];
    };

    # ─── Thème Stylix : Ayu Dark statique ────────────────────────────────
    stylix = {
      enable = true;
      # Ayu Dark : palette personnalisée (pas de base16-scheme standard).
      override = {
        base00 = "0b0e14"; # fond
        base01 = "1e232b"; # fond plus clair
        base02 = "273747"; # sélection
        base03 = "686868"; # commentaires
        base04 = "8a9199"; # texte sombre
        base05 = "bfbdb6"; # texte principal
        base06 = "e6e1cf"; # texte clair
        base07 = "ffffff"; # blanc
        base08 = "f07178"; # rouge
        base09 = "ff8f40"; # orange
        base0A = "e6b450"; # jaune / accent
        base0B = "aad94c"; # vert
        base0C = "95e6cb"; # cyan
        base0D = "59c2ff"; # bleu
        base0E = "d2a6ff"; # violet
        base0F = "ea6c73"; # rouge foncé
      };
      # Un fond d'écran quelconque est requis par Stylix ; le vrai est géré
      # par Sway dans la config home-manager.
      image = ../../../wallpapers/wallhaven-9omgp1.jpg;
      polarity = "dark";

      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 20; # un peu plus petit : écran 1440x900
      };

      fonts = {
        monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font";
        };
        sansSerif = {
          package = pkgs.noto-fonts;
          name = "Noto Sans";
        };
        serif = {
          package = pkgs.noto-fonts;
          name = "Noto Serif";
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };
      };
      opacity = {
        terminal = 0.9; # comme ton foot.ini Gentoo (alpha=0.9)
        desktop = 0.85;
      };
    };
  };
}
