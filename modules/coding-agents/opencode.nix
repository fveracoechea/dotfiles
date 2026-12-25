{
  lib,
  codingAgentPkgs,
  codingAgentMcpPackage,
  codingAgentPackages,
}:
let
  operator = codingAgentPackages.operator;
  operatorSkills = lib.genAttrs operator.skills (name: "${operator}/share/skills/operator/${name}");
  formatWithOxfmt = codingAgentPkgs.writeShellScript "opencode-oxfmt" ''
    file="$(${codingAgentPkgs.coreutils}/bin/realpath -- "$1")"
    dir="''${file%/*}"
    while [ -n "$dir" ]; do
      if [ -x "$dir/node_modules/.bin/oxfmt" ]; then
        exec ${lib.getExe codingAgentPackages.bun} --bun "$dir/node_modules/.bin/oxfmt" --no-error-on-unmatched-pattern "$1"
      fi
      dir="''${dir%/*}"
    done
    exec ${lib.getExe codingAgentPkgs.oxfmt} --no-error-on-unmatched-pattern "$1"
  '';
in
{
  skills = operatorSkills // {
    herdr = "${codingAgentPkgs.herdr}/share/skills/herdr/herdr";
    hunk-review = "${codingAgentPkgs.hunk}/share/skills/hunk/hunk-review";
  };
  settings = {
    update = "disable";
    model = "openai/gpt-6.2-sol";
    formatter = {
      oxfmt = {
        command = [
          "${formatWithOxfmt}"
          "$FILE"
        ];
        extensions = [
          ".js"
          ".jsx"
          ".mjs"
          ".cjs"
          ".ts"
          ".tsx"
          ".mts"
          ".cts"
          ".json"
          ".jsonc"
          ".css"
          ".md"
        ];
      };
      nixfmt = {
        command = [
          (lib.getExe codingAgentPkgs.nixfmt)
          "$FILE"
        ];
        extensions = [ ".nix" ];
      };
    };
    mcp.servers.nix-mcp = {
      type = "local";
      command = [ (lib.getExe codingAgentMcpPackage) ];
    };
    compaction = {
      buffer = "35%";
      keep.tokens = 25000;
    };
    agents = {
      plan.disabled = true;
      build.model = "openai/gpt-6.2-sol#medium";
    };
    permissions = [
      {
        action = "*";
        resource = "*";
        effect = "allow";
      }
    ];
    experimental.todo = true;
    websearch.provider = "exa";
    providers = {
      openai = {
        settings.compaction.type = "native";
        models = {
          "gpt-6.1-sol" = {
            settings.reasoningEffort = "medium";
          };
          "gpt-6.2-sol" = {
            settings.reasoningEffort = "medium";
          };
        };
      };
      openrouter = {
        body.provider = {
          sort = "throughput";
          only = [
            "baseten"
            "novita"
            "fireworks"
            "moonshotai"
          ];
          allow_fallbacks = true;
          data_collection = "deny";
          zdr = true;
        };
      };
    };
    lsp = {
      nixd = {
        command = [ "nixd" ];
        extensions = [ ".nix" ];
      };
      typescript = {
        command = [
          "typescript-language-server"
          "--stdio"
        ];
        extensions = [
          ".js"
          ".jsx"
          ".ts"
          ".tsx"
          ".mjs"
          ".cjs"
          ".mts"
          ".cts"
        ];
      };
    };
  };
}
