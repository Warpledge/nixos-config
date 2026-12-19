#=====================================================================#
# CLAUDE CODE - ANTHROPIC AI CODING AGENT
#=====================================================================#
{
  config,
  lib,
  machine,
  pkgs,
  user,
  ...
}: let
  c = user.claude;
  #--- The band's store copy, with the repo a rebuild builds, its prompts' switch and
  #--- the voice socket (empty hides the voice row)
  usageBand = pkgs.runCommandLocal "claude-usage-band" {} ''
    cp -r ${./mods/usage-band} $out
    chmod -R u+w $out
    substituteInPlace $out/hooks/register.tsx \
      --replace-fail __FLAKE_PATH__ ${lib.escapeShellArg machine.flakePath} \
      --replace-fail __REBUILD_PROMPT__ ${
      if c.mods.rebuildPrompt
      then "1"
      else "0"
    } \
      --replace-fail __VOICE_SOCKET__ ${lib.escapeShellArg (
      if c.mods.voice
      then config.ai.voice.socketPath
      else ""
    )}
  '';
  #--- The voice mod's store copy, with the shared daemon's socket and speak-line text
  voiceMod = pkgs.runCommandLocal "claude-voice" {} ''
    cp -r ${./mods/voice} $out
    chmod -R u+w $out
    substituteInPlace $out/hooks/register.tsx \
      --replace-fail __VOICE_SOCKET__ ${lib.escapeShellArg config.ai.voice.socketPath} \
      --replace-fail __SPEAK_INSTRUCTION__ ${
      lib.escapeShellArg (builtins.toJSON (builtins.readFile config.ai.voice.instruction))
    }
  '';
  #--- Anthropic's sample mods (Blast Radius, Replay Theater) share one repo
  playground = pkgs.fetchFromGitHub {
    owner = "anthropics";
    repo = "claude-code-playground";
    rev = "569c5283d9a0a7ee7938df85bb32e4f48cbb8c86";
    hash = "sha256-rOT2rtXNPayZQEkd2Gbr+9dxClaloxAOoOlDcZp3VQY=";
  };
  on = lib.filterAttrs (_: v: v);
  #--- Settings keys are camelCase (addApp), Claude Code's names kebab-case (add-app)
  kebab = s:
    lib.concatMapStrings (ch:
      if ch != lib.toLower ch
      then "-${lib.toLower ch}"
      else ch) (lib.stringToCharacters s);

  #--- Claude-only skill metadata, keyed by the names in claude.skills. Shared
  #--- skills hold no Claude frontmatter, so this is injected into Claude's copy.
  skillMeta = {
    apparmorCheck = {
      context = "fork";
      agent = "general-purpose";
      model = "haiku";
    };
    commit = {
      argument-hint = "what changed and why, plus any approved grouping";
      context = "fork";
      agent = "general-purpose";
      model = "sonnet";
    };
    flakeUpdate = {"disable-model-invocation" = "true";};
    handoff = {argument-hint = "\"resume\" to pick up the waiting note; anything else is a focus for the note";};
  };

  #--- Claude forked skills that need the caller's argument in their body
  skillAppend = {
    commit = "Caller's note on what changed and why: $ARGUMENTS";
  };

  #--- A skill's or subagent's file with its frontmatter fields set
  setFrontmatter = fields: file: ''
    awk -v meta=${lib.escapeShellArg (lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k}: ${v}") fields))} '
      BEGIN {
        n = split(meta, lines, "\n")
        for (i = 1; i <= n; i++) {
          split(lines[i], p, ":"); keys[p[1]] = 1
        }
      }
      NR == 1 && /^---$/ { print; fm = 1; next }
      fm && /^---$/ {
        n = split(meta, lines, "\n")
        for (i = 1; i <= n; i++) if (lines[i] != "") print lines[i]
        print "---"
        fm = 0; next
      }
      fm && /^[A-Za-z0-9_-]+:/ {
        key = $0; sub(/:.*/, "", key)
        if (key in keys) next
      }
      { print }' ${file}'';
  skill = name: let
    key = kebab name;
    shared = ../shared/skills + "/${key}";
    src =
      if builtins.pathExists shared
      then shared
      else ./skills + "/${key}";
    fields =
      (skillMeta.${name} or {})
      // lib.optionalAttrs (c.skillModels.${name} != null) {model = c.skillModels.${name};};
  in
    if fields == {}
    then src
    else
      pkgs.runCommand "skill-${key}" {} ''
        cp -r ${src} $out && chmod -R u+w $out
        ${
          if skillAppend.${name} or "" != ""
          then ''
            {
              ${setFrontmatter fields "${src}/SKILL.md"}
              printf '\n%s\n' ${lib.escapeShellArg skillAppend.${name}}
            } > $out/SKILL.md
          ''
          else "${setFrontmatter fields "${src}/SKILL.md"} > $out/SKILL.md"
        }
      '';
  agent = name: let
    src = ./agents + "/${kebab name}.md";
    model = c.agentModels.${name};
  in
    if model == null
    then src
    else pkgs.runCommand "${kebab name}.md" {} "${setFrontmatter {inherit model;} src} > $out";

  #--- claude.connectors keys -> the server names Claude Code gives them
  connectorNames = {
    gmail = "Gmail";
    googleCalendar = "Google Calendar";
    googleDrive = "Google Drive";
    claudeDocs = "Claude Docs";
  };

  #--- What the repo sets in ~/.claude/settings.json (mutable-merge.jq keeps
  #--- in-app changes); Omni Settings' reset on Claude Code puts these back
  declared =
    lib.filterAttrs (_: v: v != {} && v != []) {
      enabledPlugins = {
        "cc-plugin-you-should-know@builtin" = c.builtins.youShouldKnow;
        "cc-plugin-agents-md@builtin" = c.builtins.agentsMd;
      };
      pluginConfigs."cc-plugin-agents-md@builtin".options.instructionFiles = c.builtins.agentsMdFiles;
      skillOverrides =
        lib.mapAttrs' (n: v: lib.nameValuePair (kebab n) v) (lib.filterAttrs (_: v: v != "on") c.skills)
        // lib.mapAttrs' (n: _: lib.nameValuePair (kebab n) "off") (lib.filterAttrs (_: v: !v) c.accountSkills);
      deniedMcpServers =
        lib.mapAttrsToList (n: _: {serverName = "claude.ai ${connectorNames.${n}}";})
        (lib.filterAttrs (_: v: !v) c.connectors)
        #--- Claude Desktop's Code-tab checklist; it asks for a call on nearly every turn
        ++ lib.optional (!c.desktopPlanList) {serverName = "ccd_turn";};
    }
    // lib.optionalAttrs (c.model != null) {inherit (c) model;}
    // lib.optionalAttrs (c.effort != null) {effortLevel = c.effort;}
    // lib.optionalAttrs (c.outputStyle != null) {inherit (c) outputStyle;}
    // lib.optionalAttrs c.statusLine {
      statusLine = {
        type = "command";
        command = "${pkgs.writeShellScript "claude-statusline" ''
          ${lib.getExe pkgs.jq} -r '"Context \(.context_window.used_percentage // 0 | floor)%"'
        ''}";
      };
    };
in {
  config = lib.mkIf c.enable {
    #--------------------------------------------------------------------#
    #-- Package Installation
    #--------------------------------------------------------------------#
    #--- An env var, not settings.env: setting programs.claude-code.settings makes
    #--- ~/.claude/settings.json read-only. DISABLE_TELEMETRY would drop feature flags.
    home.sessionVariables.DISABLE_ERROR_REPORTING = "1";

    programs.claude-code = {
      enable = true;
      enableMcpIntegration = true;

      #--- Official marketplace plugins, pinned; installed as plugin dirs,
      #--- not via settings.json
      plugins = let
        official = pkgs.fetchFromGitHub {
          owner = "anthropics";
          repo = "claude-plugins-official";
          rev = "d4226d062928f8d9505dbdeadd10217d23361052";
          hash = "sha256-gdxtwbZnIxc0l1379a9suBLvdUnWoptOsddJySFfxV0=";
        };
      in
        #--- claude.plugins.<name>, each a folder in the official repo
        lib.mapAttrs' (n: _: lib.nameValuePair (kebab n) "${official}/plugins/${kebab n}")
        (on c.plugins);

      #--- Repo-local skills and subagents (synced to every host through this module),
      #--- one per name in claude.skills and claude.agents. A skill's visibility
      #--- goes through skillOverrides; an agent set off is left out.
      skills = lib.mapAttrs' (n: _: lib.nameValuePair (kebab n) (skill n)) c.skills;
      agents =
        lib.mapAttrs' (n: _: lib.nameValuePair (kebab n) (agent n))
        (lib.filterAttrs (_: v: v == "on") c.agents);

      #--- Language servers (go into the generated "hm" plugin, not settings.json)
      lspServers = {
        nix = {
          command = lib.getExe pkgs.nixd;
          extensionToLanguage.".nix" = "nix";
        };
        lua = {
          command = lib.getExe pkgs.lua-language-server;
          extensionToLanguage.".lua" = "lua";
        };
        bash = {
          command = lib.getExe pkgs.bash-language-server;
          args = ["start"];
          extensionToLanguage = {
            ".sh" = "shellscript";
            ".bash" = "shellscript";
          };
        };
        markdown = {
          command = lib.getExe pkgs.marksman;
          args = ["server"];
          extensionToLanguage.".md" = "markdown";
        };
      };
    };

    #--- gitleaks: the commit skill's secret scan
    #--- python3: the skill-creator and claude-security plugins' scripts
    #--- ruff: the edit hook's check on Omni Settings' Python
    #--- inotify-tools, pandoc, poppler-utils: File Tree's live updates and previews
    home.packages =
      [pkgs.gitleaks pkgs.python3 pkgs.ruff]
      ++ lib.optionals c.mods.fileTree [pkgs.inotify-tools pkgs.pandoc pkgs.poppler-utils];

    #--- Turn off Claude-drafted feedback (the SendFeedback tool)
    home.sessionVariables.CLAUDE_CODE_SEND_FEEDBACK = "0";

    #--------------------------------------------------------------------#
    #-- Mods and Settings
    #--------------------------------------------------------------------#
    #--- Mods, each behind claude.mods.<name>. Linked whole, not through
    #--- programs.claude-code.plugins: its per-file links fail the hooks path check
    home.file.".claude/skills/usage-band" = lib.mkIf c.mods.usageBand {
      source = usageBand;
    };
    #--- Speaks reply summaries through the shared Kokoro daemon (ai/shared/voice/)
    home.file.".claude/skills/voice" = lib.mkIf c.mods.voice {
      source = voiceMod;
    };
    #--- The patch adds the matugen skin and drops the daily update check
    home.file.".claude/skills/skins" = lib.mkIf c.mods.skins {
      source = pkgs.applyPatches {
        name = "claude-skins";
        src = pkgs.fetchFromGitHub {
          owner = "hellosverre";
          repo = "claude-skins";
          rev = "985ad63fdb3483bbb98f61cf57955cac3f56a449";
          hash = "sha256-xxwF6PSg8xPPXTs3J4DGpiq2N5k2CWBkK/32OnuYhHo=";
        };
        patches = [./mods/skins-matugen.patch];
      };
    };
    matugen.templates = lib.mkMerge [
      (lib.mkIf c.mods.skins {
        claude-skins = {
          input = ../../../../theme/matugen/claude-skins.json;
          output = "${config.xdg.configHome}/claude-skins/matugen.json";
        };
      })
      (lib.mkIf c.mods.usageBand {
        claude-usage-band = {
          input = ../../../../theme/matugen/claude-usage-band.json;
          output = "${config.xdg.configHome}/claude-usage-band/matugen.json";
        };
      })
    ];
    home.file.".claude/skills/filetree" = lib.mkIf c.mods.fileTree {
      source = pkgs.fetchFromGitHub {
        owner = "data-goblin";
        repo = "claude-code-filetree";
        rev = "6bc23f6d824242bea16e53e097051bfa8bcd34a2";
        hash = "sha256-HXNdr4oCJ9kWEdeDHxUDZm+h1pihEk7anbaKUZzzXj8=";
      };
    };
    home.file.".claude/skills/savvy-progress" = lib.mkIf c.mods.savvyProgress {
      source = "${pkgs.fetchFromGitHub {
        owner = "JohnnyVizz";
        repo = "claude-kit";
        rev = "c871c153ead54ad9547cc717d0f3e5a676c73986";
        hash = "sha256-JbCloQU/u0hm9QtUVCQwOFBy0NDbtXMYO9yNPhPMgBw=";
      }}/plugins/savvy-progress";
    };
    home.file.".claude/skills/blast-radius" = lib.mkIf c.mods.blastRadius {
      source = "${playground}/claude-code/mods/blast-radius";
    };
    home.file.".claude/skills/replay-theater" = lib.mkIf c.mods.replayTheater {
      source = "${playground}/claude-code/mods/replay-theater";
    };

    #--- Merges `declared` into settings.json the way zed.nix does, so the rest
    #--- of the file and in-app changes stay
    home.activation.claudeSettings = lib.hm.dag.entryAfter ["writeBoundary"] (let
      jq = lib.getExe pkgs.jq;
    in ''
      dir="$HOME/.claude"
      declarative_file="$dir/declarative-settings.json"
      settings_file="$dir/settings.json"
      new_file=${pkgs.writeText "claude-declarative-settings.json" (builtins.toJSON declared)}

      if [[ -v DRY_RUN ]]; then
        echo "Would merge $new_file into $settings_file"
      else
        mkdir -p "$dir"
        if ! ${jq} -e . "$settings_file" > /dev/null 2>&1; then
          cp --no-preserve=mode "$new_file" "$settings_file"
        else
          ${jq} -e . "$declarative_file" > /dev/null 2>&1 \
            || echo '{}' > "$declarative_file"
          merged="$(${jq} --slurpfile old "$declarative_file" \
            --slurpfile new "$new_file" --argjson locked '[]' \
            -f ${../../../../../lib/mutable-merge.jq} "$settings_file")"
          printf '%s\n' "$merged" > "$settings_file"
        fi
        # Also what Omni Settings' Claude Code reset puts back into settings.json
        cp --no-preserve=mode "$new_file" "$declarative_file"
      fi
    '');
  };
}
