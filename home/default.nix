# TON UTILISATEUR (home-manager) : le rice, importé par le profil niri.
# Chaque brique du rice a son fichier dans home/desktop/.
#
# Les modules optionnels (modules/*.nix) ajoutent leur partie utilisateur
# eux-mêmes ; les réglages propres à une machine (écrans…) sont dans
# hosts/<machine>/home.nix.
{ pkgs, private, ... }:

{
  imports = [
    ./desktop/niri.nix # compositeur : fenêtres, raccourcis, écrans
    # Barre, lanceur, notifications : desktop/shell-classic.nix ou
    # desktop/shell-noctalia.nix, choisi par le profil (option rice.shell).
    ./desktop/idle.nix # swayidle (+ gtklock côté système)
    ./desktop/services.nix # fond d'écran, presse-papiers, OSD, lumière bleue, polkit, USB
    ./desktop/theming.nix # couleurs du rice à chaud, depuis le fond d'écran (matugen)
    ./terminal.nix # foot ou Ghostty + fish, starship, zoxide, carapace
    ./neovim.nix # Neovim + AstroNvim (config dans dotfiles/nvim)
    ./tools.nix # outils de base : CLI, images, vidéo, PDF, captures
    ./browsers/firefox.nix # réglages communs : browsers/browser-common.nix
    ./browsers/librewolf.nix # LibreWolf : navigateur vie privée
  ];

  # Icônes (Stylix gère couleurs, polices et curseur, pas les icônes).
  stylix.icons = {
    enable = true;
    package = pkgs.papirus-icon-theme;
    dark = "Papirus-Dark";
    light = "Papirus-Light";
  };

  # Pas de GNOME : évite à Stylix de télécharger les sources de GNOME Shell
  stylix.targets.gnome.enable = false;

  # Identité git : dans le dépôt privé.
  programs.git = {
    enable = true;
    settings.user = private.git;
  };

  home.stateVersion = "26.05";
}
