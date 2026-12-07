# TERMINAL : Foot + ZSH pour le profil Sway.
# Couleurs Ayu Dark statiques (pas de matugen). Traduit de ~/dotfiles/ (Gentoo R400).
{ pkgs, ... }:

{
  # ─── Foot : terminal léger ────────────────────────────────────────────
  programs.foot = {
    enable = true;
    settings = {
      main = {
        shell = "${pkgs.zsh}/bin/zsh";
        pad = "8x8";
      };
      "colors-dark" = {
        alpha = "0.9";
        background = "0b0e14";
        foreground = "bfbdb6";
        selection-background = "273747";
        selection-foreground = "bfbdb6";

        regular0 = "1e232b";
        regular1 = "ea6c73";
        regular2 = "7fd962";
        regular3 = "f9af4f";
        regular4 = "53bdfa";
        regular5 = "cda1fa";
        regular6 = "90e1c6";
        regular7 = "c7c7c7";

        bright0 = "686868";
        bright1 = "f07178";
        bright2 = "aad94c";
        bright3 = "ffb454";
        bright4 = "59c2ff";
        bright5 = "d2a6ff";
        bright6 = "95e6cb";
        bright7 = "ffffff";
      };
    };
  };

  # Désactiver Stylix sur foot : couleurs Ayu Dark custom.
  stylix.targets.foot.enable = false;

  # ─── ZSH ──────────────────────────────────────────────────────────────
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      size = 10000;
      save = 10000;
      share = true;
      ignoreDups = true;
    };
    defaultKeymap = "emacs";

    initContent = ''
      # Complétion
      zstyle ':completion:*' menu select
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

      # Prompt Ayu Dark avec branche git
      autoload -Uz vcs_info
      precmd() { vcs_info }
      zstyle ':vcs_info:git:*' formats ' %F{#e6b450}%b%f'
      setopt prompt_subst
      PROMPT='%F{#59c2ff}%~%f''${vcs_info_msg_0_} %F{#e6b450}❯%f '

      # Raccourcis
      bindkey '^[[1;5C' forward-word
      bindkey '^[[1;5D' backward-word
    '';

    shellAliases = {
      ls = "ls --color=auto";
      ll = "ls -lah";
      vpn = "sudo vpn";
    };
  };

  # Zoxide (cd intelligent) et Starship (prompt, optionnel, désactivé ici
  # puisqu'on a un prompt ZSH custom).
  programs.zoxide.enable = true;
}
