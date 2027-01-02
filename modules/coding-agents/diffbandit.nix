{
  lib,
  config,
  codingAgentPkgs,
  codingAgentPackages,
  ...
}:
let
  inherit (codingAgentPackages) diffbandit;
  exe = lib.getExe diffbandit;
  openTab = codingAgentPkgs.writeShellApplication {
    name = "herdr-open-diffbandit";
    runtimeInputs = [
      codingAgentPkgs.jq
      codingAgentPkgs.socat
    ];
    text = ''
      tab_id="$(
        jq -nc --arg workspace "$HERDR_ACTIVE_WORKSPACE_ID" --arg cwd "$PWD" --arg exe ${exe} '
          {
            id: "open-diffbandit",
            method: "layout.apply",
            params: {
              workspace_id: $workspace,
              tab_label: "DiffBandit",
              root: {type: "pane", cwd: $cwd, command: [$exe]}
            }
          }' |
          socat - "UNIX-CONNECT:$HERDR_SOCKET_PATH" |
          jq -er '.result.layout.tab_id'
      )"
      "$HERDR_BIN_PATH" tab focus "$tab_id" >/dev/null
    '';
  };
in
{
  config = lib.mkIf config.dotfiles.coding-agents.enable {
    home.packages = [
      diffbandit
      codingAgentPkgs.gh
    ];

    xdg.configFile."diffbandit/config.toml".source =
      (codingAgentPkgs.formats.toml { }).generate "diffbandit-config.toml"
        {
          theme = {
            name = "nvim-dark";
            transparent = true;
          };
        };

    programs.neovim.extraWrapperArgs = lib.mkIf config.programs.neovim.enable [
      "--set-default"
      "DIFFBANDIT_FFI_LIB"
      "${diffbandit}/lib/libdiffbandit_ffi.so"
    ];

    programs.git.settings.core.pager = lib.mkIf config.programs.git.enable (
      "${exe} pager --cells | ${lib.getExe codingAgentPkgs.less} -FRX"
    );

    programs.lazygit.settings.git.diffRenderers = lib.mkIf config.programs.lazygit.enable [
      {
        type = "stdinFilter";
        name = "diffbandit";
        colorArg = "never";
        command = "${exe} pager --width={{width}}";
      }
    ];

    programs.herdr.settings.keys.command = [
      {
        key = "prefix+t";
        type = "shell";
        command = lib.getExe openTab;
        description = "Open DiffBandit in a new tab";
      }
    ];
  };
}
