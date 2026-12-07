# PROFIL SWAY : rice ultra-léger pour le R400 (Core 2 Duo, 3 Go de RAM).
# Sway, Waybar, Wofi, Mako, Swaylock, Foot, ZSH. Thème Ayu Dark statique
# (pas de matugen : trop lourd pour cette machine).
#
#   rice.profile = "sway";
#
# Adapté des dotfiles Gentoo du R400 (github.com/PurpleFlood/gentoo-r400).
{
  config,
  lib,
  ...
}:

let
  enabled = config.rice.profile == "sway";
in
{
  imports = [
    ./desktop.nix # sway, greetd, swaylock, thunar, tlp, usbguard
  ];

  config = lib.mkIf enabled {
    # Le terminal est toujours foot sur Sway (pas de choix Ghostty : la GMA 4500
    # du R400 n'a qu'OpenGL 2.1).
    rice.terminal = lib.mkForce "foot";

    # Home-manager pour la personne qui utilise le bureau.
    home-manager.users.${config.rice.user}.imports = [
      ../../../home/sway # sway, waybar, wofi, mako, swaylock, foot, zsh
    ];
  };
}
