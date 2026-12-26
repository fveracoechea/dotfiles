{ ... }: {
  imports = [ ../shared/ssh.nix ];

  dotfiles = {
    shell.enable = true;
    neovim.enable = true;
    fonts.enable = true;
    coding-agents.enable = true;
  };

  home.username = "fveracoechea";
  home.homeDirectory = "/home/fveracoechea";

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
