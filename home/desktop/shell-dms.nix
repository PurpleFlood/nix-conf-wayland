# Dux Modular Shell (DMS) : shell tout-en-un pour niri.
# Barre, lanceur (spotlight), notifications, verrouillage, centre de contrôle,
# moniteur système, clipboard, thème dynamique (matugen), VPN.
# Les keybinds sont gérés dans niri.nix → niri.enableKeybinds = false.
{ ... }:
{
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;

    # On gère les keybinds dans niri.nix (semantic commands)
    niri.enableKeybinds = false;

    # Thème dynamique (matugen, comme Noctalia)
    enableDynamicTheming = true;

    # Moniteur système (CPU, RAM, réseau dans la barre)
    enableSystemMonitoring = true;

    # Indicateur VPN dans la barre
    enableVPN = true;
  };
}
