{
  lib,
  config,
  pkgs,
  codingAgentPkgs ? pkgs,
  codingAgentPackages,
  codingAgentMcpPackage,
  ...
}:
let
  opencode = import ./opencode.nix {
    inherit
      lib
      codingAgentPkgs
      codingAgentPackages
      codingAgentMcpPackage
      ;
  };
  operator = codingAgentPackages.operator;
  editTools = "Write|Edit|MultiEdit|NotebookEdit";
  hooks = map (name: {
    type = "command";
    command = "${lib.getExe operator} claude-hooks ${name}";
  });
  upstreamThemes = "${config.programs.opencode.package.src}/packages/cli-rs/crates/ui/src/theme/generated/themes.json";
  transparentCatppuccin =
    pkgs.runCommand "opencode-catppuccin-system.json" { nativeBuildInputs = [ pkgs.jq ]; }
      ''
        jq -e '
          .themes[] | select(.name == "catppuccin") | .document
          | .base.background.base = "transparent"
          | .dark.background.base = "transparent"
          | .light.hue.purple["400"] = "#8839ef"
          | .dark.hue.purple["400"] = "#cba6f7"
        ' ${upstreamThemes} > "$out"
      '';
in
{
  imports = [
    ./herdr.nix
    ./hunk.nix
  ];

  options.dotfiles.coding-agents.enable = lib.mkEnableOption "Home coding agents with Herdr, OpenCode, Operator, Hunk, and language tooling";

  config = lib.mkIf config.dotfiles.coding-agents.enable {
    xdg.configFile."opencode/themes/catppuccin-system.json".source = transparentCatppuccin;
    xdg.configFile."opencode/plugins/operator.ts".source =
      "${operator}/share/opencode/plugins/operator.ts";
    home.packages = with codingAgentPkgs; [
      operator
      bun
      python3
      nixd
      nixfmt
      typescript-language-server
      oxfmt
      lsof
      # Latest depends on broken fastmcp-slim. Return when its MCP 2 support is fixed.
      codingAgentMcpPackage
    ];

    programs.opencode = {
      enable = true;
      context = "${operator.src}/agents/AGENTS.md";
      inherit (opencode) skills;
      settings = opencode.settings // {
        model = lib.mkDefault opencode.settings.model;
      };
      cli = import ./cli.nix;
      validateFiles = {
        config = true;
        cli = true;
      };
    };

    programs.claude-code = {
      enable = true;
      package = codingAgentPkgs.claude-code;
      skills = opencode.operatorSkills;
      settings.hooks = {
        PreToolUse = [
          {
            matcher = "Bash";
            hooks = hooks [
              "block-prettier"
              "bun-only"
              "bun-run-test"
              "no-co-authored-by"
            ];
          }
          {
            matcher = "Skill|${editTools}";
            hooks = hooks [ "adr-gate" ];
          }
        ];
        PostToolUse = [
          {
            matcher = editTools;
            hooks = hooks [
              "format-on-save"
              "structure"
              "code-style"
            ];
          }
        ];
        SessionEnd = [ { hooks = hooks [ "adr-gate" ]; } ];
      };
    };
  };
}
