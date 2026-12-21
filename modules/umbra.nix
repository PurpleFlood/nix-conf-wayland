# UMBRA, CÔTÉ HÔTE : ce qu'il faut sur le PC pour faire tourner la VM umbra
# (machine OSINT + pentest définie dans hosts/umbra).
#
#   rice.umbra.enable = true;       (demande rice.virtualisation.enable)
#
# Ce module ajoute :
#   - un réseau libvirt « umbra » : interface umbra0 (10.66.0.1/24), NAT vers
#     Internet et DHCP, séparé du réseau « default » de virt-manager. L'hôte
#     laisse simplement sortir le trafic : le passage par Tor se décide DANS
#     la VM (commande anon) ;
#   - la commande `umbra-image` : construit l'image de la VM depuis ce dépôt
#     et la place dans /var/lib/libvirt/images/umbra.qcow2.
#
# Première fois : umbra-image, puis import dans virt-manager (voir plus bas).
# Mise à jour   : éteindre la VM, umbra-image (la VM repart de zéro).
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.rice.umbra;
  virsh = "${config.virtualisation.libvirtd.package}/bin/virsh -c qemu:///system";

  network = pkgs.writeText "umbra-network.xml" ''
    <network>
      <name>umbra</name>
      <forward mode="nat"/>
      <bridge name="umbra0" stp="on" delay="0"/>
      <ip address="10.66.0.1" netmask="255.255.255.0">
        <dhcp>
          <range start="10.66.0.10" end="10.66.0.50"/>
        </dhcp>
      </ip>
    </network>
  '';

  umbra-image = pkgs.writeShellApplication {
    name = "umbra-image";
    runtimeInputs = [
      config.nix.package
      config.virtualisation.libvirtd.package
      pkgs.qemu-utils
      pkgs.coreutils
      pkgs.findutils
      pkgs.gnugrep
    ];
    text = ''
      flake="''${UMBRA_FLAKE:-${cfg.flake}}"
      image="${cfg.image}"
      size="${cfg.diskSize}"

      if [ "''${1:-}" = "-h" ] || [ "''${1:-}" = "--help" ]; then
        echo "usage : umbra-image [--yes]"
        echo "  Construit la VM umbra depuis $flake et la place dans $image."
        echo "  --yes : remplace l'image existante sans demander."
        echo "  (autre dépôt : UMBRA_FLAKE=/chemin/du/depot umbra-image)"
        exit 0
      fi

      if virsh -c qemu:///system list --name 2>/dev/null | grep -qx umbra; then
        echo "La VM umbra est allumée : éteins-la d'abord." >&2
        exit 1
      fi

      echo ":: Construction de l'image depuis $flake…"
      out=$(nix build -L "$flake#nixosConfigurations.umbra.config.system.build.image" \
        --no-link --print-out-paths)
      src=$(find "$out" -name '*.raw' -print -quit)
      if [ -z "$src" ]; then
        echo "Image introuvable dans $out" >&2
        exit 1
      fi

      if [ -e "$image" ] && [ "''${1:-}" != "--yes" ]; then
        echo "Une image umbra existe déjà : la remplacer EFFACE tout ce qu'il y a dans la VM."
        read -r -p "Remplacer $image ? [o/N] " answer
        case "$answer" in
          o | O | oui | y | yes) ;;
          *)
            echo "Annulé."
            exit 0
            ;;
        esac
      fi

      echo ":: Copie vers $image (taille du disque : $size)…"
      sudo qemu-img convert -f raw -O qcow2 "$src" "$image"
      sudo qemu-img resize -q "$image" "$size"

      echo ":: Image prête : $image"
      echo "   Première fois : virt-manager → Nouvelle VM → Importer une image disque"
      echo "   existante, micrologiciel UEFI (sans Secure Boot), réseau « umbra »,"
      echo "   vidéo Virtio + 3D, Spice + OpenGL."
      echo "   Sinon : démarre simplement la VM umbra."
    '';
  };
in
{
  options.rice.umbra = {
    enable = lib.mkEnableOption "la VM umbra côté hôte (réseau umbra0, commande umbra-image)";

    flake = lib.mkOption {
      type = lib.types.str;
      default = "/home/${config.rice.user}/git/nix-conf-wayland";
      description = "Dépôt à partir duquel umbra-image construit la VM.";
    };

    image = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/libvirt/images/umbra.qcow2";
      description = "Emplacement de l'image disque de la VM.";
    };

    diskSize = lib.mkOption {
      type = lib.types.str;
      default = "64G";
      description = "Taille du disque de la VM (fichier qcow2 creux : n'occupe que l'espace utilisé).";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.virtualisation.libvirtd.enable;
        message = "rice.umbra demande libvirt : active aussi rice.virtualisation.enable.";
      }
    ];

    # Réseau libvirt « umbra » : défini la première fois, puis lancé.
    systemd.services.libvirt-umbra-network = {
      description = "Réseau libvirt umbra (interface umbra0)";
      after = [ "libvirtd.service" ];
      requires = [ "libvirtd.service" ];
      wantedBy = [ "multi-user.target" ];
      environment.LC_ALL = "C";
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        # Défini une seule fois (pour changer sa config : virsh net-undefine umbra).
        if ! ${virsh} net-info umbra >/dev/null 2>&1; then
          ${virsh} net-define ${network} >/dev/null
        fi
        ${virsh} net-autostart umbra >/dev/null
        if ! ${virsh} net-list --name | ${pkgs.gnugrep}/bin/grep -qx umbra; then
          ${virsh} net-start umbra
        fi
      '';
    };

    # Le pare-feu de l'hôte refuse tout en entrée : on laisse passer, sur
    # umbra0 seulement, le DHCP et le DNS que libvirt fournit à la VM.
    networking.firewall.interfaces.umbra0 = {
      allowedUDPPorts = [
        53
        67
      ];
      allowedTCPPorts = [ 53 ];
    };

    # NAT de la VM : le routage doit rester actif (le socle sécurité le coupe
    # par défaut, et un rebuild le remettrait à 0 sous les pieds de libvirt).
    boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

    environment.systemPackages = [ umbra-image ];
  };
}
