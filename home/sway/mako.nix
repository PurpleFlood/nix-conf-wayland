# MAKO : notifications. Traduit de ~/dotfiles/mako/config (Gentoo R400).
# Ayu Dark, coins arrondis, timeout 5 secondes.
{ ... }:

{
  services.mako = {
    enable = true;
    settings = {
      font = "JetBrainsMono Nerd Font 11";
      background-color = "#0b0e14";
      text-color = "#bfbdb6";
      border-color = "#e6b450";
      border-size = 2;
      border-radius = 10;
      padding = 12;
      margin = 10;
      width = 320;
      default-timeout = 5000;
      anchor = "top-right";

      "urgency=low" = {
        border-color = "#1e232b";
      };

      "urgency=critical" = {
        border-color = "#f07178";
        default-timeout = 0;
      };
    };
  };

  # Désactiver Stylix sur mako : style Ayu Dark custom.
  stylix.targets.mako.enable = false;
}
