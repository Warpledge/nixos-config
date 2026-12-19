#=====================================================================#
# OPENCODE - OPEN SOURCE AI CODING AGENT
#=====================================================================#
{
  config,
  lib,
  machine,
  pkgs,
  user,
  ...
}: let
  parts = user.opencode.plugins;
  flag = on:
    if on
    then "1"
    else "0";
  #--- Token files, keys and agent state the read and edit tools never touch;
  #--- shell still reads them (moku-bump reads its token that way)
  secretPolicies = lib.concatMap (resource:
    map (action: {
      action = "tool.use";
      resource = "${action}:${resource}";
      effect = "deny";
    }) ["read" "edit"]) [
    "*/.nixos-config-mcp/*"
    "*/.ssh/*"
    "*/.config/gh/*"
    "*/.local/share/opencode/*"
    "*/.config/opencode/service.json"
  ];
  #--- The binary's own completion rather than Carapace's generic opencode spec
  completion = pkgs.runCommandLocal "opencode-zsh-completion" {} ''
    HOME=$TMPDIR ${lib.getExe pkgs.opencode} --completions zsh > $out
  '';
  #--- The plugin's parts read their switch from the file, so one turned off draws
  #--- nothing; the server part reads the sign-in either way
  plugin = pkgs.runCommandLocal "opencode-usage-bar" {} ''
    cp -r ${./plugins/usage-bar} $out
    chmod -R u+w $out
    substituteInPlace $out/tui.tsx --replace-fail __TUI__ ${flag parts.usageBar}
    substituteInPlace $out/server.ts \
      --replace-fail __FLAKE_PATH__ ${lib.escapeShellArg machine.flakePath} \
      --replace-fail __REBUILD_BADGE__ ${flag parts.rebuildBadge}
    substituteInPlace $out/gui-experimental.cjs \
      --replace-fail __DESKTOP_BAR__ ${flag parts.desktopBar} \
      --replace-fail __REBUILD_BADGE__ ${flag parts.rebuildBadge}
  '';
  #--- Matugen writes the desktop theme; the plugin reads it over RPC and adds it to the picker
  themePlugin = pkgs.runCommandLocal "opencode-dank-theme" {} ''
    cp -r ${./plugins/theme} $out
    chmod -R u+w $out
    substituteInPlace $out/server.ts \
      --replace-fail __THEME_PATH__ ${lib.escapeShellArg "${config.xdg.configHome}/opencode/themes/dank-desktop.json"} \
      --replace-fail __GUI_AURORA__ ${flag user.opencode.gui.aurora} \
      --replace-fail __GUI_ACCENT_CHROME__ ${flag user.opencode.gui.accentChrome} \
      --replace-fail __GUI_ACCENT_ICONS__ ${flag user.opencode.gui.accentIcons} \
      --replace-fail __GUI_COMPOSER_GLOW__ ${flag user.opencode.gui.composerGlow} \
      --replace-fail __GUI_CHAT_CARDS__ ${flag user.opencode.gui.chatCards} \
      --replace-fail __GUI_COMPACT_CHAT__ ${flag user.opencode.gui.compactChat} \
      --replace-fail __GUI_PALETTE_ROLES__ ${flag user.opencode.gui.paletteRoles} \
      --replace-fail __GUI_CHAT_LABELS__ ${flag user.opencode.gui.chatLabels} \
      --replace-fail __GUI_TURN_DIVIDERS__ ${flag user.opencode.gui.turnDividers}
  '';
  #--- Pinned Piper voices; each directory keeps the json config beside the model
  voiceFiles = name: onnxHash: jsonHash:
    pkgs.runCommandLocal "opencode-voice-${name}" {} ''
      mkdir -p $out
      ln -s ${pkgs.fetchurl {
        url = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/${name}/medium/en_US-${name}-medium.onnx";
        hash = onnxHash;
      }} $out/en_US-${name}-medium.onnx
      ln -s ${pkgs.fetchurl {
        url = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/${name}/medium/en_US-${name}-medium.onnx.json";
        hash = jsonHash;
      }} $out/en_US-${name}-medium.onnx.json
    '';
  voicePlugin = pkgs.runCommandLocal "opencode-voice" {} ''
    cp -r ${./plugins/voice} $out
    chmod -R u+w $out
    substituteInPlace $out/server.ts \
      --replace-fail __PIPER__ ${lib.getExe pkgs.piper-tts} \
      --replace-fail __PW_PLAY__ ${lib.getExe' pkgs.pipewire "pw-play"} \
      --replace-fail __VOICE_AMY__ ${voiceFiles "amy" "sha256-z5zN7FnwWt7kcXP2+02J6LDF8wwXh0jSVy/k79HSckw=" "sha256-J0kMIZfj57VmsFH8Cx2uISAOcrRMIJcxQZ7/274HieU="}/en_US-amy-medium.onnx \
      --replace-fail __VOICE_LESSAC__ ${voiceFiles "lessac" "sha256-Xv4J5pkCGHgnr2RuGm6dJp3udp+Yd9F7FrG0buqvAZ8=" "sha256-7+GcQXvtBV8taZCCSMa6ZQ+hNbyGiw5quz2hgdq2kKA="}/en_US-lessac-medium.onnx \
      --replace-fail __VOICE_RYAN__ ${voiceFiles "ryan" "sha256-M7UxBuBJ9opR8BTk+hC/WgTg99ZmhpLcBSKMxFVMHXE=" "sha256-0pBhZ15mARPVH4FlDpIhNNlMq3UCcfnOK8sFEh+SWmA="}/en_US-ryan-medium.onnx \
      --replace-fail __VOICE_MODE__ ${user.opencode.voice.mode} \
      --replace-fail __VOICE__ ${user.opencode.voice.voice} \
      --replace-fail __VOICE_SPEED__ ${user.opencode.voice.speed} \
      --replace-fail __VOICE_VOLUME__ ${user.opencode.voice.volume} \
      --replace-fail __VOICE_STATUS__ ${flag user.opencode.voice.status}
  '';
  screenMcp = import ../shared/screen-mcp.nix {inherit pkgs;};
in {
  config = lib.mkIf user.opencode.enable {
    #--- It reads the skills from ~/.agents/skills (skills.nix); without this
    #--- it also lists the same ones from Claude Code's ~/.claude/skills
    home.sessionVariables.OPENCODE_DISABLE_CLAUDE_CODE_SKILLS = "1";

    #--------------------------------------------------------------------#
    #-- Package Installation
    #--------------------------------------------------------------------#
    programs.opencode = {
      enable = true;
      enableMcpIntegration = true;
      #--- Global instructions in ~/.config/opencode/AGENTS.md; project files load after
      context = ./global-instructions.md;
      #--- Leaves opencode.json and cli.json writable, so TUI changes stick; the
      #--- blocks below still apply, through home-manager*.json and OPENCODE_*
      mutableSettings = true;
      settings.share = "disabled"; # No /share uploads to opencode.ai
      #--- nix owns the binary, so a self-update only fights the store
      settings.update = "disable";
      #--- cli.json, which OpenCode 2 reads instead of the ignored tui.json
      #--- Object form keeps the mode the old hand-written cli.json had
      cli.theme = {
        name = "dank"; # written by DMS's matugen (theme/matugen.nix)
        mode = "system";
      };
      #--- OpenCode sounds each event itself, so a DMS popup would add a second
      #--- sound. Sound stays on through cli.json; only the popup is dropped
      cli.attention.notifications = false;
      #--- Ask before touching paths outside the project (v1's default; v2 allows),
      #--- except /tmp, where local models keep scratch notes. The last match wins
      settings.permissions = [
        {
          action = "external_directory";
          resource = "*";
          effect = "ask";
        }
        {
          action = "external_directory";
          resource = "/tmp/*";
          effect = "allow";
        }
        #--- AGENTS.md rules 1 and 6: a rebuild, a push, an amend or sudo is the
        #--- user's own step. These catch the usual spellings; they're no sandbox
        {
          action = "shell";
          resource = "nixm rebuild *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "nixm boot *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "nixos-rebuild *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "git push *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "git commit --amend *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "git rebase *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "sudo *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "git -C * push *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "git commit * --amend *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "nh os *";
          effect = "deny";
        }
        {
          action = "shell";
          resource = "./setup.sh *";
          effect = "deny";
        }
      ];

      #--- Secret paths the read and edit tools never touch; policies also override
      #--- saved approvals and project config. Shell still sees them, which skills
      #--- such as moku-bump rely on, and external reads already ask
      settings.policies = secretPolicies;

      #--- Formats each file a write or edit touches; the built-in nixfmt would
      #--- restyle the repo, and it runs before custom entries when it's installed
      settings.formatter = {
        nixfmt.disabled = true;
        alejandra = {
          command = [(lib.getExe pkgs.alejandra) "$FILE"];
          extensions = [".nix"];
        };
      };

      #--- Keeps more exact detail beside the summary, so a compaction doesn't
      #--- cost the todo list and the file quoted a few turns ago
      settings.compaction.keep.tokens = 24000;

      #--- Every rebuild rewrites these, and nothing in the repo reacts to them
      settings.watcher.ignore = [
        "result"
        "result-*"
        ".git/**"
        "**/__pycache__/**"
        "**/.ruff_cache/**"
      ];

      #--- todo backs the AGENTS.md todo rule; background_compaction writes the
      #--- summary before it's due, so a long task doesn't stall to make it
      settings.experimental = {
        todo = true;
        background_compaction = true;
      };

      #--- OpenCode's V2 agent prompts
      agents = ./agents;

      #--- Slash commands in ~/.config/opencode/commands, one link per file so
      #--- other modules can add theirs (shared/impeccable.nix)
      commands =
        lib.mapAttrs' (f: _: lib.nameValuePair (lib.removeSuffix ".md" f) (./commands + "/${f}"))
        (builtins.readDir ./commands);

      #--- Usage bars in the footer, from the Console session /connect created,
      #--- the desktop app's rebuild badge, the Session Cockpit, the Dank theme
      #--- and local Piper voice output
      settings.plugins =
        lib.optional (parts.usageBar || parts.desktopBar || parts.rebuildBadge) "${plugin}"
        ++ lib.optional parts.sessionRail "${./plugins/session-rail}"
        ++ lib.optional parts.voice "${voicePlugin}"
        ++ lib.optional parts.desktopTheme "${themePlugin}";

      #--- Context7 indexes JS/Python framework docs; deepwiki and grep provide
      #--- upstream wiki docs and real-world code examples.
      #--- Overrides replace the whole entry, so the full server is restated here.
      settings.mcp.context7 = {
        type = "local";
        command = [(lib.getExe pkgs.context7-mcp)];
        # Same file as tokenDir in shared/mcp.nix
        environment.CONTEXT7_API_KEY = "{file:${config.home.homeDirectory}/.nixos-config-mcp/context7}";
        enabled = user.ai.mcp.context7;
      };

      settings.mcp.deepwiki = {
        type = "remote";
        url = "https://mcp.deepwiki.com/mcp";
        enabled = user.ai.mcp.deepwiki;
      };
      settings.mcp.grep = {
        type = "remote";
        url = "https://mcp.grep.app";
        enabled = user.ai.mcp.grep;
      };
      #--- Off: opencode loads every tool schema up front and GitHub's are the bulk;
      #--- the local models use `gh` instead
      settings.mcp.github = {
        type = "local";
        command = [(lib.getExe pkgs.github-mcp-server) "stdio" "--read-only"];
        enabled = false;
      };
      #--- Direct tools (not Code Mode) so screenshot images reach the model, legacy
      #--- stdio handshake; behind ai.mcp.screen because it can send desktop input
      settings.mcp.servers.screen = {
        type = "local";
        command = [(lib.getExe screenMcp)];
        protocol = "legacy";
        codemode = false;
        disabled = !user.ai.mcp.screen;
      };

      #--- Named outside material attachable from the composer
      settings.references."nixos-config" = {
        path = machine.flakePath;
        description = "NixOS config repo: modules, settings, skills and docs";
      };
    };

    #--- Loads after Carapace's zsh init so the installed version's completions win
    programs.zsh.initContent = lib.mkAfter ''
      source ${completion}
    '';
  };
}
