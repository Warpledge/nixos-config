# GTNH final refinement: testing, quality and performance

**Goal:** after every batch in `omni-utilities-batches.md` is done, one wide pass over
Omni Crafter, Omni Utilities and the GT New Horizons 2.9.3 pack as a whole: find the
bugs, rough edges, instability and slow spots, fix them in the two mods, and fix or
work around the ones in other mods with a patch, a config change or a manual step.
This is the last step, a final refinement, so it starts once batches 1 to 4 ship.

Added 2026-12-04. Replaces the Performance item in `quick-todos.md` (noted
2026-11-29).

## What's already in the repo

- Mod sources: Omni Utilities in `~/Projects/ezminer-balanced` (16-pre25 on
  2026-12-04), Omni Crafter (Craft Chain until 2026-12-11) in `~/Projects/omnicrafter`.
  Each has an `AGENTS.md` with the
  build and lookup steps; run `./gradlew --stop` when a session's builds are done.
- The pack's notes: `docs/personal/gaming/minecraft_servers/GTNH/2.9.0/` (`mods.md`,
  `config-tweaks.md`, `java-and-launch.md`, `shaders.md`, `mod-sources.json` for
  hand-added mods, which the `gtnh-mod-updates` skill checks).
- Client instance: `~/.local/share/PrismLauncher/instances/GT_New_Horizons_2.9.3_Omni/`
  (the default since 2026-12-18; 2.9.2 Omni and plain 2.9.2 are kept for rollback), log at
  `.minecraft/logs/fml-client-latest.log`.

## Scope

1. **Omni Crafter and Omni Utilities, every feature:** a checklist per mode, view and
   widget, run in game, with bugs, visual glitches and confusing behaviour written
   down as found. Include stability: long sessions, world reloads, a dedicated server
   (`~/Documents/Minecraft_Servers/GT_New_Horizons_2.9.2_Server_Modified/`), and both
   mods together with shaders on.
2. **Performance of the two mods:** frame time and tick time with each feature in use,
   as Omni Hand's 15-pre34 pass did. Look for per-frame work that could be cached,
   main-thread work that could move to a worker, and allocations in render paths.
3. **Pack startup and load times:** time from launch to the title screen and from
   "Load world" to in game; find the mods that take the longest and what can be cut
   (config options, disabled features, JVM flags in `java-and-launch.md`).
4. **Stalls in other mods:** one-off and recurring freezes, each traced to the mod and
   method, then fixed by a config change, a mixin or class patch, a newer or older
   build, or reported upstream with the trace.

## How to test

- **Profile with Java Flight Recorder** on the running game:
  `jcmd <pid> JFR.start name=x duration=180s settings=profile filename=<scratch>/x.jfr`,
  then `jcmd <pid> JFR.dump name=x filename=...` once the problem has happened. Use the
  `jcmd` from the game's own JDK (`/proc/<pid>/exe`). Export samples with
  `jfr print --events jdk.ExecutionSample --stack-depth 40` and group the
  `Client thread` and `Server thread` samples by second: a stall shows as one second
  with many samples in a single mod's frames. Check `jdk.GarbageCollection` for long
  pauses too. async-profiler (nixpkgs) gives flame graphs.
- **Read saved state** to check a server-side effect without a debugger: Baubles
  Expanded saves worn items to `saves/<world>/playerdata/<name>.baub` at each autosave
  (about every 45 s).
- **Maybe:** a dev-only debug hook per mod (commands in from a file, state and frame
  timings out as JSON) and `./gradlew runServer` test worlds Claude can run alone.

## Found so far

- **Load-time breakdown (2026-12-05):** launch to main menu took 93 s (FML's `Bar Step`
  timings in `fml-client-latest.log`): Construction 4 s, PreInit 15 s, Init 44 s, PostInit
  12 s, LoadComplete 7 s. Omni Ocular's Init alone was 35 s; next were GregTech 7.2 s in
  total, Twist Space Technology 4.0 s and NEI 2.3 s, nothing else over 1.6 s. So after the
  Omni Ocular fix below, the rest is spread thin; the next look is the JVM flags and
  Twist Space's ServerStarted/LoadComplete work (1.9 s and 1.5 s).
- **Omni Ocular config merge, fixed (2026-12-05):** `XMLConfigHandler.escapeTagBodies`
  took about 20 s on the 144 KB merged config, at startup and on every server join, from
  a quadratic lookbehind regex. Patched in the client jar with
  `docs/personal/.../GTNH/2.9.0/tools/ocularregex/` (same output, 0.17 s); details in that
  folder's `mods.md` note. Next launch: 57 s to the menu, Omni Ocular's Init 0.24 s. The
  real server (laptop) is tracked in `gtnh-laptop-server.md`.
- **WTCT mixins never load (2026-12-05):** all 26 errors in the client log's `mixin`
  ERROR lines are WTCT's late mixins, blocked by its own transformer exclusion (`mods.md`
  has the cause). A patched jar from `tools/wtctexclusion/build.sh` lets them load.
  Installed on the client only on 2026-12-05 (original in
  `mods.bak-2026-12-05-wtct-1.0.63-rc1-unpatched/`). Next launch: all 26 applied, no
  mixin errors, items fine in game; only its crafting-status icon turns itself off
  (AE2 field not found in this build). Worth reporting to 233max258/Wtcts-1.7.10 with
  the cause. The real server (laptop) is tracked in `gtnh-laptop-server.md`.
- **World join (2026-12-05):** the 13 GB test world reached ServerStarted 9 s after
  clicking (ServerStarting 2.8 s, ServerStarted 2.4 s); the slowest steps are Twist Space
  1.5 s, BetterQuesting 1.2 s and Galacticraft 1.0 s. Nothing worth cutting, so scope
  item 3 is done apart from JVM flags.
- **Log check, 02:01 to 02:12 session (2026-12-05):** no errors or stack traces from
  Omni Utilities or Craft Chain. Better Search logged about 170 caught
  NullPointerExceptions on GT items while building its index (DEBUG, harmless; part of
  its 0.6 s warm-up). The rest is the pack's usual texture and metadata noise.
- **JVM flags (2026-12-05):** ZGC and compact headers were already set. Removed a
  leftover always-on JFR recording from the instance's `JvmArgs`. Untried, each needing
  two or three timed launches: an AppCDS archive (`-XX:+AutoCreateSharedArchive`; RFB
  transforms most mod classes, so expect a few seconds at most) and `-Xms` equal to `-Xmx`.
- **NEI Guess stall:** a fix means moving `buildSnapshot` to a worker thread in a class
  patch; left for later since it's one 1.5 s hitch per session. Report it upstream first.
  In the 2026-12-05 recording it was down to 0.33 s and 0.26 s.
- **JFR on the server, 6 min of normal play (2026-12-05, 01:22 to 01:28):** no GC
  trouble (ZGC, longest pause 0.01 ms); the multiblock-look freeze didn't happen. The
  only busy seconds on the client thread were two world changes, each about 0.5 s of
  BartWorks' `PacketServerJoined` rebuilding every GT recipe map's lookup
  (`RecipeMapBackend.reInit`) plus Iris loading the shader pack's textures. Both run once
  per world load, behind the loading screen.
- **Craft Chain overlay cost (same recording):** `Overlay.postRenderObjects` took about
  10 s of client-thread time in GUIs, three times Omni Utilities' total. `Theme.rect` (3.9 s)
  draws each rectangle through `GuiDraw.drawRect`, one draw call and GL state change each
  through Angelica's state manager; `Theme.item` (3.8 s) is item rendering. About 85% of
  the rect time came from Theme's composites (`well`, `roundRing`, `round`, `keyFace`,
  `bevel`), so those now queue their rects and draw them in one pass (`Theme.begin`/`end`);
  batching across the whole overlay isn't safe, since it changes matrices and scissors
  between draws. Craft Chain `92fcf37`, installed as `craftchain-7f2bc6a-rectbatch.jar`
  (old jar in `mods.bak-2026-12-05-craftchain-7f2bc6a/`); warpledge checked it looks the
  same in game. Measured again 2026-12-05 (3 min of crafting and moving every panel):
  rect drawing fell from 32% to 22% of the overlay's samples, about a third less against
  item rendering, which is now half the overlay and the real cost. Most of what's left is
  Browse's grid: `CraftableView.drawSlot` draws each cell's slot as its own pass under its
  own translate and scale. Batching those needs the queue to take transformed float
  coordinates and a pass that draws every cell's slot before the items; worth it only if
  Browse still feels heavy.
- **Omni Utilities' largest costs (first recording):** `OmniMenuScreen` (2.9 s, menu
  open) and `MultiblockClient.statusesIn` (0.7 s).

- **NEI Guess 1.2.2 stall (2026-12-04):** about 50 s after joining a world,
  `ClientSearchAliases.buildSnapshot` ran on the main thread for about 1.5 s, the only
  main-thread stall after joining. It rebuilds when NEI's item index or its word list
  changes, which happens once or twice while NEI finishes loading, so it looks like a
  freeze when you first look at a machine. 1.2.2 is the newest release (2026-11-30) and
  the repo (`GTNotLeisure/NEI-Guess`) had no report of it. Source: a JFR recording of
  the 2.9.2 client, `ClientSearchAliases.tick` decompiled from `neiguess-1.2.2.jar`.
- **Better Search warm-up (2026-12-04):** about 0.6 s on the title screen
  (`IndexWarmer.onTick`), before a world loads. Same recording.
