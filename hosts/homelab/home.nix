{ pkgs, ... }:
{
  imports = [ ../shared/ssh.nix ];

  dotfiles = {
    shell.enable = true;
    neovim.enable = true;
    fonts.enable = true;
    coding-agents.enable = true;
  };

  home.username = "fveracoechea";
  home.homeDirectory = "/home/fveracoechea";

  programs.btop.package = pkgs.btop.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      (pkgs.fetchurl {
        name = "btop-fix-suspended-amd-gpu.patch";
        url = "https://github.com/aristocratos/btop/commit/ba0cc4af53afcce4963b515b328a2cb5641686c4.patch";
        hash = "sha256-pK2eCQnCnXK6P5DTikA8rYH56dGdyd9fI3Qa05I1wl4=";
      })
    ];
  });

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "github.com" = {
        IdentityFile = "~/.ssh/github_id";
        IdentitiesOnly = "yes";
        User = "git";
      };
      nixos-desktop = {
        HostName = "100.64.0.2";
        HostKeyAlias = "nixos-desktop";
        User = "fveracoechea";
        IdentityFile = "~/.ssh/herdr_nixos_desktop";
        IdentitiesOnly = "yes";
        BatchMode = "yes";
        StrictHostKeyChecking = "yes";
        UserKnownHostsFile = "none";
      };
    };
  };

  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
}
