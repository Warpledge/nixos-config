#=====================================================================#
# OPENCODE SKILLS - LINKED FOR OPENCODE, ZED AND LOCAL AGENTS
#=====================================================================#
#- Links enabled shared skills and opencode-only skills into ~/.agents/skills,
#- the global folder Zed's agent and opencode both read. Claude Code uses only
#- the shared set from ../shared/skills via claude.nix.
{
  lib,
  user,
  ...
}: let
  #--- kebab-case folder name -> camelCase setting key (gtnh-mod-updates -> gtnhModUpdates)
  camel = s: let
    parts = lib.splitString "-" s;
  in
    lib.concatStrings (lib.imap0 (i: p:
      if i == 0
      then p
      else lib.toUpper (builtins.substring 0 1 p) + builtins.substring 1 (builtins.stringLength p - 1) p)
    parts);
  dirs = src: lib.filterAttrs (_: type: type == "directory") (builtins.readDir src);
  sources =
    lib.mapAttrs' (name: _: lib.nameValuePair name (../shared/skills + "/${name}")) (dirs ../shared/skills)
    // lib.mapAttrs' (name: _: lib.nameValuePair name (./skills + "/${name}")) (dirs ./skills);
  enabled = lib.filterAttrs (name: _: (user.opencode.skills.${camel name} or "off") == "on") sources;
in {
  home.file = lib.mapAttrs' (name: src: lib.nameValuePair ".agents/skills/${name}" {source = src;}) enabled;
}
