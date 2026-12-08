# DÉVELOPPEMENT : compilateurs, SDK, rétro-ingénierie, automatisation.
# (Neovim, git et leurs outils sont dans la base : home/neovim.nix.)
#
#   rice.dev.enable = true;
#   rice.dev.aiAgents = false;   # sur un vieux processeur sans AVX (R400…)
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.rice.dev;
in
{
  options.rice.dev = {
    enable = lib.mkEnableOption "les outils de développement";

    aiAgents = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Agents IA en terminal (Claude Code, opencode). Ils demandent un
        processeur récent (AVX) : à couper sur les vieilles machines.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home-manager.users.${config.rice.user}.home.packages =
      with pkgs;
      [
        # Compilation
        cmake
        gnumake
        pkg-config
        rustc
        cargo
        jdk21
        dotnet-sdk
        python3

        # Notes
        cherrytree

        # Pomodoro, focus
        pomodoro

        # Rétro-ingénierie
        ghidra

        cursor-cli

        # Automatisation
        ansible
        colmena

        # Monitoring réseau
        sniffnet
      ]
      ++ lib.optionals cfg.aiAgents [
        claude-code
        opencode
      ];
  };
}
