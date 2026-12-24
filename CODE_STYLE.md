# Code Style

Use the reference for your task.

## Project conventions

- **Host and module placement:** Read [ADR-0001](docs/adr/0001-thin-hosts-with-focused-modules.md)
  before placing host settings, services, reusable modules, or their checks.
- **Module switches:** Read [ADR-0004](docs/adr/0004-dotfiles-enable-namespace.md) when adding a `dotfiles.*` switch or composing switches in a grouping.
- **Package selection:** Read [ADR-0007](docs/adr/0007-split-nixpkgs-channels-by-package-owner.md)
  when adding a dependency, choosing its channel, or holding it on a different channel.
- **Native app configuration:** Read [ADR-0005](docs/adr/0005-non-nix-config-in-top-level-config-directory.md)
  before editing app config or shared sources. For Hyprland Lua, see the [Hyprland guide](docs/hyprland-summary.md).
- **Formatting:** Format Nix files with `nixfmt`.
- **Comments:** Prefer self-explanatory code; reserve inline comments for decisions the code cannot convey.

## Upstream references

- Nix language: [Nix reference manual](https://nix.dev/manual/nix/latest/language/).
- System configuration: [NixOS manual](https://nixos.org/manual/nixos/stable/).
- User configuration: [Home Manager manual](https://nix-community.github.io/home-manager/).
