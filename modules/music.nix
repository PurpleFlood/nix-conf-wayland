# MUSIQUE : DAW, synthés, plugins et réglages audio basse latence.
#
#   rice.music.enable = true;
#
# Les plugins installés ici sont rangés dans /run/current-system/sw/lib/ :
#   vst3/  clap/  lv2/  vst/
# À indiquer une fois dans Reaper : Préférences → Plug-ins → VST / CLAP / LV2.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Wine dédié aux plugins Windows (Kilohearts…), dans son propre préfixe
  # ~/.wine-audio, avec EXACTEMENT la version de Wine qu'utilise yabridge.
  #   wine-audio Installeur.exe   → installe un plugin Windows
  wineAudio = pkgs.writeShellScriptBin "wine-audio" ''
    export WINEPREFIX="$HOME/.wine-audio"
    exec ${pkgs.wineWow64Packages.yabridge}/bin/wine "$@"
  '';

  # Bitwig 4.4 extrait dans ~/Soft/bitwig-studio, lancé dans un environnement
  # Linux classique (steam-run) avec les bibliothèques qui lui manquent.
  bitwig = pkgs.writeShellScriptBin "bitwig" ''
    export LD_LIBRARY_PATH=${
      lib.makeLibraryPath (
        with pkgs;
        [
          libxcb-wm
          libxcb-util
          libbsd
          libxkbfile
          libxtst
          libxcursor
          libxkbcommon
        ]
      )
    }:${pkgs.pipewire.jack}/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
    exec ${pkgs.steam-run}/bin/steam-run "$HOME/Soft/bitwig-studio/bitwig-studio" "$@"
  '';

  # JACK via PipeWire, logiciel par logiciel (comme les lancer avec `pw-jack`) :
  # ils trouvent la bibliothèque JACK de PipeWire sans l'imposer à tout le
  # système (remplace services.pipewire.jack.enable, déprécié en 26.11).
  withPipewireJack =
    pkg:
    pkgs.symlinkJoin {
      name = "${pkg.pname or pkg.name}-pipewire-jack";
      paths = [ pkg ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        for prog in $out/bin/*; do
          wrapProgram "$prog" --prefix LD_LIBRARY_PATH : ${pkgs.pipewire.jack}/lib
        done
      '';
      inherit (pkg) meta;
    };

  audioDesktopEntry = name: command: {
    inherit name;
    exec = command;
    icon = "audio-x-generic";
    categories = [
      "Audio"
      "AudioVideo"
    ];
  };
in
{
  options.rice.music.enable = lib.mkEnableOption "la musique (DAW, plugins, basse latence)";

  config = lib.mkIf config.rice.music.enable {
    # # ─── Son : PipeWire en mode « studio » ─────────────────────────────────
    # # JACK via PipeWire : Reaper, Cardinal et VCV Rack peuvent parler JACK,
    # # tout en gardant le son du bureau (Firefox, Discord…) en même temps.
    # services.pipewire.jack.enable = true;

    # Latence basse : 256 échantillons à 48 kHz ≈ 5 ms.
    # Si ça craque (xruns), monte à 512. Pour enregistrer une guitare, descends à 128.
    services.pipewire.extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.allowed-rates" = [
          44100
          48000
          96000
        ];
        "default.clock.quantum" = 256;
        "default.clock.min-quantum" = 64;
        "default.clock.max-quantum" = 1024;
      };
    };

    # Priorité temps réel pour l'audio (évite les craquements quand le PC travaille).
    security.rtkit.enable = true;
    security.pam.loginLimits = [
      {
        domain = "@audio";
        item = "memlock";
        type = "-";
        value = "unlimited";
      }
      {
        domain = "@audio";
        item = "rtprio";
        type = "-";
        value = "95";
      }
    ];
    # FONTS
    fonts.packages = with pkgs; [
      roboto
      fira-sans
    ];
    # ─── Logiciels ─────────────────────────────────────────────────────────
    environment.systemPackages = with pkgs; [
      (withPipewireJack reaper) # le DAW
      audacity # édition audio rapide
      vital # synthé wavetable (VST3 / CLAP + appli autonome)
      (withPipewireJack vcv-rack) # le rack modulaire, en appli autonome
      (withPipewireJack cardinal) # VCV Rack en PLUGIN (VST3 / CLAP / LV2) pour charger tes patchs dans Reaper
      pipewire.jack
      airwin2rack # Airwindows Consolidated : ~500 effets dans un seul plugin
      lsp-plugins # EQ, compresseurs, limiteurs… de qualité studio
      qpwgraph # brancher les entrées / sorties audio à la souris
      mixxx # logiciel de mix djing, radio opensource
      # Plugins Windows dans Reaper (Kilohearts Essentials…) via yabridge
      yabridge
      yabridgectl
      wineAudio
    ];

    # ─── Côté utilisateur ─────────────────────────────────────────────────
    home-manager.users.${config.rice.user} = {

      # partie equaliseur pour le son
      services.easyeffects.enable = true;

      home.packages = [ bitwig ];

      # Raccourcis du lanceur (les paquets n'en fournissent pas)
      xdg.desktopEntries = {
        bitwig = audioDesktopEntry "Bitwig Studio" "bitwig";
        cardinal = audioDesktopEntry "Cardinal" "Cardinal" // {
          comment = "Rack modulaire (VCV Rack libre)";
        };
      };
    };
  };
}
