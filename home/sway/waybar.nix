# WAYBAR : barre d'état pour Sway. Traduit de ~/dotfiles/waybar/ (Gentoo R400).
# Cachée par défaut (Mod+b pour afficher/masquer). Module VPN custom.
{ pkgs, ... }:

let
  powerScript = pkgs.writeShellScript "power-menu" ''
    choice=$(printf "Verrouiller\nSuspendre\nRedémarrer\nÉteindre" | wofi --show dmenu --prompt "Power")
    case "$choice" in
      Verrouiller) swaylock -f ;;
      Suspendre)   systemctl suspend ;;
      Redémarrer)  systemctl reboot ;;
      Éteindre)    systemctl poweroff ;;
    esac
  '';
in
{
  programs.waybar = {
    enable = true;
    settings.mainBar = {
      layer = "top";
      position = "top";
      exclusive = false;
      start_hidden = false;
      margin = "6 8 0 8";

      modules-left = [ "sway/workspaces" ];
      modules-center = [ "clock" ];
      modules-right = [
        "cpu"
        "memory"
        "disk"
        "network"
        "custom/vpn"
        "wireplumber"
        "battery"
        "tray"
        "custom/power"
      ];

      clock = {
        format = "{:%H:%M  %d/%m}";
      };
      cpu = {
        format = " {usage}%";
      };
      memory = {
        format = " {percentage}%";
      };
      disk = {
        format = "󰋊 {percentage_used}%";
        path = "/";
      };

      network = {
        format-wifi = " {ipaddr}";
        format-ethernet = "󰈀 {ipaddr}";
        format-disconnected = "󰖪";
      };

      "custom/vpn" = {
        exec = "if wg show interfaces 2>/dev/null | grep -q .; then wg show interfaces | head -1; else echo 'off'; fi";
        format = "󰌾 {}";
        interval = 5;
        on-click = "footclient sh -c 'vpn status; echo; vpn list; echo; read -p \"Pays (ou off) : \" c; doas vpn $c'";
        tooltip = false;
      };

      wireplumber = {
        format = "{icon} {volume}%";
        format-muted = "󰝟";
        format-icons = [
          "󰕿"
          "󰖀"
          "󰕾"
        ];
        on-click = "footclient pulsemixer";
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        scroll-step = 5;
      };

      battery = {
        format = "{icon} {capacity}%";
        format-charging = "󰂄 {capacity}%";
        format-icons = [
          "󰁺"
          "󰁼"
          "󰁾"
          "󰂀"
          "󰁹"
        ];
      };

      tray = {
        spacing = 8;
      };

      "custom/power" = {
        format = "󰐥";
        on-click = "${powerScript}";
        tooltip = false;
      };
    };

    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font", "Symbols Nerd Font";
        font-size: 13px;
      }

      window#waybar {
        min-height: 26px;
        background: transparent;
        color: #bfbdb6;
      }

      .modules-left, .modules-center, .modules-right {
        background: rgba(10, 14, 20, 0.75);
        border: 2px solid #1e232b;
        border-radius: 10px;
        padding: 2px 8px;
      }

      #workspaces button {
        color: #686868;
        padding: 0 6px;
      }

      #workspaces button.focused {
        color: #e6b450;
      }

      #cpu, #memory, #disk, #network, #battery, #clock, #tray, #wireplumber {
        padding: 0 8px;
      }

      #custom-vpn { color: #aad94c; padding: 0 8px; }
      #clock { color: #e6b450; }
      #battery.warning { color: #ffb454; }
      #battery.critical { color: #f07178; }
      #custom-power { color: #f07178; padding: 0 8px; }
    '';
  };

  # Désactiver les couleurs Stylix sur Waybar : on garde le style Ayu Dark custom.
  stylix.targets.waybar.enable = false;
}
