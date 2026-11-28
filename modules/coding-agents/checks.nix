{
  pkgs,
  desktop,
  homelab,
}:
let
  home = desktop.home-manager.users.fveracoechea;
  serverHome = homelab.home-manager.users.fveracoechea;
  sharedService = serverHome.systemd.user.services.opencode;
  browse = serverHome.programs.opencode.settings.mcp.servers.browse;
  hunk = pkgs.lib.findFirst (
    package: pkgs.lib.getName package == "hunk"
  ) (throw "Hunk is missing from the desktop Home packages") home.home.packages;
in
assert !homelab.dotfiles.coding-agents.web.enable;
assert !(homelab.systemd.services ? opencode-web);
assert homelab.users.users.fveracoechea.linger;
assert sharedService.Install.WantedBy == [ "default.target" ];
assert sharedService.Service.UMask == "0077";
assert browse.type == "local";
assert browse.environment.OPENCODE_BROWSER_AUTO_UPDATE == "off";
assert browse.environment.OPENCODE_BROWSER_PORT == "19988";
assert
  (builtins.fromJSON serverHome.xdg.configFile."browse/config.json".text).hostname == "0.0.0.0";
assert builtins.elem 19988 homelab.networking.firewall.interfaces.tailscale0.allowedTCPPorts;
assert !(builtins.elem 19988 homelab.networking.firewall.allowedTCPPorts);
assert !(home.programs.opencode.settings.mcp.servers ? browse);
{
  herdr-assets = pkgs.runCommand "herdr-assets" { } ''
    ${home.programs.herdr.package}/bin/herdr --version
    ${serverHome.programs.herdr.package}/bin/herdr --version
    cmp ${home.xdg.configFile."opencode/skills/herdr".source}/SKILL.md \
      ${home.programs.herdr.package}/share/skills/herdr/herdr/SKILL.md
    cmp ${serverHome.xdg.configFile."opencode/skills/herdr".source}/SKILL.md \
      ${serverHome.programs.herdr.package}/share/skills/herdr/herdr/SKILL.md
    cmp ${home.xdg.configFile."opencode/herdr-opencode/tui.js".source} \
      ${home.programs.herdr.package}/share/herdr/integrations/opencode/herdr-tui-session.js
    cmp ${serverHome.xdg.configFile."opencode/herdr-opencode/tui.js".source} \
      ${serverHome.programs.herdr.package}/share/herdr/integrations/opencode/herdr-tui-session.js
    touch $out
  '';

  hunk-skills = pkgs.runCommand "hunk-skills" { } ''
    bundled_skill=$(${hunk}/bin/hunk skill path)
    cmp ${home.xdg.configFile."opencode/skills/hunk-review".source}/SKILL.md "$bundled_skill"
    cmp ${serverHome.xdg.configFile."opencode/skills/hunk-review".source}/SKILL.md "$bundled_skill"
    touch $out
  '';

  hunk-highlighting =
    pkgs.runCommand "hunk-highlighting"
      {
        nativeBuildInputs = [ pkgs.python3 ];
      }
      ''
        python ${./hunk-highlighting.py} ${hunk}/bin/hunk ${home.xdg.configFile."hunk/config.toml".source}
        touch $out
      '';

  coding-agents-evaluation = pkgs.writeText "coding-agents-evaluation.json" (
    builtins.toJSON {
      desktop = {
        inherit (home.programs.opencode)
          enable
          package
          settings
          cli
          validateFiles
          ;
        herdr = home.programs.herdr.settings;
      };
      homelab = {
        inherit (serverHome.programs.opencode)
          enable
          package
          settings
          cli
          validateFiles
          ;
        herdr = serverHome.programs.herdr.settings;
        web = {
          dedicated = homelab.dotfiles.coding-agents.web.enable;
          service = sharedService;
          linger = homelab.users.users.fveracoechea.linger;
          proxy = homelab.services.caddy.virtualHosts."opencode.veracoechea.com".extraConfig;
        };
      };
    }
  );
}
