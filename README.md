# nix-config

My personal NixOS configuration, managed as a single flake with Home Manager.
It provisions a Wayland desktop built around [niri](https://github.com/YaLTeR/niri),
with kitty, Neovim, noctalia, Herdr, and zsh.

Agent harness includes Pi, Opencode, Antigravity-cli, & Claude Code.

## Overview

| Host | Flake attribute | System |
| ---- | --------------- | ------ |
| nixos | `.#nixos` | `x86_64-linux` |

- **nixpkgs** — `nixos-unstable`
- **home-manager** — `master`, following the same nixpkgs
- **Formatter** — `nixfmt-tree`
- **State version** — `26.11` (system and Home Manager)

## Layout

```
.
├── flake.nix                     # Flake inputs/outputs, wires up Home Manager
├── flake.lock                    # Pinned dependency revisions
├── configuration.nix             # System-level config (boot, services, users, fonts)
├── hardware-configuration.nix    # Machine-specific hardware scan (generated)
├── home.nix                      # User-level config (packages, shell, dotfiles)
└── dotfiles/
    ├── kitty/kitty.conf          # Terminal
    ├── niri/config.kdl           # Wayland compositor
    ├── noctalia/config.toml      # Desktop shell / bar
    ├── nvim/                     # Neovim (init.lua, mini.nvim, tree-sitter, LSP, colorschemes)
    └── pi/keybindings.json       # pi coding agent keybindings
```

## What's included

**System**
- systemd-boot (EFI)
- niri + noctalia shell/bar + noctalia greeter, power-profiles-daemon, upower
- Battery charge capped at 85%
- NetworkManager, Tailscale, OpenSSH (firewall allows SSH + `tailscale0`)
- Bluetooth, PipeWire, CUPS, fprintd (login stays password-only)
- Iosevka Nerd Font, Noto fonts, automatic weekly `nix-collect-garbage`
- KDE Kate and Okular

**Home**
- zsh (autosuggestions, syntax highlighting, powerlevel10k) + direnv/nix-direnv
- Firefox Developer Edition, git (SSH-signed commits)
- Neovim, built around mini.nvim
- Herdr desktop app + `herdr-core`
- bibata cursors, candy-icons
- Assorted tools: `btop`, `fzf`, `ripgrep`, `yazi`, `jq`, `gh`, `nodejs`,
  `go`, `clang`/`clang-tools`/`lldb`, `nixd`, `opencode`, `pi-coding-agent`,
  `visidata`, `qimgv`, `sqlit-tui`, `tree-sitter`, `nautilus`, …

## Usage

Rebuild the system (this also applies Home Manager):

```sh
sudo nixos-rebuild switch --flake .#nixos
```

Test a build without switching:

```sh
sudo nixos-rebuild build --flake .#nixos
```

Update all flake inputs:

```sh
nix flake update
```

Update a single input:

```sh
nix flake update home-manager
```

Update all custom packages under `pkgs/` (each only if its latest release
ships a Linux AppImage):

```sh
./scripts/update-pkgs.sh
```

Update a single package:

```sh
./scripts/update-quiet-md.sh
./scripts/update-figcraft.sh
```

Format Nix files:

```sh
nix fmt
```

Garbage-collect manually:

```sh
sudo nix-collect-garbage --delete-older-than 14d
```

## Fresh install

1. Partition and mount the target filesystem.
2. Generate hardware config for the new machine:

   ```sh
   nixos-generate-config --root /mnt
   ```

3. Copy `hardware-configuration.nix` over the one in this repo (it is
   machine-specific and will differ on other hardware).
4. Install:

   ```sh
   nixos-install --flake .#nixos
   ```

## Notes

- `hardware-configuration.nix` is specific to the current machine; review it
  before reusing this config on different hardware.
- Fingerprint enrollment is per-user after rebuilding:

  ```sh
  fprintd-enroll
  fprintd-verify
  ```
- The Tailscale firewall rules rely on the `tailscale0` interface; adjust them
  if you disable Tailscale.

## License

Personal configuration — use it as a reference, no warranty.
