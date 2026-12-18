# GTNH 2.9.0

**The default client is now `GT_New_Horizons_2.9.3_Omni`** (since 2026-12-18, see
[../2.9.3-omni/](../2.9.3-omni/index.md); 2.9.2 Omni is kept for rollback). These notes
still describe its base: everything here applies to Omni except what that folder lists as
changed.

Deprecated client instance: `GT_New_Horizons_2.9.2_Java_17-26` (Prism Launcher), on the
2.9.2 pack since 2026-11-27 and kept for its world; the 2.9.0 one is kept as
`GT_New_Horizons_2.9.0_Java_17-26_old`.
Path: `~/.local/share/PrismLauncher/instances/GT_New_Horizons_2.9.2_Java_17-26/.minecraft/`

2.9.0 released 2026-10-31. This set covers a new world, not a migration from 2.8.4:
existing saves keep 2.8 world generation, so the new terrain only exists in a world
created under 2.9.

## Sub-Notes

- [mods.md](./mods.md): which hand-added mods carry over, which have a 2.9 build, and which are out
- [mod-sources.json](./mod-sources.json): where each added mod is published, for the `gtnh-mod-updates` skill
- [config-tweaks.md](./config-tweaks.md): every config edit, with 2.9 paths and defaults
- [java-and-launch.md](./java-and-launch.md): Java, Prism's JVM args, lwjgl3ify
- [shaders.md](./shaders.md): Eclipse with ChromaPatch and the Kura packs (active), and NeonTech, Complementary Unbound with Euphoria Patches and Neon Horizons
- [eclipse-warpledge-edit/](./eclipse-warpledge-edit/): `build.py`, which rebuilds the Warpledge Edit shader pack from KuraEdit, and `settings.txt`, its shader settings
- [tools/materials.py](./tools/materials.py): generates `GTNH Materials.zip`, the labPBR `_s` and `_n` pack for Eclipse (see [shaders.md](./shaders.md#resource-pack-choices))
- [server.md](./server.md): the desktop and laptop servers, their mods and the current world

The translation agent for the hand-added mods is outside this repo, in
`~/Projects/gtnh-translation-agent/`; see
[java-and-launch.md](./java-and-launch.md#jvm-args).

## Startup crashes in 2.9

Forge 1.7.10's log4j crashes while printing a mod's init failure. The report then shows
`NoClassDefFoundError: net/minecraft/inventory/ISidedInventory`, names Forge as the
suspect, and hides the real error. The culprit is the mod marked `UCHE` in the mod list
inside the same crash report. Twist and 123Technology both did this on 2.9.0 stable until
their PR builds (see [mods.md](./mods.md)).

## Performance

Carried from 2.8.4 and not retested on 2.9, where the renderer changed (Angelica 2.2.43,
Celeritas instead of Sodium 0.2). Distant Horizons notes are in [mods.md](./mods.md).

`wailaAverageNS=true` in `config/GregTech/Client.cfg` makes WAILA show a GT machine's CPU
time per tick, out of a 50,000,000 ns budget:

| Average | Reading |
| --- | --- |
| Under 10,000 ns | Normal |
| 10,000 to 50,000 ns | Slightly heavy |
| 50,000 to 500,000 ns | Laggy, investigate |
| Over 500,000 ns | Significant, fix first |

Multiblocks run higher than single blocks because of structure validation, so a high
value on an idle machine is structure-check overhead. Heavy I/O (AE2 interfaces, sorting,
void excess) tends to spike. LagGoggles is client only so far. Spark was removed on
2026-11-18: its bundled async-profiler predates JDK 25 and the JVM dies with `SIGSEGV`
in `VMThread::nativeThreadId`. For the whole game, record with JFR, then aggregate the
samples:

```bash
jcmd <pid> JFR.start name=gtnh settings=profile maxsize=512m filename=/tmp/gtnh.jfr
jcmd <pid> JFR.stop name=gtnh
jfr print --events jdk.ExecutionSample --stack-depth 1 /tmp/gtnh.jfr
```

## Sources

- [Version 2.9.0](https://wiki.gtnewhorizons.com/wiki/Version_2.9.0)
- [Before you update](https://changelog.gtnh.ogricanx.ch/2.8.4_to_2.9.0/before-you-update.html)
- [Installing and Migrating](https://wiki.gtnewhorizons.com/wiki/Installing_and_Migrating)
