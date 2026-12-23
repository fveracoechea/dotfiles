{
  codingAgentPackages,
  codingAgentPkgs,
  config,
  lib,
  ...
}:
let
  neovim = config.programs.neovim.finalPackage;
  nvim = codingAgentPackages.herdr-nvim-tui.override { inherit neovim; };
  gitview = codingAgentPackages.herdr-gitview.override { inherit neovim; };
  operator = codingAgentPackages.operator;
  herdr = lib.getExe config.programs.herdr.package;
  register = codingAgentPkgs.writeShellApplication {
    name = "register-herdr-extensions";
    runtimeInputs = [ codingAgentPkgs.jq ];
    text = ''
      register() {
        local id="$1" package="$2" path="$3" pname="$4" previous_root="''${5:-}"
        local root="$package/$path" entry current enabled=--enabled
        entry="$(${herdr} plugin list --plugin "$id" --json | jq -ce '.result.plugins[0] // {}')"
        current="$(jq -r '.plugin_root // ""' <<< "$entry")"
        case "$current" in
          "$root") return ;;
          "" | "$previous_root" | ${builtins.storeDir}/*-"$pname"-*/"$path") ;;
          *)
            printf 'Leaving existing Herdr plugin %s linked to %s\n' "$id" "$current"
            return
            ;;
        esac
        if jq -e '.enabled == false' <<< "$entry" >/dev/null; then
          enabled=--disabled
        fi
        ${herdr} plugin link "$root" "$enabled" >/dev/null
      }
      register chmarax.herdr-nvim ${nvim} ${nvim.pluginPath} ${nvim.pname}
      register chmarax.gitview ${gitview} ${gitview.pluginPath} ${gitview.pname}
      register operator ${operator} ${operator.release}/src/modules/herdr-plugin ${operator.pname} \
        "''${XDG_STATE_HOME:-$HOME/.local/state}/operator/herdr-plugin"
    '';
  };
in
{
  config =
    lib.mkIf
      (
        config.dotfiles.coding-agents.enable
        && config.programs.neovim.enable
        && codingAgentPkgs.stdenv.hostPlatform.system == "x86_64-linux"
      )
      {
        home.packages = [
          nvim
          gitview
        ];
        home.activation.herdrExtensions = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
          run ${lib.getExe register}
        '';
        programs.herdr.settings.keys.command = [
          {
            key = "prefix+i";
            type = "plugin_action";
            command = "chmarax.herdr-nvim.toggle";
            description = "Neovim sidebar";
          }
          {
            key = "prefix+f";
            type = "plugin_action";
            command = "chmarax.herdr-nvim.pick-file";
            description = "Find a file in Neovim";
          }
          {
            key = "prefix+m";
            type = "plugin_action";
            command = "chmarax.gitview.toggle";
            description = "Git view sidebar";
          }
          {
            key = "prefix+t";
            type = "plugin_action";
            command = "chmarax.gitview.toggle-tab";
            description = "Git view tab";
          }
        ];
      };
}
