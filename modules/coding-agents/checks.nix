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
  desktopBrowse = home.programs.opencode.settings.mcp.servers.browse;
  diffbandit = pkgs.lib.findFirst (
    package: pkgs.lib.getName package == "diffbandit"
  ) (throw "DiffBandit is missing from the desktop Home packages") home.home.packages;
  manualNvimExtension = pkgs.writeTextDir "share/herdr/plugins/chmarax.herdr-nvim/herdr-plugin.toml" ''
    id = "chmarax.herdr-nvim"
    name = "Previous Neovim extension"
    version = "0.1.0"
    min_herdr_version = "0.7.5"
    platforms = ["linux"]
  '';
  previousNvimExtension = pkgs.runCommand "herdr-nvim-tui-0.1.0" { } ''
    cp -r ${manualNvimExtension} "$out"
  '';
  previousGitView = pkgs.writeTextDir "share/herdr/plugins/chmarax.gitview/herdr-plugin.toml" ''
    id = "chmarax.gitview"
    name = "Previous GitView extension"
    version = "0.6.0"
    min_herdr_version = "0.7.5"
    platforms = ["linux"]
  '';
  managedGitView = pkgs.runCommand "herdr-gitview-0.6.0" { } ''
    cp -r ${previousGitView} "$out"
  '';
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
assert desktopBrowse.type == "local";
assert builtins.elem "homelab" desktopBrowse.command;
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

  herdr-extensions =
    pkgs.runCommand "herdr-extensions"
      {
        nativeBuildInputs = [
          pkgs.jq
        ];
      }
      ''
        export HOME="$TMPDIR/home"
        export XDG_CONFIG_HOME="$HOME/.config" XDG_STATE_HOME="$HOME/.local/state"
        export HERDR_SOCKET_PATH="$TMPDIR/no-server.sock"
        mkdir -p "$HOME"
        herdr=${pkgs.lib.getExe home.programs.herdr.package}
        run() { "$@"; }

        "$herdr" plugin link ${managedGitView}/share/herdr/plugins/chmarax.gitview >/dev/null
        ${home.home.activation.herdrExtensions.data}
        "$herdr" plugin list --plugin chmarax.gitview --json \
          | jq -e '.result.plugins == []'
        nvimRoot=$("$herdr" plugin list --plugin chmarax.herdr-nvim --json | jq -er '
          .result.plugins[0] | select(.enabled and .version == "1.3.1")
          | select([.actions[].id] | index("toggle") and index("pick-file")) | .plugin_root
        ')
        test -f "$nvimRoot/lua/herdr-nvim/init.lua"
        status=0
        "$nvimRoot/bin/herdr-nvim" 2> nvim-usage || status=$?
        test "$status" -eq 2
        grep -q 'usage: herdr-nvim' nvim-usage
        "$herdr" plugin link ${previousNvimExtension}/share/herdr/plugins/chmarax.herdr-nvim --disabled >/dev/null
        ${serverHome.home.activation.herdrExtensions.data}
        "$herdr" plugin list --plugin chmarax.herdr-nvim --json \
          | jq -e '.result.plugins[0] | .version == "1.3.1" and (.enabled | not)'

        "$herdr" plugin link ${manualNvimExtension}/share/herdr/plugins/chmarax.herdr-nvim --disabled >/dev/null
        ${home.home.activation.herdrExtensions.data}
        "$herdr" plugin list --plugin chmarax.herdr-nvim --json \
          | jq -e '.result.plugins[0] | .version == "0.1.0" and (.enabled | not)'
        touch "$out"
      '';

  diffbandit-pager = pkgs.runCommand "diffbandit-pager" { } ''
    export XDG_CACHE_HOME="$TMPDIR/cache"
    export DIFFBANDIT_CONFIG=${home.xdg.configFile."diffbandit/config.toml".source}
    mkdir -p "$XDG_CACHE_HOME/nvim/diffbandit"
    printf '%s\n' '{"syntax":{"str":[32,64,96]}}' \
      > "$XDG_CACHE_HOME/nvim/diffbandit/pager-theme-dark.json"
    ${diffbandit}/bin/diffbandit pager --cells --color=always --width=100 > rendered <<'PATCH'
    diff --git a/example.ts b/example.ts
    --- a/example.ts
    +++ b/example.ts
    @@ -1 +1 @@
    -const greeting = "hello"
    +const greeting = "world"
    PATCH
    grep -qF $'\e[0;38;2;32;64;96;' rendered
    touch "$out"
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
