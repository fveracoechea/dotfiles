{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.dotfiles.glow.enable = lib.mkEnableOption "Glow Markdown viewer";

  config = lib.mkIf config.dotfiles.glow.enable {
    home.packages = [ pkgs.glow ];

    xdg.configFile."glow/glow.yml".text = ''
      width: 85
      pager: true
    '';
  };
}
