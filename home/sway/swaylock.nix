# SWAYLOCK : écran de verrouillage. Traduit de ~/dotfiles/swaylock/config (Gentoo R400).
# Ayu Dark, anneau accent jaune, rouge en cas d'erreur.
{ ... }:

{
  programs.swaylock = {
    enable = true;
    settings = {
      color = "0b0e14";
      indicator-radius = 80;
      indicator-thickness = 8;
      inside-color = "0b0e14";
      ring-color = "1e232b";
      key-hl-color = "e6b450";
      bs-hl-color = "f07178";
      line-color = "00000000";
      separator-color = "00000000";
      text-color = "bfbdb6";
      inside-ver-color = "0b0e14";
      ring-ver-color = "e6b450";
      inside-wrong-color = "0b0e14";
      ring-wrong-color = "f07178";
      font = "JetBrainsMono Nerd Font";
      show-failed-attempts = true;
      ignore-empty-password = true;
    };
  };
}
