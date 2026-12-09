# NIRI : fenêtres en colonnes sur un ruban horizontal qu'on fait défiler.
# Écrit en Nix grâce à niri-flake ; vérifié pendant le rebuild.
# Couleurs de la bordure des fenêtres : suivent le fond d'écran (matugen, voir
# theming.nix), via un fichier inclus à la fin de la config (colors.kdl).
#
# Raccourcis : Mod = touche Super (Windows).
#   Mod + flèches / h j k l       se déplacer
#   Mod + Ctrl + flèches          déplacer la fenêtre
#   Mod + 1 à 5                   aller au bureau 1 à 5 (& é " ' ( en AZERTY)
#
# Les commandes qui varient selon le shell (classic, noctalia, dms) sont
# regroupées dans le mapping sémantique `sc` (shell commands).
{
  config,
  osConfig,
  lib,
  pkgs,
  ...
}:

let
  # Disposition du clavier : option rice.keyboard (le T470 est en QWERTY).
  keyboard = osConfig.rice.keyboard;
  ghostty = osConfig.rice.terminal == "ghostty";

  # Rice choisi (option rice.shell) : les raccourcis appellent les commandes du
  # shell (classic = outils séparés, noctalia = Noctalia IPC, dms = DMS IPC).
  shell = osConfig.rice.shell;
  classic = shell == "classic";

  noctalia =
    args:
    [
      "noctalia-shell"
      "ipc"
      "call"
    ]
    ++ args;
  dms =
    args:
    [
      "dms"
      "ipc"
      "call"
    ]
    ++ args;

  # Commandes sémantiques : chaque raccourci appelle sc.<action> sans savoir
  # quel shell est actif. Ajouter un 4e shell = une ligne par action.
  sc = {
    launcher =
      if classic then
        "anyrun"
      else if shell == "dms" then
        dms [
          "spotlight"
          "toggle"
        ]
      else
        noctalia [
          "launcher"
          "toggle"
        ];
    clipboard =
      if classic then
        "clipboard-menu"
      else if shell == "dms" then
        dms [
          "clipboard"
          "toggle"
        ]
      else
        noctalia [
          "launcher"
          "clipboard"
        ];
    sessionMenu =
      if classic then
        "power-menu"
      else if shell == "dms" then
        dms [
          "powermenu"
          "toggle"
        ]
      else
        noctalia [
          "sessionMenu"
          "toggle"
        ];
    lock =
      if classic then
        "gtklock"
      else if shell == "dms" then
        dms [
          "lock"
          "lock"
        ]
      else
        noctalia [
          "lockScreen"
          "lock"
        ];
    barToggle =
      if classic then
        [
          "systemctl"
          "--user"
          "kill"
          "--signal=SIGUSR1"
          "waybar.service"
        ]
      else if shell == "dms" then
        dms [
          "bar"
          "toggle"
        ]
      else
        noctalia [
          "bar"
          "toggle"
        ];
    wallpaper =
      if classic then
        [ "wallpaper" ]
      else if shell == "dms" then
        dms [
          "dash"
          "toggle"
          "wallpaper"
        ]
      else
        noctalia [
          "wallpaper"
          "toggle"
        ];
    volUp =
      if classic then
        [
          "swayosd-client"
          "--output-volume"
          "raise"
        ]
      else if shell == "dms" then
        dms [
          "audio"
          "increment"
          "3"
        ]
      else
        noctalia [
          "volume"
          "increase"
        ];
    volDown =
      if classic then
        [
          "swayosd-client"
          "--output-volume"
          "lower"
        ]
      else if shell == "dms" then
        dms [
          "audio"
          "decrement"
          "3"
        ]
      else
        noctalia [
          "volume"
          "decrease"
        ];
    volMute =
      if classic then
        [
          "swayosd-client"
          "--output-volume"
          "mute-toggle"
        ]
      else if shell == "dms" then
        dms [
          "audio"
          "mute"
        ]
      else
        noctalia [
          "volume"
          "muteOutput"
        ];
    micMute =
      if classic then
        [
          "swayosd-client"
          "--input-volume"
          "mute-toggle"
        ]
      else if shell == "dms" then
        dms [
          "mic"
          "mute"
        ]
      else
        noctalia [
          "volume"
          "muteInput"
        ];
    brightUp =
      if classic then
        [
          "swayosd-client"
          "--brightness"
          "raise"
        ]
      else if shell == "dms" then
        dms [
          "brightness"
          "increment"
          "5"
          ""
        ]
      else
        noctalia [
          "brightness"
          "increase"
        ];
    brightDown =
      if classic then
        [
          "swayosd-client"
          "--brightness"
          "lower"
        ]
      else if shell == "dms" then
        dms [
          "brightness"
          "decrement"
          "5"
          ""
        ]
      else
        noctalia [
          "brightness"
          "decrease"
        ];
    # DMS seulement
    controlCenter = dms [
      "control-center"
      "toggle"
    ];
    settings = dms [
      "settings"
      "focusOrToggle"
    ];
    notifications = dms [
      "notifications"
      "toggle"
    ];
    processList = dms [
      "processlist"
      "focusOrToggle"
    ];
  };

  # Touches de la rangée des chiffres pour les bureaux 1 à 5.
  workspaceKeys =
    if keyboard == "fr" then
      [
        "ampersand"
        "eacute"
        "quotedbl"
        "apostrophe"
        "parenleft"
      ]
    else
      [
        "1"
        "2"
        "3"
        "4"
        "5"
      ];

  # Génère « Mod+touche → bureau n » et « Mod+Shift+touche → envoyer sur n ».
  workspaceBinds = lib.listToAttrs (
    lib.concatLists (
      lib.imap1 (n: key: [
        {
          name = "Mod+${key}";
          value.action.focus-workspace = n;
        }
        {
          name = "Mod+Shift+${key}";
          value.action.move-column-to-workspace = n;
        }
      ]) workspaceKeys
    )
  );
in
{
  # niri vient de nixpkgs (le même que le module système).
  programs.niri.package = pkgs.niri;

  programs.niri.settings = {
    input = {
      # Deux dispositions : la principale + QWERTY (jeux mal adaptés à l'AZERTY).
      # Mod+Shift+Space pour passer de l'une à l'autre.
      keyboard.xkb.layout = if keyboard == "us" then "us" else "${keyboard},us";
      touchpad = {
        tap = true; # toucher = clic
        natural-scroll = true;
      };
      focus-follows-mouse.enable = false;
    };

    # Les applis dessinent sans leur propre barre de titre : plus sobre.
    prefer-no-csd = true;

    layout = {
      gaps = 12;
      center-focused-column = "never";
      preset-column-widths = [
        { proportion = 1. / 3.; }
        { proportion = 1. / 2.; }
        { proportion = 2. / 3.; }
      ];
      default-column-width.proportion = 0.5;
      # Bordure colorée autour des fenêtres (couleurs : colors.kdl, généré par matugen).
      border.width = 2;
    };

    # Coins arrondis pour toutes les fenêtres.
    window-rules = [
      {
        geometry-corner-radius = {
          top-left = 10.0;
          top-right = 10.0;
          bottom-left = 10.0;
          bottom-right = 10.0;
        };
        clip-to-geometry = true;
      }
      # Menu des fonds d'écran (commande wallpaper) : fenêtre flottante, au centre.
      {
        matches = [ { app-id = "^rice\\.wallpaper$"; } ];
        open-floating = true;
        default-column-width.fixed = 1200;
        default-window-height.fixed = 650;
      }
    ];

    # Capture intégrée : copie dans le presse-papiers ET enregistre ici.
    screenshot-path = "~/Images/Captures/%Y-%m-%d_%H-%M-%S.png";

    # Classique : fond d'écran et couleurs remis au démarrage (démon awww lancé par systemd).
    # Noctalia / DMS : lancé par leur propre service systemd.
    spawn-at-startup =
      lib.optional classic { sh = "sleep 1 && wallpaper restore"; }
      # Ghostty reste chargé en arrière-plan : les fenêtres s'ouvrent instantanément.
      ++ lib.optional ghostty {
        command = [
          "systemctl"
          "--user"
          "start"
          "app-com.mitchellh.ghostty.service"
        ];
      };

    hotkey-overlay.skip-at-startup = true;

    binds =
      workspaceBinds
      // {
        # ── Applis ─────────────────────────────────────────────────────
        "Mod+Return".action.spawn =
          if ghostty then
            [
              "ghostty"
              "+new-window"
            ]
          else
            [ "foot" ];
        "Mod+D".action.spawn = sc.launcher;
        "Mod+E".action.spawn = "luciole";
        "Mod+Shift+E".action.spawn = "thunar";
        "Mod+V".action.spawn = sc.clipboard; # historique du presse-papiers
        "Mod+Shift+Escape".action.spawn = sc.sessionMenu; # éteindre, redémarrer, se déconnecter
        "Mod+Alt+L".action.spawn = sc.lock;
        "Mod+Shift+Slash".action.show-hotkey-overlay = [ ]; # aide des raccourcis
        "Mod+B".action.spawn = sc.barToggle; # masquer / afficher la barre
      }
      # Noctalia : panneau de contrôle et réglages.
      // lib.optionalAttrs (shell == "noctalia") {
        "Mod+N".action.spawn = noctalia [
          "controlCenter"
          "toggle"
        ];
        "Mod+Shift+N".action.spawn = noctalia [
          "settings"
          "toggle"
        ];
      }
      # DMS : centre de contrôle, réglages, notifications, moniteur système.
      // lib.optionalAttrs (shell == "dms") {
        "Mod+N".action.spawn = sc.controlCenter;
        "Mod+Shift+N".action.spawn = sc.settings;
        "Mod+Ctrl+N".action.spawn = sc.notifications;
        "Ctrl+Alt+Delete".action.spawn = sc.processList;
      }
      // {

        # ── Fenêtres ───────────────────────────────────────────────────
        "Mod+Q".action.close-window = [ ];
        "Mod+F".action.maximize-column = [ ];
        "Mod+Shift+F".action.fullscreen-window = [ ];
        "Mod+R".action.switch-preset-column-width = [ ];
        "Mod+Space".action.toggle-window-floating = [ ];
        "Mod+Shift+Space".action.switch-layout = "next"; # AZERTY ↔ QWERTY
        "Mod+Tab".action.toggle-overview = [ ]; # vue d'ensemble

        "Mod+Left".action.focus-column-left = [ ];
        "Mod+Right".action.focus-column-right = [ ];
        "Mod+Up".action.focus-window-up = [ ];
        "Mod+Down".action.focus-window-down = [ ];
        "Mod+H".action.focus-column-left = [ ];
        "Mod+L".action.focus-column-right = [ ];
        "Mod+K".action.focus-window-up = [ ];
        "Mod+J".action.focus-window-down = [ ];

        "Mod+Ctrl+Left".action.move-column-left = [ ];
        "Mod+Ctrl+Right".action.move-column-right = [ ];
        "Mod+Ctrl+Up".action.move-window-up = [ ];
        "Mod+Ctrl+Down".action.move-window-down = [ ];

        # Même chose en version vim (h j k l)
        "Mod+Ctrl+H".action.move-column-left = [ ];
        "Mod+Ctrl+L".action.move-column-right = [ ];
        "Mod+Ctrl+K".action.move-window-up = [ ];
        "Mod+Ctrl+J".action.move-window-down = [ ];

        # Empiler / dépiler une fenêtre dans la colonne voisine.
        "Mod+Comma".action.consume-window-into-column = [ ];
        "Mod+Period".action.expel-window-from-column = [ ];

        # ── Bureaux (Mod + 1 à 5 : générés plus haut selon le clavier) ──
        "Mod+Page_Down".action.focus-workspace-down = [ ];
        "Mod+Page_Up".action.focus-workspace-up = [ ];

        # ── Captures d'écran ───────────────────────────────────────────
        # Intégrées à niri : sélection → presse-papiers + fichier.
        "Print".action.screenshot = [ ];
        "Mod+Print".action.screenshot-window = [ ];
        # Avec annotation : zone → satty → presse-papiers.
        "Mod+Shift+W".action.spawn = sc.wallpaper; # choisir un fond d'écran (+ palette)
        "Mod+Shift+S".action.spawn-sh = ''grim -g "$(slurp)" - | satty --filename -'';

        # ── Son, luminosité, musique (affichage : swayosd ou Noctalia) ─
        "XF86AudioRaiseVolume" = {
          allow-when-locked = true;
          action.spawn = sc.volUp;
        };
        "XF86AudioLowerVolume" = {
          allow-when-locked = true;
          action.spawn = sc.volDown;
        };
        "XF86AudioMute" = {
          allow-when-locked = true;
          action.spawn = sc.volMute;
        };
        "XF86AudioMicMute" = {
          allow-when-locked = true;
          action.spawn = sc.micMute;
        };
        "XF86MonBrightnessUp".action.spawn = sc.brightUp;
        "XF86MonBrightnessDown".action.spawn = sc.brightDown;
        "XF86AudioPlay".action.spawn = [
          "playerctl"
          "play-pause"
        ];
        "XF86AudioNext".action.spawn = [
          "playerctl"
          "next"
        ];
        "XF86AudioPrev".action.spawn = [
          "playerctl"
          "previous"
        ];

        # ── Session ────────────────────────────────────────────────────
        "Mod+Shift+P".action.power-off-monitors = [ ];
      };
  };

  # Couleurs de niri générées par matugen : fichier inclus À LA FIN de la config,
  # pour passer après les couleurs par défaut. niri le relit tout seul quand il change.
  # (niri-flake n'a pas d'option pour `include` : on ajoute la ligne au fichier final.)
  xdg.configFile.niri-config.source = lib.mkForce (
    pkgs.runCommand "config.kdl"
      {
        config = config.programs.niri.finalConfig + ''

          // Couleurs générées par matugen (wallpaper)
          include optional=true "${config.xdg.configHome}/niri/colors.kdl"
        '';
        passAsFile = [ "config" ];
        nativeBuildInputs = [ config.programs.niri.package ];
      }
      ''
        niri validate -c $configPath
        cp $configPath $out
      ''
  );

  rice.colorTemplates.niri = {
    target = "niri/colors.kdl";
    text = ''
      // Généré par matugen (modèle dans home/desktop/niri.nix) : ne pas modifier ici.
      layout {
          border {
              active-color "{{colors.primary.default.hex}}"
              inactive-color "{{colors.outline_variant.default.hex}}"
              urgent-color "{{colors.error.default.hex}}"
          }
      }
    '';
  };
}
