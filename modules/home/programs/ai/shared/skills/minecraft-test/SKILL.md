---
name: minecraft-test
description: Test a Minecraft mod by script inside the real game - a temporary client class builds its own world, places blocks, aims, presses keys, checks the results on the server and quits, with pass/fail lines in the log. Use after building or changing a mod, to reproduce or debug an in-game bug, to check a mod against a modpack (GregTech Odyssey, TerraFirmaGreg, GTNH) in a throwaway copy of its instance, and before saying a mod change works or asking the user to test it. Prefer it to driving the game with the screen tools.
---

# Scripted Minecraft test

A temporary class, `DevDrive`, runs inside the client. It waits for the title screen, makes a
flat world, works through a queue of steps, logs `OK` or `FAIL` for each check and quits. It
needs no mouse, no focus and no screen access. A run takes one to three minutes.

Pick the cheapest level that can show the bug:

1. **Unit test** for maths and rules that don't need Minecraft classes.
2. **Dev client** (`run.sh dev`) for the mod's own behaviour.
3. **Pack copy** (`run.sh pack`) for recipes, other mods' machines, mixins and anything the
   pack changes. The dev client can't show those.

## Before a run

- **Never start one beside a running game.** `run.sh` refuses and prints the pid; ask the user
  before setting `DEVDRIVE_BESIDE=1`. Don't run Gradle beside a game either without asking.
- Check `free -h`. A pack copy with an 8 GB heap needs about 10 GB available. Below 1.8 GB the
  runner stops the game itself.
- Tell the user a game window will open and close by itself. `run.sh` moves it to the main
  monitor (`DEVDRIVE_OUTPUT` picks another) and the script ignores the real mouse and keyboard,
  so they can keep working. A script made from an older template needs `ignoreUser()` added.

## 1. Add the script

1. Copy this skill's `DevDrive.java` into the mod's client package with `install -m 644` (the
   original is read-only, so a plain copy can't be edited) and fix the `package` line.
   It's written for Forge 1.20.1 (Mojang names, Java 17). For 1.7.10 see the end.
2. Register it, client side only, with the marker on the same line:
   `if (Boolean.getBoolean("devdrive")) MinecraftForge.EVENT_BUS.register(new DevDrive()); // DEVDRIVE`
3. Replace the body of `script()`. Any other temporary line in the mod gets `// DEVDRIVE` too.

Writing steps:

- Every call queues a step, so values must be read inside the lambda, not while queueing.
- `check` and `info` suppliers run on the server thread, `then` and `checkClient` on the client
  thread. Server truth (blocks, inventories, damage) is what counts.
- Drive the mod the way a player does: `hold`, `look`, `use`, `attack`, `press(() -> MY_KEY)`.
  Call the mod's own methods only for what a key can't reach, and say so in the report.
- For key conflicts, use `type("Ctrl+C", 67, 341)`, `mouse(1)` and `scroll(1)` in a pack copy:
  they go through the game's own handlers, and `type` logs the screen that opened and every
  binding on that key. For Ctrl, Shift and mods that read a key directly, add a temporary
  client mixin to `InputConstants.isKeyDown` that returns true when `DevDrive.DOWN` contains
  the key. Name it `MixinDEVDRIVE`, so the clean-up `sed` also takes its line out of the mixin
  config, and delete its file. Mods that call GLFW themselves still miss these keys.
- Give each check the exact expected value, and count both sides: blocks placed **and** items
  used. Items lost or duplicated are the bugs worth finding.
- Cover the refusals too: out of items, full inventory, out of reach, wrong block.
- Not sure what a value should be? Log it with `info`, read the code, then write the check.
- `shot("name")` for anything drawn. Look at the pictures; a passing check says nothing about them.
- To cover a whole pack, loop over a registry (every block entity, every recipe) in one `info`
  step, catching exceptions per entry, and log a summary.

## 2. Run it

`<skill>` is this skill's folder. Run in the background and read the output when it ends.

Dev client:

    bash <skill>/scripts/run.sh dev ~/Projects/<mod>

Pack copy (leaves out worlds, backups, server list and shader packs):

    bash <skill>/scripts/clone-instance.sh <instance folder> <mod>-test
    ./gradlew assemble && ./gradlew --stop
    bash <skill>/scripts/run.sh pack <mod>-test

Before the pack run, put the test jar in the copy's `mods/` and take the mod's old jar out.
`run.sh pack` only runs copies made by `clone-instance.sh`, never the user's own instance. It
starts Prism with the offline name `Dev`.

`run.sh` prints how the run ended, the results, and any crash report, `hs_err` file or
screenshot, and exits 0 only on `DONE fails=0`. No `DONE` line means it crashed or hung: the
last `SCREEN` line names the screen it's stuck on, and `logs/latest.log` in the game folder has
the rest. A pack's own first-launch screen needs a line in `atTitle`. If it crashed before the
title screen, compare with an earlier `hs_err` file and rerun once before blaming the mod.

Timing drawing: `run.sh` makes the game full screen, since a half-width window gives lower
graphics figures. Compare only runs of the same size, and look at a picture of each scene, as a
scene that isn't what you meant to build still gives a number. Leave 25 seconds between two pack
runs, or Prism may not start the second. Prism drops `JAVA_TOOL_OPTIONS`; put Java flags in the
copy's `instance.cfg`.

## 3. Read a failure

Decide which side is wrong before changing anything. Common faults in the test itself:

- The user's own settings, copied with the pack: a remembered tool or mode changes what a click
  does. Set the mod's state at the start of `script()`.
- An option set before the step that reloads the config or switches mode, so it was reset.
- Test machines standing side by side and passing items to each other. Leave gaps.
- Items put into a slot through a method that refuses inserts, so there was nothing to take.
- Grass turning to dirt under a placed block, or a check made before the server ticked.
- A pack feature mistaken for a bug. Ask the other mod directly in an `info` step, and look in
  the pack's own mixins.

Change one thing per run and keep the full script, so a fix that breaks something else shows.
After two failed guesses, log which code ran (a line at the start of the hook) before guessing
again.

Pack traps seen so far:

- **GregTech Odyssey** caches each jar's resources and recipes. Give the test jar a new file
  name and delete the copy's `gtocore/cache` and `gtocore/hash` after changing a recipe, tag or
  lang file. It drops GregTech recipes that other mods save, turns off claim protection, and
  leaves some `forge:plates/*` tags empty. More in
  `docs/personal/gaming/minecraft_servers/GregTech-Odyssey/0.6.0/internals/`.
- **Euphoria Patcher** puts a download link on the user's clipboard at startup. Move its jar
  and those needing it (Supplemental Patches) out of the copy's `mods/`.
- **Shaders** are off in a copy. To test with them, copy the pack in use and the
  `ComplementaryUnbound*` files into its `shaderpacks/`, keep the two jars above in `mods/`
  (with the base pack there the clipboard stayed untouched, 2026-12-22), and switch them on by
  reflection: `net.irisshaders.iris.api.v0.IrisApi.getInstance().getConfig()`, then
  `setShadersEnabledAndApply(true)`. Check `isShaderPackInUse()`, since a failed load only logs.

## 4. Clean up

Do this before the real build, the install and the commit:

1. Delete `DevDrive.java`, then remove the marked lines: `sed -i '/DEVDRIVE/d' <files>`.
2. `grep -rni devdrive src` must print nothing.
3. Raise the version if the pack needs it, `./gradlew build`, then `./gradlew --stop`.
4. Delete the pack copy: check that its folder holds `.devdrive-copy`, then `rm -r` its literal
   path as a command of its own. Offer to keep it when more rounds are coming.
5. The dev client's test worlds are `run/saves/devdrive*`.

Keep the last `script()` body in the conversation or a scratch file until the user has checked
the mod in game; a bug they find becomes the next check.

## Report

Say what was checked and in which client, then what wasn't. The script can't show how the
controls feel. Unless you tested them, list other players, a dedicated server and performance too
as things for the user to try. Never call a mod tested because it compiled.

## 1.7.10 (GTNH)

The template doesn't compile there and this port hasn't been run yet. Same design, Java 8
syntax, with these names (checked in the RetroFuturaGradle sources, 2026-12-21):

- Register on `FMLCommonHandler.instance().bus()`; events are `cpw.mods.fml...TickEvent`.
- World: `mc.launchIntegratedServer(folder, name, new WorldSettings(...))` with
  `WorldType.FLAT`. Server: `mc.getIntegratedServer()`.
- There's no `submit()` on the server: queue server steps and run them from `ServerTickEvent`.
- Keys: `KeyBinding.setKeyBindState(code, down)` and `KeyBinding.onTick(code)`.
- Pictures: `ScreenShotHelper.saveScreenshot(mc.mcDataDir, name, w, h, mc.getFramebuffer())`.

Once a 1.7.10 version works, add it beside `DevDrive.java` and shorten this section.
