# WI-FI DU PC FIXE : clé USB Realtek RTL8852AU (ID 3625:010d).
#
# Pilote hors noyau de morrownr (pkgs/rtw89.nix), plus stable que celui du
# noyau pour cette clé. Ses modules portent le suffixe « _git »
# (rtw89_core_git, rtw89_8852au_git…). Vérifier : lsmod | grep rtw89
#
# Propre au PC : seul hosts/pc/configuration.nix importe ce fichier.
{ config, ... }:

let
  rtw89 = config.boot.kernelPackages.callPackage ../../pkgs/rtw89.nix { };

  # Puces gérées par les pilotes rtw89 DU NOYAU. Ils reconnaissent la même
  # clé : on les met en liste noire pour que seul le pilote de morrownr la
  # prenne (sinon les deux se la disputent au branchement).
  chips = [
    "8851b"
    "8852a"
    "8852b"
    "8852bt"
    "8852c"
    "8922a"
  ];
in
{
  boot.extraModulePackages = [ rtw89 ];

  boot.blacklistedKernelModules = [
    "rtw89_core"
    "rtw89_usb"
    "rtw89_pci"
    "rtw89_8852b_common"
  ]
  # pour chaque puce : le module de base + ses variantes USB (u) et PCIe (e)
  ++ builtins.concatMap (chip: [
    "rtw89_${chip}"
    "rtw89_${chip}u"
    "rtw89_${chip}e"
  ]) chips;

  boot.extraModprobeConfig = ''
    options rtw89_core_git debug_mask=0x0 disable_ps_mode=n
    options rtw89_usb_git switch_usb_mode=y
  '';

  # La clé démarre en mode « CD d'installation » (ID 0bda:1a2b) :
  # usb-modeswitch la bascule en mode Wi-Fi.
  hardware.usb-modeswitch.enable = true;
}
