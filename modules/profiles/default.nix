# PROFILS DE BUREAU : un seul est actif par machine (option rice.profile).
{ ... }:

{
  imports = [
    ./niri # ton rice : niri, waybar, Stylix, ton home-manager
    ./sway # rice léger pour le R400 : sway, waybar, wofi, Ayu Dark
    ./simple.nix # bureau classique pour débutant : Cinnamon, Plasma ou XFCE
  ];
}
