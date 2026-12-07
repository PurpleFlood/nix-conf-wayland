# WOFI : lanceur d'applications. Traduit de ~/dotfiles/wofi/ (Gentoo R400).
# Thème Ayu Dark, coins arrondis.
{ ... }:

{
  programs.wofi = {
    enable = true;
    settings = {
      width = 500;
      lines = 8;
      allow_markup = true;
      allow_images = true;
    };
    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font";
        font-size: 14px;
      }

      window {
        background-color: #0b0e14;
        border: 2px solid #e6b450;
        border-radius: 12px;
      }

      #input {
        background-color: #1e232b;
        color: #bfbdb6;
        border: none;
        border-radius: 8px;
        margin: 8px;
        padding: 8px 12px;
      }

      #inner-box {
        margin: 0 8px 8px 8px;
      }

      #outer-box {
        margin: 0;
        padding: 0;
      }

      #entry {
        padding: 6px 12px;
        border-radius: 8px;
      }

      #entry:selected {
        background-color: #1e232b;
        color: #e6b450;
      }

      #text {
        color: #bfbdb6;
      }

      #text:selected {
        color: #e6b450;
      }
    '';
  };
}
