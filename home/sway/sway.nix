# SWAY : compositeur Wayland. Traduit de ~/dotfiles/sway/config (Gentoo R400).
# Raccourcis AZERTY, Mod4, gaps, couleurs Ayu Dark.
{
  config,
  pkgs,
  lib,
  ...
}:

let
  # Ayu Dark
  bg = "#0b0e14";
  fg = "#bfbdb6";
  accent = "#e6b450";
  dim = "#1e232b";
  dimText = "#686868";
  red = "#f07178";

  screenshotDir = "${config.home.homeDirectory}/Pictures/Screenshots";

  # Menu d'alimentation (wofi) : Mod+Shift+Échap, ou l'icône 󰐥 de waybar.
  powerMenu = pkgs.writeShellScriptBin "power-menu" ''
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
  stylix.targets.sway.enable = false;
  stylix.targets.swaylock.enable = false;
  stylix.targets.waybar.enable = false;
  stylix.targets.mako.enable = false;
  stylix.targets.wofi.enable = false;
  stylix.targets.foot.enable = false;
  home.packages = [ powerMenu ];
  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true;

    config = {
      modifier = "Mod4";
      terminal = "footclient";
      menu = "wofi --show drun";

      # ─── Clavier AZERTY ──────────────────────────────────────────────
      input = {
        "type:keyboard" = {
          xkb_layout = "fr";
        };
        "type:touchpad" = {
          tap = "enabled";
          natural_scroll = "enabled";
        };
      };

      # ─── Fond d'écran ────────────────────────────────────────────────
      output = {
        "*" = {
          bg = "#0b0e14 solid_color";
        };
      };

      # ─── Apparence ───────────────────────────────────────────────────
      gaps = {
        inner = 8;
        outer = 4;
      };

      colors = lib.mkForce {
        focused = {
          border = accent;
          background = bg;
          text = fg;
          indicator = accent;
          childBorder = accent;
        };
        focusedInactive = {
          border = dim;
          background = bg;
          text = dimText;
          indicator = dim;
          childBorder = dim;
        };
        unfocused = {
          border = dim;
          background = bg;
          text = dimText;
          indicator = dim;
          childBorder = dim;
        };
      };

      # ─── Raccourcis ──────────────────────────────────────────────────
      keybindings =
        let
          mod = "Mod4";
        in
        lib.mkOptionDefault {
          # Applications
          "${mod}+Return" = "exec footclient";
          "${mod}+d" = "exec wofi --show drun";
          "${mod}+Shift+d" = "exec wofi --show run";
          "${mod}+e" = "exec thunar";
          "${mod}+Shift+e" = "exec footclient yazi";
          "${mod}+q" = "kill";
          "${mod}+Mod1+l" = "exec swaylock -f";
          "${mod}+Shift+Escape" = "exec power-menu";
          "${mod}+Shift+c" = "reload";
          "${mod}+b" = "exec pkill -SIGUSR1 waybar";

          # Bureaux AZERTY (1-9)
          "${mod}+ampersand" = "workspace number 1";
          "${mod}+eacute" = "workspace number 2";
          "${mod}+quotedbl" = "workspace number 3";
          "${mod}+apostrophe" = "workspace number 4";
          "${mod}+parenleft" = "workspace number 5";
          "${mod}+minus" = "workspace number 6";
          "${mod}+egrave" = "workspace number 7";
          "${mod}+underscore" = "workspace number 8";
          "${mod}+ccedilla" = "workspace number 9";

          "${mod}+Shift+ampersand" = "move container to workspace number 1";
          "${mod}+Shift+eacute" = "move container to workspace number 2";
          "${mod}+Shift+quotedbl" = "move container to workspace number 3";
          "${mod}+Shift+apostrophe" = "move container to workspace number 4";
          "${mod}+Shift+parenleft" = "move container to workspace number 5";
          "${mod}+Shift+minus" = "move container to workspace number 6";
          "${mod}+Shift+egrave" = "move container to workspace number 7";
          "${mod}+Shift+underscore" = "move container to workspace number 8";
          "${mod}+Shift+ccedilla" = "move container to workspace number 9";

          # Captures d'écran
          "Print" = "exec grim -g \"$(slurp)\" - | wl-copy && notify-send 'Screenshot' 'Copied to clipboard'";
          "Shift+Print" = "exec ${pkgs.writeShellScript "screenshot-save" ''
            f=${screenshotDir}/$(date +%Y%m%d-%H%M%S).png
            mkdir -p ${screenshotDir}
            grim "$f" && notify-send "Screenshot" "Saved to $f"
          ''}";
        };

      # ─── Barre ───────────────────────────────────────────────────────
      bars = [ ]; # Waybar est lancé par exec, pas par la config bars de Sway

      # ─── Démarrage ───────────────────────────────────────────────────
      startup = [
        { command = "foot --server"; }
        { command = "mako"; }
        { command = "waybar"; }
        { command = "udiskie"; }
        {
          command = toString (
            pkgs.writeShellScript "swayidle" ''
              exec swayidle -w \
                timeout 300 'swaylock -f' \
                timeout 600 'swaymsg "output * power off"' \
                  resume 'swaymsg "output * power on"' \
                before-sleep 'swaylock -f'
            ''
          );
        }
      ];
    };

    extraConfig = ''
      # Bordure flottante
      default_border pixel 2
      default_floating_border pixel 2
    '';
  };
}
