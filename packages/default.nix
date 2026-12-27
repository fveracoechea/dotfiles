# Custom Packages and flake-input wrappers. Consumers read `dotfilesPkgs.<name>`
# so no call site touches `inputs` or the host system directly. All entries use
# the latest channel `pkgs`.
{
  pkgs,
  inputs,
}:
let
  herdr-nvim-tui = pkgs.callPackage ./herdr-nvim-tui.nix { };
in
{
  inherit herdr-nvim-tui;
  browse = pkgs.callPackage ./browse.nix { };
  bun = pkgs.callPackage ./bun.nix { };
  dev-manager-desktop =
    inputs.dev-manager-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default;
  herdr-gitview = pkgs.callPackage ./herdr-gitview.nix { };
  herdr-nvim = pkgs.callPackage ./herdr-nvim.nix { inherit (herdr-nvim-tui) src version; };
  homescreen-server = inputs.homescreen-server.packages.${pkgs.stdenv.hostPlatform.system}.app-server;
  homescreen-tv = inputs.homescreen.packages.${pkgs.stdenv.hostPlatform.system}.tv-ipk;
  operator = inputs.operator.packages.${pkgs.stdenv.hostPlatform.system}.default;
  railway = pkgs.callPackage ./railway.nix { };

  tmux-powerkit = inputs.tmux-powerkit.packages.${pkgs.stdenv.hostPlatform.system}.default;
}
