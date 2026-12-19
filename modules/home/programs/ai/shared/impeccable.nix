#=====================================================================#
# IMPECCABLE - FRONTEND DESIGN SKILL FOR CLAUDE CODE AND OPENCODE
#=====================================================================#
#- One /impeccable skill with 24 design commands, pinned from upstream.
#- Claude gets the plugin's skill and subagents but not its hooks (they
#- would run on every Edit/Write in every project); `/impeccable hooks on`
#- wires them into one project's .claude/settings.local.json instead.
{
  lib,
  pkgs,
  user,
  ...
}: let
  #--- Bump rev and engine together: the skill's scripts/VERSION names the engine
  src = pkgs.fetchFromGitHub {
    owner = "pbakaus";
    repo = "impeccable";
    rev = "28f5b646621cecfd9b632d0064ca1f1bd9cb5076"; # plugin 4.13.16
    hash = "sha256-fdaZAUqs7StIbM/UJJqmbQcqCBMnybB9pT8CqTc6OG0=";
  };
  #--- Static binary. executable = true makes this a NAR hash, so check a bump's
  #--- file against scripts/engine-checksums.txt before taking the new hash
  engine = pkgs.fetchurl {
    url = "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.51/impeccable-linux-x64";
    hash = "sha256-AX/KK32j6gNaUti4dqxMX0kznvt813TjOqK/Tw1zKmA=";
    executable = true;
  };
  agents = ["asset-producer" "documenter" "finish-reviewer" "manual-edit-applier" "motion-reviewer"];
in {
  config = lib.mkMerge [
    {
      #--- The launcher runs this instead of downloading the engine into ~/.cache
      home.sessionVariables = {
        IMPECCABLE_BIN = "${engine}";
        IMPECCABLE_NO_TELEMETRY = "1";
      };
    }
    (lib.mkIf (user.claude.enable && user.claude.impeccable) {
      programs.claude-code = {
        skills.impeccable = "${src}/plugin/skills/impeccable";
        agents = lib.genAttrs (map (a: "impeccable-${a}") agents) (n: "${src}/plugin/agents/${n}.md");
      };
    })
    #--- The .agents copy's fallback paths match ~/.agents/skills, which opencode reads
    (lib.mkIf (user.opencode.enable && user.opencode.impeccable) {
      home.file.".agents/skills/impeccable".source = "${src}/.agents/skills/impeccable";
      programs.opencode.commands.impeccable = "${src}/.opencode/commands/impeccable.md";
    })
  ];
}
