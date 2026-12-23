# GTO 0.6.0 Server

A dedicated server on the laptop (legion), LAN only, with its own world created there.
The desktop instance stays the source of mods and configs.

- **Folder:** `~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev37-server/` on
  the laptop only, 172 jars. It is the Dev 36 folder, updated in place on 2026-12-21 and
  renamed. Its world was made new on 2026-12-23 with the same seed (`7229772640773743074`);
  the old one, its `backups/` and `config/` are in
  `world-backups/GTO-dev37-2026-12-23-1235-before-entity-keep-fix/`
- **Removed mods (2026-12-22):** Effortless Building Expanded 7.1.1 and Placement Fix
  1.0 are out; `gtocore/cache` and `hash` were
  cleared. Stale `config/effortlessbuildingexpanded-*.toml` files remain.
- **Natural Spawn Fix (2026-12-22):** `natural-spawn-fix-1.0.0.jar` and the regenerated
  `warpledge-gto` datapack with Youkai boar and deer weight 5 are on both sides;
  `gtocore/cache` and `hash` were cleared.
- **Youkai Region Fix (2026-12-23):** `youkai-region-fix-1.0.0.jar` replaces Youkai's
  TerraBlender overworld region without Animal Path on both sides; `gtocore/cache` and
  `hash` were cleared.
- **Entity Keep Fix and FastEvents patch (2026-12-23):** pets and vehicles are saved, and a crash
  soon after a start is fixed ([mods.md](./mods.md)); `gtocore/cache` and `hash` were cleared
- **FTB Essentials:** `/back` and `/rtp` are off in
  `defaultconfigs/ftbessentials-server.snbt`, which the 2026-12-23 world copied
- **Rollback:** `world-backups/GTO-dev36-2026-12-21-2323-before-dev37/` beside it has the
  Dev 36 world, `mods/` and `config/`. The `mods.bak-*` folders this note and
  [mods.md](./mods.md) name were gone from the server on 2026-12-23
- **Runs in:** Omni Server, for launching and managing it (warpledge, 2026-12-22): Java 25
  with a 12 GB heap, the ZGC preset and restart on crash. Its entry points at the Dev 37
  folder but keeps the ID `gregtech-odyssey-0-6-0-dev36-server`. The old `gtoserver`
  terminal command was removed that day; legion keeps it, on the Dev 36 path, until a rebuild
- **Port:** 25566, already open in `machines/legion/default.nix`. One server runs at a
  time, since the GTNH and TFG servers use it too
- **Loader:** Forge 1.20.1-47.4.29, read from the instance's `mmc-pack.json`
- **Java:** `pkgs.jdk25`, 12 GB heap, ZGC with compact object headers like the client
  ([java-and-launch.md](./java-and-launch.md))

## Startup crash in gto-seal-runtime

About 20 seconds into startup the server sometimes dies while mods load, before it
touches the world: start it again. `gto-seal-runtime`'s native library is entered by two
mod-loading threads at once (`GTOProvider.init_gtolib`, SIGSEGV in
`unordered_map::operator[]`, `hs_err_pid*.log`). On 2026-12-21 it hit 1 of 11 Dev 37 boots
on the laptop, and a Dev 36 start that morning died the same way at the same point; the
Linux library is identical in both builds. Another of the 11 failed with
`Unexpected error while registering entry gtocore:abyssalalloy_single_wire`, probably the
same race. After that one Java hung instead of exiting, so restart-on-crash never fires
and the process has to be killed. `maxThreads = 1` in `config/fml.toml` isn't a fix: GTO
then fails every start with `Registry gtceu:sound cannot be set to unfrozen state`.

## Building the folder

Each GTO release has a `GregTech-Odyssey-server.zip` beside the client zip. The Dev 36
zip from 2026-12-20 is 85 MB: its `mods/` holds 5 jars and its `gto-installer/tools/`
has the Forge installer. Before building, YUNG's Better Caves 2.0.10 was disabled on
Dev 36 ([mods.md](./mods.md#dev-34-overlay-carry-2026-12-17)): its client jar is
renamed `.jar.disabled` and its `overlay.json` entry moved from `mods` to `removed`,
so `gto server` leaves it out. `gto server` copies the server-side pack jars from the
client instead of downloading them.

On the desktop, with the game closed:

```bash
python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GregTech-Odyssey/tools/gto.py \
  server GregTech.Odyssey-0.6.0-dev36 \
  --zip /tmp/opencode/GTO-dev36-server.zip \
  --out ~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev36-server
```

It writes `~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev36-server/`:

- The zip unpacked, with `mods/` replaced on each run.
- The pack's server jars, copied from the instance once each hash matches the index.
- Your non-`clientOnly` jars from [overlay.json](../tools/overlay.json), including
  Yes Steve Model and Cool Rain; the Dev 36 server has 173 jars.
- `config/` and `defaultconfigs/` from the instance, so the server gets
  `gtocore-rules.txt`, the worldgen and Structurify configs and the recipe datapack in
  `config/openloader/data/warpledge-gto/`.
- Forge 1.20.1-47.4.29, installed with the zip's installer.
- `server.properties` when missing: port 25566, `online-mode=true`, whitelist on,
  2 players; the Dev 36 copy has `motd=GregTech Odyssey 0.6.0-dev36`.

After the build, the folder was adjusted before archiving:

- **YUNG's Better Caves:** absent from the Dev 36 server. Its carver caves overlap the
  noise caves and underground rivers from Dreamwoods: Grand Terrain; only the pack's
  stale `config/bettercaves/` files remain.
- **Worldgen:** Dreamwoods 2.3b and Dreamwoods: Grand Terrain 1.0.0 remain, using
  Grand Terrain's default density functions since the `warpledge-gto-terrain` tuning
  datapack was removed from the client and server on 2026-12-21; existing chunks keep
  the shape they generated with
  ([mods.md](./mods.md#dev-36-worldgen-2026-12-20)). Oh The Biomes We've Gone, CorgiLib,
  Oh The Trees You'll Grow and TerraBlender 3.0.1.11 are disabled on the client and
  absent from the server, along with Biomes O' Plenty, GlitchCore and TerraBlender
  3.0.1.10; stale BWG, BOP and TerraBlender config folders remain under `config/`.
- **Structure mods and spacing:** Luki's Grand Capitals 1.1.3, Luki's Strongholds
  v1.0, Sunken Spires 1.0, Structurify 2.0.43 and YACL 3.6.6 run on both sides.
  YUNG's Better Witch Huts 3.0.3 is disabled on the client and absent from the server,
  so Luki's rebuilt swamp hut generates; a stale `config/betterwitchhuts-forge-1_20.toml`
  remains. `config/structurify.json` has 35 sets respaced, overlap prevention, clean
  ground checks on Luki's five village structures and pillager outpost, and
  `dungeons_arise:small_blimp` disabled;
  [mods.md](./mods.md#dev-36-structure-and-exploration-mods-2026-12-20) and
  [structure-spacing.md](./structure-spacing.md) have the details.
- **StreamsReflowing:** removed from the server folder and archive on 2026-12-21, see
  [mods.md](./mods.md#dev-34-overlay-carry-2026-12-17). Stale
  `config/streamsreflowing*` files remain.
- **Omni Utilities:** the server has `omniutilities-1.20.1-0.8.0.jar` (2026-12-22, network
  version 11) and the client 0.8.1, which can join it. Before 0.5.0, the world,
  `config/`, the 0.4.2 jar and the generated `gtocore/cache` and `hash` went to
  `world-backups/GTO-dev37-2026-12-22-1218-before-omniutilities-0.5.0/`; the backups from
  before 0.4.2 (`-1120-`), 0.4.1 (`-1044-`), 0.4.0 (`-1005-`) and 0.3.0 (`-0839-`) are beside it. The desktop's
  server copy still has 0.1.1, so don't copy it over the laptop's. The copy has the client's
  `config/omniutilities-client.toml` copied to the server. The stale 104 KB server jar
  is in `GTO-backups/removed-mods-2026-12-21/`.
- **Updated overlay jars (2026-12-21):** CreativeCore 2.12.44 and Effortless Building
  Expanded 7.1.1 were copied to the server and the archive repacked. Entity Model
  Features 3.3.17, Entity Texture Features 7.2.11, Entity Culling 1.12.3, Fusion 1.3.18
  and Chroma Patch 1.2.0 are client-only.
- **Combat and variants:** Apothic Combat 1.1.0, Illager Invasion 8.0.7, More Mob
  Variants Passive Edition 1.3.0.1 and Zombie Variants Overhaul 1.0.3 run on both
  sides ([mods.md](./mods.md#combat-and-mob-variants-2026-12-20)). Their jars, the
  updated `warpledge-gto` datapack and `structurify.json` were copied to the server
  folder on 2026-12-20 and the archive repacked; the dedicated server was not started
  after that copy.
- **Yes Steve Model:** kept `config/yes_steve_model/custom/` (45 `.ysm` models) and
  `blacklist.txt`. Removed the client-only `cache/`, `builtin/`, `auth/`, `export/`,
  `custom/starred.txt` and `yes_steve_model-client.toml`. The server config
  `world/serverconfig/yes_steve_model-server.toml` is created on the first world load.
  YSM 2.6.5 syncs the custom models to joining clients.
- **Cool Rain:** `coolrain-1.20.1-Forge-1.0.3.jar` runs on the server; it has no config.
- **Backups:** `config/AdvancedBackups.properties` uses hourly differential backups and
  skips the DH SQLite databases; see [Backups](#backups-2026-12-20).
- **FastChunkGen:** `fastchunkgen-0.51-all.jar` is in `overlay.json`'s `mods` list and
  `config/fastchunkgen.toml` leaves every key at `"default"`.
- **Distant Horizons:** `config/DistantHorizons.toml` is 3.4.1 with the server values
  below. Its jar is patched by `classpatch.py` to clear expired chunk wrappers (same
  jar name, [mods.md](./mods.md#dev-36-structure-and-exploration-mods-2026-12-20));
  `overlay.json` names the 3.4.1 jar so `gto server` copies it.
- **GTCEu:** `gtceu-1.20.1-forge-1.20.1-26.12.8.jar`, the pack's original jar with no
  explosion classpatch; both instances and the server use it ([mods.md](./mods.md)).
- **World rules:** `config/gtocore-rules.txt` carries the Custom set in
  [difficulty-rules.md](./difficulty-rules.md), so the first world is locked to it.
  The `warpledge-gto` datapack's load function sets `keepInventory true`,
  `mobGriefing false` and `doFireTick false` on every world load.

Pack it with:

```bash
tar --xz -cf GregTech.Odyssey-0.6.0-dev36-server.tar.xz \
  --exclude=GregTech.Odyssey-0.6.0-dev36-server/world \
  --exclude=GregTech.Odyssey-0.6.0-dev36-server/backups \
  --exclude=GregTech.Odyssey-0.6.0-dev36-server/logs \
  --exclude=GregTech.Odyssey-0.6.0-dev36-server/crash-reports \
  --exclude=GregTech.Odyssey-0.6.0-dev36-server/gtocore/cache \
  --exclude=GregTech.Odyssey-0.6.0-dev36-server/gtocore/hash \
  -C ~/Documents/Minecraft_Servers GregTech.Odyssey-0.6.0-dev36-server
```

A rebuild never touches `world/`. The final Dev 36 server with the structure mods and
datapack was tested in `GTO-structure-test` on 2026-12-20, before StreamsReflowing was
removed: it loaded 182 mods including Yes Steve Model and Cool Rain, created a fresh
world for seed `-4538764873519285624` and reached `Done (13.887s)!`. The dedicated
server has not been started since StreamsReflowing was removed.
`config/structurify_dump.json` confirmed the respaced sets and clean ground checks,
`locate` found Luki's village, outpost, swamp hut and stronghold and Sunken Spires'
structures, and the generated stronghold portal room had 12 vanilla End Portal Frame
blocks for End Remastered. The copy was stopped afterward. The desktop server folder
has no world.

## First start on the laptop

Back up the existing Dev 34 world first if it matters: stop the server in Omni Server and copy
`~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev34-server/world/` (and
`backups/`) somewhere dated. The Dev 36 archive has no world and unpacking it does not
touch the Dev 34 folder.

1. Copy `GregTech.Odyssey-0.6.0-dev36-server.tar.xz` to the laptop and unpack it in
   `~/Documents/Minecraft_Servers/`:
   `tar --xz -xf GregTech.Odyssey-0.6.0-dev36-server.tar.xz -C ~/Documents/Minecraft_Servers`.
2. In Omni Server, add the Dev 36 folder as a server.
3. Accept the EULA: `echo "eula=true" > ~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev36-server/eula.txt`.
4. To keep the old world, copy the backed-up `world/` into the Dev 36 folder before the
   first start; otherwise the first start creates a new one from the carried rules file.
5. Start it in Omni Server.
6. In its console: `whitelist add warpledge` and `op warpledge`.
7. Connect from the desktop Dev 36 client to `<laptop LAN IP>:25566`.

The first start creates the world from the carried rules file, so it locks in the
Custom set and the in-game View Rules screen shows 12 changes from Normal. The desktop
client has the same 15 lines in `config/gtocore-rules.txt`, so it does not need
a new local world to connect.

## Distant Horizons

DH 3.4.1 runs on both sides and reads the same `config/DistantHorizons.toml`
([mods.md](./mods.md)). In multiplayer the laptop generates distant chunks and sends the
LODs to the desktop.

Both sides use `chunkGeneratorMode = "FEATURES"` and
`generatorPlan = "CHUNKS_ONLY"` since 2026-12-23. `FEATURES` builds LODs without
structures and, unlike `INTERNAL_SERVER`, does not save generated chunks to the region
files. `CHUNKS_ONLY` skips the rough surface pass, so LOD generation takes longer but
the terrain is more accurate. The server previously used `INTERNAL_SERVER` with
`SURFACE_THEN_CHUNKS`; its pregen saved real chunks with structure starts and pieces
but no structure-template entities, so pillager windmills, illusioner towers and other
structures that rely on baked-in template mobs were empty. On 2026-12-23 a throwaway
server copy with the new values completed `dh pregen start minecraft:overworld 0 0 32`
in 15 s with no saved chunks added (531 before and after), and normally generated
chunks kept their template pillagers, vindicators and witches. Existing chunks from the
old pregen stay empty; a new world or regenerated chunks get the template mobs. The old
server file is kept as `config/DistantHorizons.toml.bak-2026-12-23`.

The server's copy is edited after `gto server` and differs from the desktop client in
eight values:

- `numberOfThreads = 14` (client 12) with `threadRunTimeRatio = "1.0"`, giving
  pregeneration most of the CPU threads; lower it if ticks need more room.
- `limitIfServerUnhealthy = false` (client true): pregen runs at full speed and can let
  ticks fall behind while playing. Set it to true to pause generation when ticks lag.
- `pauseIfMovingQuickly = false` (client true), so generation continues while flying.
- `playerBandwidthLimit = 0` (client 500) and `enableAdaptiveTransferSpeed = true`
  (client false), no LAN cap and adaptive pacing.
- `verticalQuality` and `horizontalQuality` `MEDIUM` (client `HIGH`) with
  `enableCaveCulling = true` (client false).

`gto server` copies the client's file, so reapply these values after a rebuild and
repack the archive.

Both sides use the `ChunkUpdateQueueManager` classpatch in
[mods.md](./mods.md#dev-36-structure-and-exploration-mods-2026-12-20). In
`GTO-structure-test` on 2026-12-20, the patched 6 GB test server ran idle at 0.288 ms
mean overall tick time and 20 TPS.

## Pregeneration speed (2026-12-20)

These runs used the old `INTERNAL_SERVER` with `SURFACE_THEN_CHUNKS` config; the server
switched to `FEATURES` with `CHUNKS_ONLY` on 2026-12-23
([Distant Horizons](#distant-horizons)). Re-measure before relying on them under the
current settings.

Four copies of the Dev 36 server folder were run on the desktop (eclipse, Ryzen 7
5800X3D, 16 threads, 31 GB RAM, JDK 25) with the same 12 GB heap and ZGC flags as
the laptop's server; the laptop was offline. Each copy used a fresh world with
`level-seed=246813579`, kept Cool Rain and Yes Steve Model, and had Better Caves off.
After `Done` the console ran `dh pregen start minecraft:overworld 0 0 48`: 577 DH
sections of 4x4 chunks (9,232 chunks), timed from the `Starting pregen` timestamp to
`Pregen is complete` in `logs/latest.log`. `dh pregen status` prints a progress line
with the rolling cps while it runs. Times and cps are wall-clock for this fixed task,
so they show relative effects rather than the laptop's absolute speed.

| Variant | Difference from baseline | Pregen time | Chunks/s | vs baseline |
| --- | --- | --- | --- | --- |
| baseline | none | 47.8 s | 193 | 1.00x |
| no StreamsReflowing | `StreamsReflowing-1.20.1-forge-2.17.5.jar.disabled` | 38.1 s | 243 | 1.26x |
| no YUNG structures | `YungsApi` and the 8 `YungsBetter*` structure jars `.disabled` | 42.1 s | 220 | 1.14x |
| no FastChunkGen | `fastchunkgen-0.51-all.jar.disabled` | 459.6 s | 20.1 | 0.10x |

FastChunkGen accounts for most of the speed: without it the same pregen took 7m 40s.
Removing StreamsReflowing cut the FastChunkGen pregen time by 20%; it was removed on
2026-12-21 because it carved through Dungeons Arise structures, so the server archive
leaves it out. Disabling the YUNG structure set cut it by 12%; the archive keeps that
set. These timings were
measured on the earlier Dev 36 folder before the worldgen mod changes and terrain
datapack; those change world content, not FastChunkGen's relative speedup.

A later pair of staging runs on 2026-12-20 compared the rebuilt Dev 36 server with the
five structure mods and Structurify (170 jars) against the previous BWG-off server
folder (166 jars), both with seed `-4538764873519285624`, under heavy shared host load
(load average around 12 to 51 from another build): 72.98 s against 84.56 s for the same
`dh pregen start minecraft:overworld 0 0 48` task. That shows the new mods and spacing
config did not slow pregen; the absolute times are not comparable to the idle 47.8 s
baseline above.

## Backups (2026-12-20)

Advanced Backups 3.7.1 reads `config/AdvancedBackups.properties`. The pack default is
hourly full `zip` backups, which copy and re-compress the whole world. The server copy
uses:

- `type=differential`: the first backup is a full base, and later backups copy only
  files changed since that base. The restore script in `backups/` restores the base
  plus the chosen differential.
- `frequency.schedule=1:00` with `uptime=true`, `min=0.25`, `max=24.0` and
  `activity=true`, so hourly server uptime with player activity triggers a backup and
  idle uptime is skipped.
- `blacklist=session.lock,*_old,*DistantHorizons.sqlite*`, skipping lock files and the
  rebuildable server DH LOD databases under `world/`, `DIM-1/` and `DIM1/`.
- `purge.count=168` with the existing `purge.size=50.0` GB cap, keeping up to a week
  of hourly backups or 50 GB.
- `chains.compress=false` and `zips.compression=1`, since region files are already
  compressed; `chains.smart=true` and `chains.maxpercent=50.0` stay at defaults.
- `save=true`, `togglesave=true`, `flush=false` and `buffer=1048576` stay at defaults:
  save once, pause autosave during the copy and avoid an extra flush spike.

`gto server` copies the client's default file, so reapply these values after a rebuild
and repack the archive. A differential backup is a complete world copy apart from the
DH database: region files, `world/data` with GTCEu and GTOCore data, player data,
claims and `world/serverconfig` all restore. `config/`, `defaultconfigs/`, mod jars and
`config/gtocore-rules.txt` live outside `world/` and are not rolled back by a world
restore.

To restore, stop the server in Omni Server, run the restore script in `backups/` and restore the
chosen full base with its differential chain. After restoring, delete leftover
`DistantHorizons.sqlite*` under `world/data/`, `world/DIM-1/data/` and
`world/DIM1/data/` so DH rebuilds its LOD database.

## Client-only jars

The zip decides which of the pack's own mods run on a server, so `clientOnly` only
covers hand-added ones: AmbientSounds, Better Controls, Cave Dust, Chroma Patch,
Durability Tooltip, EMF, ETF, Entity Culling, Fusion, Highlighter, Iceberg, Keep
Stepping, More Overlays Updated, Ok Zoomer, Omni Crafter, Presence Footsteps,
Resourcify, Shoulder Surfing Reloaded, Smooth Swapping, Sound Physics Remastered,
Supermartijn642 Config Lib and Drip Sounds. The Dev 36 server has 173 jars; the Dev 34
server had 172. Cool Rain and Yes Steve Model run on the server too. A hand-added mod
that crashes the server names a client class (`net.minecraft.client...`) in the crash
report; add its modId and rebuild the folder. The client keeps every jar, so the list
only changes the server.

## A new dev build

After `gto carry` into the new instance, download that release's server zip, run
`gto server <new instance> --zip <zip> --out <old folder> --tar` and move the archive
over the laptop's folder. Back up the laptop's `world/` and `backups/` first and stop
the server in Omni Server; the world stays, since dev builds warn of corrupted saves. Reapply the YSM
clean-up, DH server values, backup settings, Better Caves removal if the pack brings it
back, run `gto.py datapack` for the recipe and world-rule pack, and check the rules file
before repacking. A new Forge version changes the `unix_args.txt` path in
Omni Server's launch target.
