# GTNH laptop server: patches to install

**Goal:** bring the real GT New Horizons 2.9.2 server, which runs on the laptop (legion),
up to the jar patches found on the desktop, then check them in its logs. The server folder
on the desktop is only a test copy; patching it doesn't count for this.

Added 2026-12-05. Both patches were found during `gtnh-final-refinement.md`.

## What's already in the repo

- Nothing for the server itself: Omni Server runs it from
  `~/Documents/Minecraft_Servers/GT_New_Horizons_2.9.2_Server_Modified` on the laptop. That
  folder isn't there now (2026-12-22), so copy it over first.
- Patch tools in `docs/personal/gaming/minecraft_servers/GTNH/2.9.0/tools/`:
  `ocularregex/build.sh` and `wtctexclusion/build.sh`, each `build.sh <in.jar> <out.jar>`.
  They take ASM from `~/.local/share/PrismLauncher/libraries/org/ow2/asm/asm/`, so the
  laptop needs Prism to have run the pack once, or point `asm=` at another `asm-9.*.jar`.
- The causes are in that folder's `mods.md` (the Omni Ocular and WTCT entries).

## Steps

1. **Omni Ocular Unofficial 1.7.2** stalls about 20 s at startup and on every player join
   (a quadratic regex in its config merge). Skip this step if a release that includes
   upstream `fcecf96` is out by then.
   - Back up the server's `OmniOcularUnofficial-*.jar` to `mods.bak-<date>-omniocular-unpatched/`,
     run `ocularregex/build.sh` on it, and put the output in `mods/` under the same name.
   - Check: in the startup log, Omni Ocular's Init and PostInit steps take under a second,
     and joining has no long freeze.
2. **WTCT 1.0.63-rc1**: its own transformer exclusion blocks all 26 of its mixins.
   - Back up `wtct-1.0.63-rc1.jar` to `mods.bak-<date>-wtct-unpatched/`, run
     `wtctexclusion/build.sh` on it and install the output under the same name.
   - Check: the startup log has no `PACKAGE_TRANSFORMER_EXCLUSION` lines, and the
     `mixins.wtct.late.json` mixins show as applying. The desktop client passed this on
     2026-12-05, with items working in game.
3. **The laptop's own client instance**, if it plays on this server: the same two jars
   (the client Omni Ocular jar is the full one, not `-server`).
