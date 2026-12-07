# RICE SWAY : home-manager pour le R400.
# Adapté des dotfiles Gentoo (github.com/PurpleFlood/gentoo-r400).
# Tout est déclaratif : Sway, Waybar, Wofi, Mako, Swaylock, Foot, ZSH.
{
  pkgs,
  private,
  ...
}:

{
  imports = [
    ./sway.nix # compositeur : fenêtres, raccourcis, apparence
    ./waybar.nix # barre d'état
    ./wofi.nix # lanceur d'applications
    ./mako.nix # notifications
    ./swaylock.nix # verrouillage
    ./terminal.nix # foot + zsh (statique Ayu Dark)
    ../neovim.nix # Neovim + AstroNvim
    ../tools.nix # outils CLI de base
    ../browsers/firefox.nix # Firefox avec tes réglages
  ];

  # Icônes
  gtk.iconTheme = {
    package = pkgs.papirus-icon-theme;
    name = "Papirus-Dark";
  };

  # Identité git
  programs.git = {
    enable = true;
    settings.user = private.git;
  };

  home.stateVersion = "26.05";
}
