{
  pkgs,
  pkgs-stable,
  dotfilesPkgs,
  ...
}:
{
  imports = [ ../shared/ssh.nix ];

  dotfiles = {
    shell.enable = true;
    neovim.enable = true;
    gtk.enable = true;
    ghostty.enable = true;
    sunshine.enable = true;
    fonts.enable = true;
    gaming.enable = true;
    hex.enable = true;
    spotify.enable = true;
    coding-agents.enable = true;
    desktop-entries.enable = true;
    pro-audio.enable = true;
    hyprland.enable = true;
  };

  home.username = "fveracoechea";
  home.homeDirectory = "/home/fveracoechea";

  home.file.".face".source = ../../assets/face.jpg;
  home.file.".face.icon".source = ../../assets/face.jpg;

  home.packages = with pkgs; [
    vesktop
    google-chrome
    kooha
    python3
    nurl
    postman
    lutgen
    dotfilesPkgs.dev-manager-desktop
    dotfilesPkgs.railway
    # Zettlr 4.7.0 currently fails through python3.14-pyqt5's unsupported SIP
    # ABI v12. Return to Latest when the package builds and launches there.
    pkgs-stable.zettlr
    tiny-rdm
    tuxguitar
    glow
  ];

  programs.opencode.settings.mcp.servers.browse = {
    type = "local";
    command = [
      "${pkgs.openssh}/bin/ssh"
      "-T"
      "-o"
      "BatchMode=yes"
      "-o"
      "StrictHostKeyChecking=yes"
      "-o"
      "ConnectTimeout=5"
      "homelab"
      "exec env OPENCODE_BROWSER_AUTO_UPDATE=off OPENCODE_BROWSER_PORT=19988 browse mcp"
    ];
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      vps = {
        HostName = "168.231.68.183";
        User = "fveracoechea";
        IdentityFile = "~/.ssh/fveracoechea";
      };
      homelab = {
        HostName = "10.0.0.2";
        User = "fveracoechea";
        IdentityFile = "~/.ssh/fveracoechea";
      };
      "github.com" = {
        User = "git";
        IdentitiesOnly = "yes";
        IdentityFile = "~/.ssh/id_github_hypr";
      };
    };
  };

  # DO NOT CHANGE
  home.stateVersion = "24.05";
  programs.home-manager.enable = true;
}
