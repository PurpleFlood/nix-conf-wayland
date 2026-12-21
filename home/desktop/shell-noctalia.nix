# RICE NOCTALIA (rice.shell = "noctalia") : Noctalia remplace d'un bloc la
# barre, le lanceur, les notifications, l'affichage volume/luminosité, la
# lumière bleue, l'écran de verrouillage, les fonds d'écran et leurs couleurs.
#
# Noctalia v5 (paquet « noctalia ») : réécriture complète de la v4
# (« noctalia-shell », retirée de NixOS 26.11). Les réglages de la v4 ne sont
# pas repris.
#
# Réglages : dans son interface (Mod+Maj+N). Ils sont enregistrés dans
# ~/.config/noctalia/ (format TOML) : pas de rebuild pour les changer.
# Fonds d'écran : le dossier se choisit dans les réglages (~/Images/Wallpapers).
#
# Raccourcis : home/desktop/niri.nix (commandes « noctalia msg … »).
{ pkgs, ... }:

{
  home.packages = [ pkgs.noctalia ];

  # Lancé avec la session graphique (et relancé s'il plante), comme waybar.
  # (Lancé directement par niri, il démarrait trop tôt et restait invisible.)
  systemd.user.services.noctalia = {
    Unit = {
      Description = "Noctalia";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.noctalia}/bin/noctalia";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
