# VIRTUALISATION : conteneurs (podman, compatible docker) et machines
# virtuelles (virt-manager / libvirt).
#
#   rice.virtualisation.enable = true;
{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.rice.virtualisation.enable = lib.mkEnableOption "les conteneurs et machines virtuelles";

  config = lib.mkIf config.rice.virtualisation.enable {
    # Conteneurs
    virtualisation.podman = {
      enable = true;
      defaultNetwork.settings.dns_enabled = true;
    };

    # Machines virtuelles
    virtualisation.libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;
    };

    # Empêcher les VM de scanner le réseau local de l'hôte.
    # Elles sortent vers Internet (NAT) mais ne voient pas le LAN.
    networking.nftables.tables.vm-isolation = {
      family = "inet";
      content = ''
        chain forward {
          type filter hook forward priority 0; policy accept;
          iifname "virbr0" ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 } drop
          iifname "umbra0" ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 } drop
        }
      '';
    };
    # Pilote cloud-hypervisor de libvirt inutilisé (VM en QEMU) : on retire
    # sa dépendance, le paquet cloud-hypervisor étant marqué non sûr.
    systemd.services.virtchd.path = lib.mkForce [ ];

    programs.virt-manager.enable = true;
    users.users.${config.rice.user}.extraGroups = [ "libvirtd" ];

    environment.systemPackages = [ pkgs.podman-compose ];
  };
}
