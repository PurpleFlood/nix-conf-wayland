# nix-conf-wayland

Declarative NixOS configuration for all my machines, built as a single flake.
A Wayland rice around **niri**, a lightweight **sway** profile for older hardware,
and a **simple** desktop profile for machines I set up for family.
System, apps, theme and user environment are all declared here, so a machine
can be rebuilt from scratch with a `git clone` and one command.

![NixOS](https://img.shields.io/badge/NixOS-26.11-5277C3?logo=nixos&logoColor=white)
![Flakes](https://img.shields.io/badge/Nix-Flakes-7EBAE4?logo=nixos&logoColor=white)
![Wayland](https://img.shields.io/badge/Wayland-niri%20%7C%20sway-FFBC00)

## Hosts

| Host | Hardware | Profile | Role |
|---|---|---|---|
| `pc` | Ryzen 5 5500, Radeon RX 6600 XT, dual monitors | niri + Noctalia | Main desktop: gaming, VR, music, AI, virtualization |
| `t470` | ThinkPad T470 | niri + Noctalia | Laptop: dev, pentest, OSINT, privacy |
| `r400` | ThinkPad R400 (Core 2 Duo, GMA 4500MHD, BIOS) | sway | Lightweight laptop, OSINT |
| `umbra` | QEMU/KVM guest | niri + Noctalia | Isolated OSINT/pentest VM, Tor-only, built as a disk image |
| `sl510` | Lenovo SL510 | simple (Cinnamon) | Family laptop, unattended nightly updates |
| `minimal` | any | niri | Bootstrap config for installing a new machine |
| `vm` | QEMU | niri | Throwaway test VM (`nix run .#vm`) |

```sh
nixos-rebuild switch --flake .#<host> --sudo
```

## Tech stack

**Core**
- NixOS 26.11, Nix flakes, [home-manager](https://github.com/nix-community/home-manager)
- `nixpkgs-unstable` overlay for selected fast-moving packages
- [Stylix](https://github.com/nix-community/stylix): system-wide theming from the wallpaper palette
- Private data (accounts, homelab addresses, certificates, bookmarks, SSH keys) kept in a separate private repository, consumed as a flake input. A public `private-example/` mirrors its shape.

**Desktop (niri profile)**
- Compositor: [niri](https://github.com/YaLTeR/niri), configured in Nix via [niri-flake](https://github.com/sodiboo/niri-flake)
- Shell: [Noctalia](https://github.com/noctalia-dev) v5 (bar, launcher, notifications, lock, control center), with a classic alternative (waybar, anyrun, mako, gtklock, swayidle) and [Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell)
- Greeter: greetd + noctalia-greeter
- Terminal: Ghostty / foot, fish, starship, zoxide, carapace
- Files: yazi, [luciole](https://github.com/noctalia-dev/luciole)
- Editor: Neovim (AstroNvim)
- Browsers: Zen, Firefox, LibreWolf, with SearXNG as default search
- Audio: PipeWire (+ JACK through `pw-jack` wrappers), wiremix, qpwgraph

**Desktop (sway profile)**: sway, waybar, wofi, mako, swaylock, tuigreet

**Networking & security**
- nftables firewall (deny-all inbound), restrictive sysctls, optional hardened kernel
- Encrypted DNS (DoH) via dnscrypt-proxy
- MAC address randomization on laptops
- `anon`: on-demand system-wide Tor routing with nftables kill switch
- Mullvad WireGuard (`vpn` command), Tailscale, I2P
- NetworkManager with iwd backend

**Virtualization**
- libvirt/QEMU/KVM + virt-manager, Podman
- `umbra`: systemd-repart UEFI image (UKI + systemd-boot), self-growing root partition, isolated NAT network with LAN access blocked from the host side

**Gaming & graphics**
- Steam (Proton, gamescope, NTSync), Heroic, Lutris, Prism Launcher, MangoHud
- LACT for AMD GPU power/clock control
- VR: WiVRn, xrizer

**Other modules**: dev toolchains (Rust, JDK, .NET, Ghidra, Ansible, AI coding agents), music production (Reaper, Bitwig, VCV Rack, Cardinal, yabridge), local AI (Ollama on Vulkan, LM Studio, AnythingLLM), pentest & OSINT tool sets, ActivityWatch

**Custom packages (`pkgs/`)**: out-of-tree Realtek `rtw89` USB Wi-Fi driver (kbuild-signed modules), `vpn` script

## Layout

```
flake.nix            inputs and host list (mkHost)
modules/core/        base layer, always on: Nix, users, network, security, DNS
modules/profiles/    desktop profiles: niri, sway, simple
modules/<name>.nix   opt-in feature modules (rice.<name>.enable)
home/                home-manager user environment
hosts/<host>/        per-machine hardware, boot, disks, profile and module selection
pkgs/                custom derivations
private-example/     template for the private data repository
dotfiles/            mutable configs linked out of store (Neovim, game configs)
wallpapers/          wallpaper, source of the color palette
```

Each host picks a profile and its modules:

```nix
rice = {
  profile = "niri";        # niri | sway | simple
  shell = "noctalia";      # classic | noctalia | dms
  terminal = "ghostty";    # foot | ghostty
  gaming.enable = true;
  virtualisation.enable = true;
};
```

## Umbra: using only the VM

`umbra` is a self-contained OSINT/pentest workstation (niri + Noctalia, Tor Browser,
full OSINT and pentest tool sets, on-demand system-wide Tor). You can build and run it
on any x86_64 Linux machine without using the rest of this config.

**Requirements**: Nix with flakes enabled, KVM, libvirt and virt-manager, ~20 GB of free space.

**1. Build the disk image**

```sh
git clone -b nixos-26.11 https://github.com/PurpleFlood/nix-conf-wayland
cd nix-conf-wayland
nix build .#nixosConfigurations.umbra.config.system.build.image \
  --override-input private path:./private-example
```

The keyboard layout is French by default: change `rice.keyboard` in
`hosts/umbra/configuration.nix` before building if needed.

**2. Convert it to qcow2**

```sh
sudo qemu-img convert -f raw -O qcow2 result/umbra*.raw /var/lib/libvirt/images/umbra.qcow2
sudo qemu-img resize /var/lib/libvirt/images/umbra.qcow2 64G
```

The root partition grows to fill the disk on first boot.

**3. Import it in virt-manager**

New VM → *Import existing disk image* → select `umbra.qcow2`, OS *NixOS* (or *Generic Linux*), then
*Customize configuration before install*:

- Firmware: **UEFI without Secure Boot** (`OVMF_CODE.fd`, not `.secboot`)
- Video: **Virtio** with 3D acceleration, Display: **Spice** with OpenGL
- Network: any NAT network (`default` works)

**4. Use it**

- The VM logs straight into the desktop. User `user`, password `nixos` (for `sudo` and the lock screen).
- `sudo anon start` routes all traffic through Tor (nftables kill switch), `anon status` shows the exit IP, `sudo anon stop` reverts.
- No SSH, no Avahi, no Bluetooth, no shared folders with the host.

**Updating**: Umbra is an appliance image, not a regular install. Rebuild the image and
replace the qcow2 (the VM starts fresh; keep anything important outside it).

**On a NixOS host using this flake**, `rice.umbra.enable = true;` adds an isolated libvirt
network (`umbra0`, 10.66.0.0/24, LAN access blocked) and an `umbra-image` command that
builds and installs the image in one step.

## Building without the private repository

```sh
nixos-rebuild build --flake .#minimal --impure --override-input private path:./private-example
```

To adapt this config: copy `private-example/` into your own private repository, point the
`private` input in `flake.nix` to it, then create `hosts/<name>/` from an existing host.
