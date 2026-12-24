# GTO 0.6.0 Added Mods

The jars added by hand, on top of the pack. Descriptions come from each jar's
`META-INF/mods.toml`. The sections from 2026-11-07 to 2026-11-15 were written for dev27;
[Dev 33 remake](#dev-33-remake-2026-11-20) says what was dropped and added when the pack
was rebuilt on dev33, and each older section names its jars that went.

## Dev 34 overlay carry (2026-12-17)

Dev 34 received 51 of the Dev 33 overlay jars. Left out:
`toms_storage`, `Toms-Performant-Storage`, `moreoverlays` (Dev 34 has no JEI),
`entityculling`, and `Highlighter` with its `Iceberg` library. The tuned
`config/bettermineshafts-forge-1_20.toml` was copied, and Dev 34's Open Loader
`warpledge-gto` pack, which had only the Maid Spell gates, got the 46 Simply Swords
recipes from [warpledge-gto](../datapack/warpledge-gto/data/simplyswords/recipes).

A staging trial loaded 237 mods and joined a copy of `SRTG-Test1` with no crash or new
load failure. New log lines were AllTheLeaks failing to hook EMF's animation context,
Delightful adding campfire recipes to Maid Storage Manager's duplicate-recipe log, and
EMI's repair-recipe message count reaching seven; the Youkai kettle mixin warning and
load warnings match Dev 33. `SRTG-Test1` on Dev 34 was not touched, and new-world
worldgen was not tested.

**Mod updates (2026-12-17).** Thirteen overlay jars were updated: AmbientSounds 6.4.0,
CreativeCore 2.12.43, Chroma Patch 1.1.0, Drip Sounds 0.6.4, Entity Model Features
3.3.16, Entity Texture Features 7.2.10, Fusion 1.3.17, Maid Builder 1.3.0, Resourcify
1.8.8, Shoulder Surfing Reloaded 5.4.0, Spice of Life: Maid 1.1.1, Touhou Little Maid:
Sophisticated 1.3.1 and YUNG's Better Caves 2.0.10. Sophisticated Building 5.1.2 was
replaced by Effortless Building Expanded 7.1.0, which changed its mod id and migrates
worlds and configs on load. Youkai's Homecoming stays at 2.7.2: 2.7.3 removes
`CardHolder`, which Maid Spell 1.8.2 reflects on server start, crashing the world load.

**Effortless Building (2026-12-17).** Dev 34 had two Effortless Building jars: the
pack's `effortlessbuilding-1.20.1-3.11.jar` and the overlay's
`effortlessbuildingexpanded-forge-1.20.1-7.1.0.jar`. The base mod is disabled by hand
(`.disabled`, matching `overlay.json`'s `removed` list); Effortless Building Expanded
7.1.0 and Placement Fix stay on.

**Terralith restored on Dev 34 (2026-12-17), then disabled.** SRTG 1.0.2 with
`srtg-gto-compat` and UltraTerraForged 1.0.4 were tried in staging and removed. Dev 34
went back on the pack's Terralith jar (`Terralith_1.20.x_v2.5.4.jar`, same as Dev 33)
and `SRTG-Test1` opened cleanly again, but the jar is `.disabled` on Dev 34 and is now
in `overlay.json`'s `removed` list. `New Worldfgdfhdfrfhg` was created on 2026-12-19
with Biomes O' Plenty and Dreamwoods instead; Dev 36 carries that removal.

**YUNG's ores.** `config/bettermineshafts-forge-1_20.toml` keeps `Enable Ore Deposits`
false and `config/betterdungeons-forge-1_20.toml` sets `Allow Ore Blocks in Corners` to
false, so YUNG's structures place no vanilla ores; Better Caves 2.0.10 added no ore
features before it was disabled on Dev 36.

**Tectonic removed (2026-12-17).** Tectonic 3.0.17 and its required Lithostitched
1.4.12 were removed from Dev 34 and staging after its world generation became slow once
play continued. The 3.0.17 GTO preset loaded Terralith with 1,705 biomes; 644 full
chunks had 98,634 GTCEu ore blocks across 102 ore types and 16 indicator types, with no
Tectonic or Lithostitched mixin errors or far-chunk errors.
Main-menu to in-game took 31.6 s and the session logged one GTO stall watchdog line at
tick 0 plus three Can't keep up warnings. `config/tectonic.json` is no longer carried and
Terralith remains. Worlds generated with Tectonic keep those chunks; new chunks use
Terralith alone and can seam at the old terrain.

**Difficulty and explosions (2026-12-17).** The custom world rules turn off weather and
terrain explosions, make active transformers harmless and stop terrain damage
([difficulty-rules.md](./difficulty-rules.md)). GTCEu 26.12.5 still explodes machines on
overvoltage and dry boilers regardless of its config, and GTO's own Fission Reactor and
Stellar Forge classes override `doExplosion`. An attempt to
classpatch GTCEu's `IExplosionMachine` was reverted the same day because the modified
GTCEu jar broke client login with `Unexpected custom data from client`; both instances
and the server use the original jar.

**Omni Crafter and Omni Utilities (2026-12-17).** `omnicrafter-1.20.1-0.1.0.jar`
and `omniutilities-1.20.1-0.1.0.jar` are the 1.20.1 Forge builds from
`~/Projects/omnicrafter-1201` and `~/Projects/omniutilities-modern`. Omni Utilities
adds the inventory trash slot and replaces TrashSlot and Trashslotblacklist, which are
off. Omni Crafter's Save materials code was patched to read GTO's GTCEu 26.12.5
`GTRecipeDefinition.RECIPES`; staging logged `Save materials: 3355 machine recipes for
1813 GT parts read in 286 ms` and completed iron-hammer crafting runs before both jars
were copied to Dev 34. `omnicrafter` is client-only; both client configs are in
`overlay.json`'s carry list.

**Omni Utilities Alt menu (2026-12-20).** The rebuilt `omniutilities-1.20.1-0.1.0.jar`
(`5d90ae2`) adds the Alt menu wheel; the previous jar is in Dev 36's
`mods.bak-2026-12-20/`. Its network version went from 2 to 3, so a server still on the
older jar refuses this client: copy the same jar to the server. Dev 36's
`omniutilities-client.toml` has `[menu] showUnported = true` so the unported tools show.
Left Alt is also bound to Shoulder Surfing's free look, GTOCore's implant action and
three Maid Storage Manager keys.

**Omni Utilities Inspect (2026-12-20).** The rebuilt `omniutilities-1.20.1-0.1.0.jar`
(`a74dbf5`) adds Inspect and its Find tab; the previous jar is in Dev 36's
`mods.bak-2026-12-20-inspect/`. Network version 3 to 4: a server needs the same jar.
Inspect's panel key is V.

**Omni Utilities Block Swap and Farming (2026-12-21).** `omniutilities-1.20.1-0.1.1.jar`
(`69d75c9`) is on both the Dev 36 client and server; the Phase 2 jar is in each one's
`mods.bak-2026-12-21-swap/`. Network version 4 to 5: a server needs the same jar. GTOCore
caches each mod's resources by jar file name in `gtocore/cache/`, so a rebuilt jar needs a
new version number or its new texts show as raw keys.

**Omni Utilities Building and Logistics (2026-12-21).** `omniutilities-1.20.1-0.2.1.jar`
(`0a37513`, checked by warpledge) is on the Dev 36 client and the laptop's server, which
went straight from 0.1.0; its old jar and GTO cache are in the server's
`mods.bak-2026-12-21-omniutilities/`. The client's 0.1.1 is in
`mods.bak-2026-12-21-build/`. The server copy on the desktop still has 0.1.1. Network
version 5 to 6, and it adds its first items (the Reach Upgrades), so client and server need
the same jar. The upgrades are made at
a crafting table, because GTO drops GregTech recipes that other mods save. New recipes in a
mod's jar stay hidden until `gtocore/cache` and `gtocore/hash` are cleared. GTO also turns
off all Open Parties and Claims protection (`ChunkProtectionMixin`), so anyone can build in
anyone's claim, by hand or with Omni Utilities.

**Omni Utilities Select, Pipes and Measure (2026-12-22).** `omniutilities-1.20.1-0.3.0.jar`
is on the Dev 37 client, with 0.2.1 in its `mods.bak-2026-12-22-select/`, and on the laptop's
server, with 0.2.1 in its `mods.bak-2026-12-22-omniutilities/`. Network version 6 to 7, so
client and server need the same jar.

**Omni Utilities 3D editor (2026-12-22).** `omniutilities-1.20.1-0.4.0.jar` is on the Dev 37
client, with 0.3.0 in its `mods.bak-2026-12-22-editor/`, and on the laptop's server, with 0.3.0
in its `mods.bak-2026-12-22-omniutilities-0.3.0/`. Network version 7 to 8, so client and
server need the same jar.

**Omni Utilities 0.4.1 (2026-12-22).** Building's break shapes now take the held tool's own
mining time, and the 3D editor got three fixes. On the Dev 37 client and the laptop's
server, each with 0.4.0 in its `mods.bak-2026-12-22-omniutilities-0.4.0/`. Network version 8
to 9, so client and server need the same jar.

**Omni Utilities 0.4.2 (2026-12-22).** The 3D editor's camera stops at blocks, so it can't look
through walls or into closed caves, and Measure's tapes got a list in the Alt menu and can be
moved and removed. On the Dev 37 client and the laptop's server, each with 0.4.1 in its
`mods.bak-2026-12-22-omniutilities-0.4.1/`. Only client code changed and the network version is
still 9.

**Omni Utilities 0.5.0 (2026-12-22).** Tools now need an Omni Wrist Unit (LV, MV or HV) and use its
charge, 32 EU a block, and the 3D editor needs a linked Omni Station. Inspect, Measure and
Building's Single and Line stay free. Both are made at a crafting table; the units fill in any
GregTech charger and the station from cables. The Reach Upgrades can't be crafted any more, but
learned ones still count. `[progression]` in the world's `serverconfig/omniutilities-server.toml`
turns it off or changes the costs. On the Dev 37 client and the laptop's server, each with
0.4.2 in its `mods.bak-2026-12-22-omniutilities-0.4.2/`. Network version 9 to 10, so client
and server need the same jar. New recipes, so `gtocore/cache` and `gtocore/hash` were
cleared on both.

**Omni Utilities 0.6.0 (2026-12-22).** Every tool works with the Omni key and the same two clicks, and
a walkthrough teaches them (the **?** on the wheel). On the Dev 37 client and the laptop's server,
each with 0.5.0 in its `mods.bak-2026-12-22-omniutilities-0.5.0/`. The network version is still
10, so a 0.5.0 client can still join, but taking back a step in Building and Pipes needs 0.6.0
on both.

**Omni Utilities 0.7.0 (2026-12-22).** Previews and Inspect draw much faster, and the tools have quiet
sounds. On the Dev 37 client and the laptop's server, each with 0.6.0 in its
`mods.bak-2026-12-22-omniutilities-0.6.0/`. The network version is still 10, so a 0.6.0 client can
still join; Inspect's lighter scans and the undo fix for far blocks are on the server's side.

**Omni Utilities 0.8.0 (2026-12-22).** A new look for every tool, and Building's Place/Break slot, which
picks the tool to break with. On the Dev 37 client and the laptop's server, each with 0.7.0 in its
`mods.bak-2026-12-22-omniutilities-0.7.0/`. Network version 10 to 11, so client and server need it
together. The world backup from before it is `GTO-dev37-2026-12-22-1739-before-omniutilities-0.8.0/`.

**Omni Utilities 0.8.1 and Omni Crafter 0.1.1 (2026-12-23).** A quick Alt+Alt puts the Omni tool
away and takes it out. The tutorial's stage now uses one fixed far spot, and Distant Horizons holds
still while a lesson runs, so it no longer builds terrain around each lesson. Omni Crafter leaves
clicks on EMI items to EMI; C over an item puts it in the plan. Both are client-only changes on the
Dev 37 client, with the old jars in its `mods.bak-2026-12-23-omni/`. Omni Utilities' network version
is still 11, so the server keeps 0.8.0.

**Omni Utilities 0.9.0 and Omni Visuals 0.1.0 (2026-12-23).** Omni Utilities gets a settings window
(from the wheel or the mod list), step-up that replaces Keep Stepping, and pickups that can fill the
main inventory first (off by default). Its faster climbing stands aside while Better Climbing is
installed. Omni Visuals is a new client-only mod with the inventory effects from GTNH. Both are on
the Dev 37 client, with 0.8.1 and the Keep Stepping jar in its
`mods.bak-2026-12-23-omniutilities-0.8.1/`. The network version went from 11 to 12, so
client and server need it together. The laptop's server has 0.9.0 too, with 0.8.0 and its server
settings in `mods.bak-2026-12-23-omniutilities-0.8.0/`; Omni Visuals stays off it.

**Omni Visuals 0.2.0 (2026-12-23).** Adds dark mode for light windows from any mod. The moon beside a
window switches it, and Shift-click leaves that window alone; whole mods are left alone on the settings
page. GTO's machines go dark whichever light scheme is picked in GTO's own menu, and that choice isn't
changed. 0.2.1 adds a button under the moon in the inventory that opens the settings. On the Dev 37
client, with the older jars in its `mods.bak-2026-12-23-omnivisuals-0.1.0/` and `-0.2.0/`.

**Omni Visuals 0.3.0 (2026-12-23).** Blocks shake and shed chips while mined, burst into bits and drop
into place; rare drops glow on the ground and show their tooltip when looked at; damage and healing
show as numbers; windows rise and fade in. It sets Modern UI's window blur to 7, in place of Modern
UI's own number, until "Set the blur" is off. Everything has other styles and an off switch in its
settings. In a pack copy the drawing took at most 0.42 ms a frame with ComplementaryUnbound r5.10.1 and
0.12 ms without, both with 400 bits in the air, and about 0.1 ms for drops and tooltip. 0.3.1 lights
moving blocks as terrain, since the Complementary edit's block program has no smooth lighting with
`RP_MODE=3` and made them look lit up until they landed. On the Dev 37 client, with the older jars in
its `mods.bak-2026-12-23-omnivisuals-0.2.1/` and `-0.3.0/`.

**Omni Visuals 0.4.0 (2026-12-23).** Mining cuts a hole where you aim, a block outline of its own wraps
what's left, and mobs and players fall apart when they die. Mobs lean back and lose bits when hit, char,
drip or frost over with their effects, and climb out of the ground when they appear. Only the picture
changes, and each part has its styles and switches on four new settings pages. GregTech's area outline
and grid stay. In a pack copy with the Complementary edit a hole took 0.08 ms to cut, 83 mob pieces
0.72 ms a frame and a coat of frost 0.36 ms a mob; without shaders the pieces took 0.18 ms. 238 of the
pack's 241 living mob types came apart. The server mixes effect colours, so poison, wither and slowness
only show on a mob that has no other effect. Yes Steve Model players are untested. On the Dev 37 client,
with the older jar in its `mods.bak-2026-12-23-omnivisuals-0.3.1/`.

**Omni Visuals 0.5.0 (2026-12-23).** The hotbar's marker glides, the chosen item swings, its name shows
on a tag above the slot, counts roll after a pickup, and a slot pulses red below 10% durability. A list
on the right shows what you pick up and how many you have. Items that arrive without flying to you (a
mod's harvest, a command) are found by comparing the inventory while no window is open, and creative
stays quiet. Six lines took 0.15 ms a frame in a pack copy. Playing on a server is untested. On the
Dev 37 client, with the older jar in its `mods.bak-2026-12-23-omnivisuals-0.4.0/`.

**Omni Visuals 0.6.0 (2026-12-23).** Stuck machines get a warning sign on their front, multiblocks
click together when they form, coils breathe while they work, and finished AE2 crafts leap out of the
crafting monitor. The Machines settings page has the other looks. In a pack copy an electric blast
furnace formed, broke, was repaired and stayed quiet after rejoining, also under Complementary; 700
moving blocks took 0.5 ms a frame after one 17 ms frame at the start. Machine states and the AE2 job
were set by the test, so real recipes and playing on a server are untested. On the Dev 37 client, with
the older jar in its `mods.bak-2026-12-23-omnivisuals-0.5.0/`.

**Omni Enhancements 0.7.0 (2026-12-24).** Omni Visuals under a new name, with nothing else changed. Its
mod id, jar and settings file are new too (`config/omnienhancements-client.toml`, moved over by hand).
Tested in a pack copy. On the Dev 37 client, with the older jar and settings in its
`mods.bak-2026-12-24-omnivisuals-0.6.0/`.

**Omni Enhancements 0.8.0 (2026-12-24).** Swords, pickaxes, axes, shovels, hammers, wrenches and drills
each come out in their own way and mine with their own swing, in first person. The settings pages Taking
out tools and Mining swings have the other versions. In a pack copy hits fell within 2 ms of the game's
sounds, deepslate took 15 to 16 ticks with and without it, and a chainsaw at work made no difference to
the frame time (2.0 ms). It also draws right in the left hand and under Complementary. Fighting with
Better Combat and playing on a server are untested. On the Dev 37 client, with the older jar in its
`mods.bak-2026-12-24-omnienhancements-0.7.0/`.

**EMI Marker Fix (2026-12-23).** Dev 37's EMI plugin for GTCEu stops with an error on the solar
surface's missing dimension icon, so machine recipes lose their categories and workstations.
`emi-marker-fix-1.0.0.jar`, client-only and built from [tools/emimarkerfix](../tools/emimarkerfix/),
fills in the icon. In a copy of the pack the plugin then loads and 266 EMI categories list their
machines. GTO fixed it on 2026-12-23
(commit f48d890, [issue 2326](https://github.com/GregTech-Odyssey/GregTech-Odyssey/issues/2326)), so drop the jar with
the next dev build.

**Entity Keep Fix (2026-12-23).** GTO only saves some chunks
([internals/mixins.md](./internals/mixins.md#world-and-chunk-ticking)) and drops the entities in the
rest. In a copy of the Dev 37 client a tamed wolf, a tamed horse and a boat left in untouched chunks
were gone after the chunks unloaded. `entity-keep-fix-1.0.0.jar`, built from
[tools/entitykeepfix](../tools/entitykeepfix/), marks a chunk as saved once it holds a pet, a
villager, a named or leashed mob, or a vehicle such as a boat, minecart, rocket or lander. With it a
wolf, horse, boat, rocket, lander and villager all came back and were in the world's files. It is on
the Dev 37 client and the laptop's server, which is the side that needs it. In a copy of that server
a wolf, horse, boat, villager, rocket and chest minecart also survived a restart, and a wild cow did
not.

**FastEvents crash fix (2026-12-23).** The second start of a copied server crashed five seconds after
`Done` with `Cannot store to object array because "holder.restOriginal" is null` in FastEvents
1.20-26.10.1, a pack jar. It keeps the listeners of each event call site in fields it fills without a
lock, and the world generation threads of FastChunkGen or Distant Horizons can reach a new call site
together. [classpatch.py](../tools/classpatch.py) now replaces `FastDispatch` from
`tools/classpatch/fastevents/` with one that swaps the whole entry at once. Eight threads on one call
site made the original throw the same error, send events to the wrong listener and lose a few; the
patched one did none of that in 480,000 events of each kind. Both sides have it, with the client's
original in `mods.bak-2026-12-23-omni/`. The crashed server process hung and had to be killed, so
restart on crash doesn't fire after one of these. No report of it was found on GTO's tracker.

**Effortless Building Expanded removed (2026-12-22).** Omni Utilities 0.8.0's
Building replaces `effortlessbuildingexpanded-forge-1.20.1-7.1.1.jar`, and
`EffortlessBuilding-PlacementFix-1.0.jar` fixed placement for Effortless Building and
Sophisticated Building, so both jars moved from the `overlay.json` `mods` list to
`removed` and from the Dev 37 client and laptop server to
`mods.bak-2026-12-22-remove-effortless/` (client 221 to 219 jars, server 171 to 169).
`gtocore/cache` and `hash` were cleared on both. The pack's optional Effortless
Building stays in `removed`; stale `config/effortlessbuildingexpanded-client.toml` and
`-common.toml` files remain on both sides. Effortless Building Expanded's compressed
blocks, randomizer bags, Reach Upgrades and Building Upgrades go with it.

**FTB Essentials commands (2026-12-22).** `/back` and `/rtp` are switched off
(`enabled: false` under `teleportation.back` and `teleportation.rtp`) in
`defaultconfigs/ftbessentials-server.snbt`, now in `overlay.json`'s `carry` list and
copied to the laptop server's `defaultconfigs/`. Other FTB Essentials commands stay on.
The existing server world's `world/serverconfig/ftbessentials.snbt` was left alone
since the world will be remade; new worlds copy the default.

**Natural Spawn Fix and Youkai weights (2026-12-22).** GTO's gtolib
`ServerChunkCacheMixin` cancels `ServerChunkCache.tickChunks` on nine of every ten
ticks with a random per-dimension offset, so natural monster spawns, structure
`spawn_overrides` (Illager fort, Dungeons Enhanced camps and ships, Luki outposts,
YUNG's dungeons, Sunken Spires) and `tickCustomSpawners` run 1/10 as often, and passive
`CREATURE` animals only run when `gameTime % 400 == 0`, which most offsets never hit.
`natural-spawn-fix-1.0.0.jar` built from [tools/spawnfix](../tools/spawnfix/) runs the
vanilla natural and custom spawner pass on the cancelled ticks only, detected by the
spawn state changing when GTO runs; GTO's jars are untouched. It is in `overlay.json`'s
`mods` list on the Dev 37 client and laptop server and both cleared `gtocore/cache`
and `hash`. [gregify.py](../tools/gregify.py) also
overrides Youkai's boar and deer biome modifiers from weight 20 to 5
(`YOUKAI_WEIGHT_DIVISOR = 4`) while keeping the Dreamwoods spawn tags; the regenerated
`warpledge-gto` datapack is on both sides, and the weight change applies to new worlds.
On 2026-12-23 a scripted night in a copy of the client held at 70 monsters, vanilla's cap for
one player, with 37 to 40 animals and ticks around 5 ms.

**Youkai Region Fix (2026-12-23).** Youkai's Homecoming registers TerraBlender
overworld region `youkaishomecoming:overworld` (weight 2) and maps seven vanilla biomes,
including `plains` to `youkaishomecoming:animal_path`; Dreamwoods does not use
TerraBlender, so that ~1/6 of the overworld used a vanilla-layout biome table without
Dreamwoods's biomes and made Animal Path common. `youkai-region-fix-1.0.0.jar` built
from [tools/youkaifix](../tools/youkaifix/) replaces the region at server start with
the six Sakura swaps and weight 2, dropping the plains mapping so plains stays plains;
Youkai, TerraBlender, Dreamwoods and GTOCore jars are untouched. Animal Path has no
unique spawns, crops, structures or loot, and Youkai crops and mobs still spawn in
Dreamwoods through the `warpledge-gto` tags and Dreamwoods's vanilla biome tags. It is
in `overlay.json`'s `mods` list on the Dev 37 client and laptop server, and both
cleared `gtocore/cache` and `hash`. A headless copy of the Dev 37 server on a fresh
world loaded `youkai_region_fix`, located `youkaishomecoming:sakura_forest` 1605 blocks
away, and found no `youkaishomecoming:animal_path`; existing chunks keep Animal Path
until the world is remade.

**Dungeons Arise Small Blimp disabled (2026-12-22).** Structurify's `structures` list
in `config/structurify.json` sets `is_disabled: true` on
`dungeons_arise:small_blimp`, from `DISABLED_STRUCTURES` in
[tools/structures.py](../tools/structures.py). Its start piece `small_blimp_ladders_0`
is a 48-block ladder column that Distant Horizons draws as a solid block pillar; the
other Dungeons Arise airships have no ladder start piece and stay enabled. The client
and laptop server configs have 35 respaced sets and 34 structure entries (27
overlap-exempt, 6 clean-ground, 1 disabled), with the previous files kept as
`config/structurify.json.bak-2026-12-22`. Existing chunks keep any Small Blimp already
generated; new chunks require both game and server to restart with the config.

**GTOCore leak mute (2026-12-19).** `gtocore-leakmute-1.0.0.jar` is a client-only
Forge mod built from [tools/leakmute](../tools/leakmute/); `build.py <mods folder>`
rebuilds it. GTOCore's client leak monitor has no config toggle and posts
hardcoded Chinese warnings plus a `排查工具` line to chat at most every five minutes
while it suspects a leak. The mod cancels those system chat lines through Forge's
`ClientChatReceivedEvent`; GTOCore's jar stays unmodified, its `[LeakMonitor]` lines
still go to `latest.log`, and other chat is untouched. It's in `overlay.json`'s
`clientOnly` list, so `gto server` skips it; a future dev build that changes the
warning wording needs the prefix list in `LeakChatFilter.java` updated.

**Dev 36 update (2026-12-20).** `GregTech.Odyssey-0.6.0-dev36` was built fresh from the
release zip and received the Dev 34 overlay, configs, YSM models, shaders and world with
`gto carry --saves`. The pack updates GTO's own jars and forks: `gtocore` 26.12.8,
`gtceu` 26.12.8, `ae2` 15.2612.8, `emi` 1.26.1201, `ars_nouveau` 4.12.31, `botania`
500.2611.7, `expatternprovider` 1.2612.6, `gtorenders` 26.12.1, `gtoutils` 26.12.1,
`datasynclib` 26.11.4 and `gto-seal-runtime` 2.0.0; ExtraBotany, MythicBotany and the
standalone ME Requester are gone (ME Requester merged into AE2, Botania streamlined),
and the `gto_i18n` Open Loader en/ja/ru language pack is added. Dev 36's changelog
retiers the Advanced Hyper Reactor coolants (Tier 2 Starlight, Tier 3 Cosmic Essence, all
4 mB/s) and fixes crashes loading mana machines from old dev saves, the Sophisticated
Backpack Magnet Upgrade with Mana Pool, an EMI disconnect crash and the Building Wand.
`mixinpatch.py` and `classpatch.py` were rerun; `pbrpack.py --replace` regenerated
`Warpledge GT PBR.zip`. The FTB quest fixes from [quests.md](./quests.md) were reapplied
to the fresh dev36 files. Delightful 3.8.1 was disabled after its first launch crashed on
a missing `BotaniaAPI.getManasteelItemTier()` (Modular Routers then failed to register
its creative tab as a cascade); its overlay entry moved to `removed`. Maid Storage
Manager 1.15.6 then stopped the next launch in the deferred work queue: its six Botania
auto-craft generators reference `RunicAltarRecipe`, `ManaInfusionRecipe` and other
recipe classes Botania 500 removed. `classpatch.py` now replaces its `Integrations`
class so `botania()` returns false, skipping those six generator types while the rest of
the mod and its add-ons load. YUNG's Better Caves 2.0.10 is disabled on Dev 36
(2026-12-20): its carver caves overlap the noise caves and underground rivers from
Dreamwoods: Grand Terrain. The jar is renamed `.jar.disabled`, its `overlay.json` entry moved
from `mods` to `removed`, and the Dev 36 server build leaves it out. `gto check` and the
test checklist remain.

**Dev 37 update (2026-12-21).** Dev 37 rolls Botania back from the stripped-down 500.2611.7 to the full fork, 457.2612.1, which bundles
ExtraBotany and MythicBotany again. The rest of the pack moves to `gtocore` 26.12.9, `gtceu`
26.12.9, `ae2` 15.2612.9, `ars_nouveau` 4.12.32 and `expatternprovider` 1.2612.7, and drops
LibX and Event Wrapper. The release zips' configs are identical to Dev 36's, so the client
is a copy of the Dev 36 instance with those jars swapped, and the server got the same swap.
No other mod references a class or method the new jars lack (checked by scanning every
jar). `pbrpack.py --replace` gave the same counts as Dev 36. The
[changelog](https://gtodyssey.com/articles/1ddce277-29dc-442e-b5b7-308a7c77890d) says saves
played on Dev 35 or 36 migrate their mechanized magic machines back to Botania blocks; the
server's world had none. A copy of that world started twice on Dev 37 with no error its
Dev 36 log lacked. Delightful and Maid Storage Manager's six Botania generators, both
switched off for Botania 500, haven't been retried.

**AmbientSounds 6.4.1 (2026-12-20).** Updated from 6.4.0 to 6.4.1
after entering the Nether crashed the client with a `NullPointerException` in
`AmbientSoundProperties.getFadeInVolume` because `engine` was null. The 6.4.1 changelog
lists "Fixed crash when entering the nether". It is client-only. A staging run moved
from the End to the Nether without the crash.

**Mod updates (2026-12-21).** Seven overlay jars were updated: CreativeCore 2.12.44,
Effortless Building Expanded 7.1.1, Entity Culling 1.12.3, Entity Model Features
3.3.17, Entity Texture Features 7.2.11, Fusion 1.3.18 and Chroma Patch 1.2.0. Entity
Culling had been missing from the Dev 36 client and was installed again. EMF 3.3.17
and ETF 7.2.11 fix Fresh Animations swing, named-part and texture edge cases (their
Modrinth changelogs, 2026-12-21); the Dev 36 server has the CreativeCore and Effortless
Building Expanded updates and its archive was repacked. Chroma Patch's 1.20.1 jar still
builds Eclipse patch 1.1.0; GTO's Eclipse Warpledge Edit is GTNH's 1.2.0 build
([shaders.md](./shaders.md)). Dreamwoods stays at 2.3b, Maid Spell at 1.8.2 and Youkai's
Homecoming at 2.7.2 for the compatibility reasons above.

**StreamsReflowing removed (2026-12-21).** Its carved rivers broke large Dungeons Arise
structures, which generate half-carved where a stream slipped past its structure guard.
The Streams Reflowing 2.15.2 changelog notes early world generation can miss structures
(read 2026-12-21), it has no structure blacklist, and Modrinth lists 2.17.5 as the
latest 1.20.1 release (checked 2026-12-21). The jar is removed from the client and
server, its `overlay.json` entry moved from `mods` to `removed`, and the server archive
was repacked without it. Existing chunks keep their carved streams; new chunks and new
worlds do not. Stale `config/streamsreflowing*` files remain on both sides.

**Worldgen and shader mods added on Dev 34 (2026-12-19).** `New Worldfgdfhdfrfhg` was
created with Biomes O' Plenty 19.0.0.96 (with GlitchCore 0.0.1.1 and TerraBlender
3.0.1.10) and Dreamwoods 2.3 + Dreamwoods: Grand Terrain 1.0.0, while Terralith was
disabled. FastChunkGen 0.51 was re-added after its Dev 33 removal, so its `removed`
entry is gone. Euphoria Patcher 1.11.7-r5.10.1 and Supplemental Patches 1.0.2 (both
client only) drive the Complementary shaders; Dev 34's Oculus config selected
`TerraFirmaGreg-Shaders-Complementary-3.1.6.zip`, while Dev 36's Oculus config selects
`Supplemental Patches 1.0.2`, generated from
`ComplementaryUnbound_r5.10.1 + EuphoriaPatches_1.11.7` (checked 2026-12-21). All eight
jars are in `overlay.json`'s `mods` list. Of those eight, Biomes O' Plenty, GlitchCore and
TerraBlender 3.0.1.10 were disabled, and BWG was tried and disabled too; the Dev 36
worldgen section below has the final set. `carry` also copies
`config/yes_steve_model/custom/`
(45 `.ysm` models and `starred.txt`), `config/oculus.properties`,
`config/euphoria_patcher/settings.toml`, `config/BetterControls.json`,
`config/chloride-client.toml`, the Biomes O' Plenty, Dreamwoods, FastChunkGen and
TerraBlender configs, the Xaero minimap config and map data, `servers.dat`, and the
ComplementaryUnbound and TerraFirmaGreg shader zips and settings. MoreMoreLang was
enabled on Dev 34 despite the `removed` entry; `gto carry` disabled it on Dev 36, with
Terralith.

## Dev 36 worldgen (2026-12-20)

The Dev 36 client first switched from Biomes O' Plenty 19.0.0.96 (with GlitchCore
0.0.1.1 and TerraBlender 3.0.1.10) to Oh The Biomes We've Gone 1.8.3 with CorgiLib
4.0.3.6, Oh The Trees You'll Grow 1.7.4 and TerraBlender 3.0.1.11, then disabled BWG
and its dependencies on 2026-12-20 after broken floating structure pieces appeared and
stopped with them off. Those seven biome jars are `.disabled`; Biomes O' Plenty, GlitchCore, BWG,
CorgiLib, Oh The Trees You'll Grow and TerraBlender are in `overlay.json`'s `removed`
list, and `config/biomeswevegone` is no longer carried. The Dev 36 server was rebuilt
from that client with 166 jars at that point, then reached 170 jars after the structure
update below. Dreamwoods 2.3b and Dreamwoods: Grand Terrain 1.0.0 remain;
Grand Terrain's BWG support is optional.

**Grand Terrain tuning removed (2026-12-21).** The `warpledge-gto-terrain` datapack
overrides were removed from the client, server and repo. Dreamwoods: Grand Terrain
1.0.0 is data-only with no config file and runs with its own density functions:
`max_offset` 1.872, `rolling_hills` 1.0, `terrain_spline/roughness` 0.4/1.0,
`terrain_spline/jaggedness/continents` 0.65 and temperature/vegetation `xz_scale`
0.25. The removed tuning had used 1.75, 0.45, 0.08/0.16, 0.12 and 0.12. Only new
chunks and worlds use the default terrain; existing chunks keep their shape.

**Dreamwoods biome tags (2026-12-20).** [gregify.py](../tools/gregify.py) also
extends existing mod tags in `warpledge-gto` so their mobs and structures appear in
Dreamwoods' custom biomes. `minecraft:has_structure/desert_pyramid` gains
`dreamwoods:arid_plains`, which also covers desert creepers and Dungeons Enhanced's
desert temple and tomb. The other merges cover Creeper Overhaul's dark oak tag and
stony-peaks hills modifier, Enderman Overhaul's flower fields, ice spikes and
windswept hills tags, YUNG's Better Mineshafts acacia, ice, oak and snowy spruce tags,
Dungeons Arise's six plains sets and Keep Kayra swamp tag, Dungeons Enhanced's monster
maze, and Youkaishomecoming's boar, deer, lamprey, red bean and white grape tags.
Optional entries and keys such as `remove` are kept. Ocean, dripstone, lush cave and
mushroom variants stay on vanilla biomes because Dreamwoods has no matching custom
ones. Staging on 2026-12-20 loaded the world with no new tag errors and
`/execute if biome` passed for the desert, dark forest, plains, snowy forest and
windswept hill tags after `/fillbiome`.

## Dev 36 structure and exploration mods (2026-12-20)

Five jars were added to `overlay.json`'s `mods` list and both the client and server:

| Jar | Mod | What it does |
| --- | --- | --- |
| `lukis-grand-capitals-1.1.3.jar` | Luki's Grand Capitals | Data-only Forge pack that rebuilds vanilla villages and pillager outposts, adds a rebuilt swamp hut, sets `minecraft:villages` to 50/35 chunks and gives village chests richer loot (10 to 15 rolls). Its 1.1.3 jar and datapack both omit the `revampedvillages:outpost/points` template pool that `outpost/skirts/target_road` targets; `warpledge-gto` supplies it as an `empty_pool_element`, which keeps the layout and stops the JigsawPlacement warning |
| `lukis-strongholds-v1.0.jar` | Luki's Strongholds | Data-only pack that replaces the stronghold with a jigsaw layout. Its `portal_room` template has 12 vanilla End Portal Frame blocks, which End Remastered's custom eyes need; a staged world generated all 12. Its two `strongholds:stronghold_equipment*` loot tables use 1.20.3 inline tables that fail to parse on Forge 1.20.1 and are referenced nowhere; `warpledge-gto` overrides them with empty pools to clear the startup errors |
| `sunken-spires-1.0.jar` | Sunken Spires | Data-only ocean pack with 10 structure sets: conduit ruins, ocean forge, spires, sunken city, temple, colosseum, trident shrine, fossils and floating spikes. It uses vanilla blocks and loot and keeps its own 64/16 to 250/30 spacing with overlap checking |
| `structurify-forge-2.0.43+mc1.20.1.jar` | Structurify | Stops structures overlapping, thins common sets and enables the selective flatness check; see [structure-spacing.md](./structure-spacing.md) |
| `yet_another_config_lib_v3-3.6.6+1.20.1-forge.jar` | YACL | Configuration library Structurify requires on the client |

YUNG's Better Witch Huts 3.0.3 is `.jar.disabled`, moved to `overlay.json`'s `removed`
list, so Luki's rebuilt swamp hut generates instead of staying dormant behind YUNG's
mixin that disables vanilla swamp huts. YUNG's witch circles are gone; its stale
`config/betterwitchhuts-forge-1_20.toml` remains. The other YUNG mods stay:
Better Desert Temples and Better Jungle Temples still use the vanilla `desert_pyramid`
and `jungle_temple` chest tables that inject End Remastered's Old and Rogue eyes, and
the rest were already in the pack.

Moog's structure mods were not installed. MVS 5.2.0, MOS 1.2.0, MTR 2.1.0,
MMV 2.3.0 and MNS 3.2.0 require Moog's Structure Lib 4.1.0 or newer, and 4.1.2 still
has the `TagLoaderMixin` that conflicts with GTO's priority 2000 overwrite in gtocore
and gtceu. MVS also adds 116 structure sets, and Moog's Bountiful Structures requires
Biomes O' Plenty, which is disabled. MTR brings its own stronghold and temple sets
with custom loot tables, so it would need an End Remastered check too.

[structures.py](../tools/structures.py) writes `config/structurify.json` with 35
structure sets respaced, 27 structures kept out of overlap prevention, 6 clean
ground checks on Luki's five village structures and pillager outpost only, and
`dungeons_arise:small_blimp` disabled. Overlap
padding is 1 chunk and the `touhou_little_maid_spell` namespace is disabled.
Structurify's flatness check stays off by default; water, swamp, underground, ships,
airships, spires and Sunken Spires' ocean sets stay exempt. The client has 223 enabled
jars and the rebuilt Dev 36 server has 173 jars. The server test,
locate checks and pregen timings are in [structure-spacing.md](./structure-spacing.md)
and [server.md](./server.md).

**Performance follow-up (2026-12-20).** Distant Horizons 3.4.1's
`ChunkUpdateQueueManager` kept unloaded chunks alive after fast exploration: its
`queuedChunkWrapperByChunkPos` cache expired wrappers after 10 seconds, but `cleanUp()`
only ran when both update queues were empty, and the queue thread then waited without a
timeout. GTO's LeakMonitor logged 26,549 retained `LevelChunk`s (10,876/12,288 MB after
GC) in Dev 36 and 50,126 (11,160 MB) in an earlier Dev 36 session on 2026-12-20.
[classpatch.py](../tools/classpatch.py) now replaces `ChunkUpdateQueueManager` from
`tools/classpatch/distanthorizons/` to clean the cache once a second and wake on a
1-second wait. In `GTO-structure-test` on
2026-12-20, a 16x16 chunk `/forceload` load and unload left 196 retained chunks without
the patch (245 `LevelChunk`s against the 49 baseline); with the patch, the loaded count
of 449 fell back to 49 and the wrapper cache emptied within 25 seconds, with no
LeakMonitor warning or Distant Horizons error. The client and server use the patched
jar; see
[distant-horizons-chunk-retention.md](../../distant-horizons-chunk-retention.md) for
porting the fix to other packs. `config/DistantHorizons.toml` was not changed; the
values are in the table below.

**Render-thread terrain-cache fix (2026-12-21).** Maid Storage Manager Extension 1.4.5's
`ExploredTerrainClientCache` saved its explored-terrain cache on the render thread after
1200 dirty ticks. `ExploredTerrainStore.save` copied all chunks into a `TreeMap` and wrote
the whole 77 MB file through an 8 KB buffer, freezing rendering for about 1.3 seconds at
12:23 on 2026-12-21 while JVM GC logged only a 0.153 s concurrent minor collection with
pauses under 0.01 ms. [classpatch.py](../tools/classpatch.py) replaces
`ExploredTerrainStore` from `tools/classpatch/maid_storage_manager_extension/` with a
version that keeps the same cache format, snapshots a `ConcurrentSkipListMap` and writes
it on one background daemon thread. The client uses the patched jar; the server does not
run this client cache, so its jar and archive were left unchanged. Rerun `classpatch.py`
after updating the mod.

## Combat and mob variants (2026-12-20)

Four jars were added to `overlay.json`'s `mods` list and both the client and server:

| Jar | Mod | What it does |
| --- | --- | --- |
| `ApothicCombat-1.20.1-1.1.0.jar` | Apothic Combat | Gives Apotheosis weapons Better Combat categories and attributes |
| `IllagerInvasion-v8.0.7-1.20.1-Forge.jar` | Illager Invasion | New illagers, raids, the imbuing table, platinum trims and five structure sets; its `config/illagerinvasion-server.toml` puts the new illagers except the invoker into raids and shows a boss bar for the invoker |
| `moremobvariantsPE-forge+1.20.1.jar` | More Mob Variants Passive Edition | NBT visual variants for cats, chickens, cows, pigs, sheep and wolves, with hostile variants off; adds no entities and one weight-5 extra wolf spawn modifier in sparse jungle, savanna plateau and wooded badlands |
| `zombie_variants-forge-1.0.3-1.20.1.jar` | Zombie Variants Overhaul | 15 biome zombie variants that replace vanilla zombie spawns through MixinExtras; needs Architectury API, already present |

`gto map --mod` against Dev 36 found one shared mixin target for Apothic Combat
(`LootCategory`, also patched by gtolib), one for Illager Invasion (`FoodData`), none
for More Mob Variants and two for Zombie Variants Overhaul (`Monster`, `ServerPlayer`),
with no ModLauncher services. [gregify.py](../tools/gregify.py) writes the imbuing
table's 2 copper plate and 2 LV circuit recipe for Illager Invasion, and merges
Dreamwoods' biome ids into Zombie Variants' biome tags (frozen, desert, badlands,
savanna, jungle, swamp) and into Illager Invasion's `illager_fort`, `illusioner_tower`
and `sorcerer_hut` structure tags; `firecaller_hut` and `labyrinth` already use tags
Dreamwoods extends. [structures.py](../tools/structures.py) writes 35 structure
sets respaced: `sorcerer_hut` goes from 18/14 to 44/34 on the under-30 tier, while the
other four Illager sets keep 42 to 48 spacing.

Staging trial on `GregTech.Odyssey-0.6.0-dev36-staging`, 2026-12-20: new Hard world
`PvE Test` with cheats on loaded 243 mods. EMI found the imbuing table recipe with no
empty slots; `/locate` found `firecaller_hut`, `labyrinth`, `illusioner_tower` and
`illager_fort`; summoned `zombie_variants:desert_zombie`, `illagerinvasion:invoker` and
`illagerinvasion:sorcerer` entities worked; `/execute if biome` passed for
`#zombie_variants:spawns_desert_zombie` in a `dreamwoods:arid_plains` patch and for
`#illagerinvasion:has_structure/sorcerer_hut` and `illusioner_tower` in
`dreamwoods:grim_woods`. Save and relaunch loaded the world again. No errors named the
four mods; Zombie Variants logs repeated Architectury "Registry entry listened ... was
not realized" warnings at startup.

## Dev 33 remake (2026-11-20)

`GregTech.Odyssey-0.6.0-dev33` (Forge 47.4.29, 148 CurseForge files) was rebuilt by
hand in Prism instead of carried from dev27: the Integrated structures and everything
they needed, most of the combat and exploration structure mods, and the worldgen
speed-ups are out. It starts a new world. dev27's own copy is kept as
`GregTech.Odyssey-0.6.0-dev27-old`.

**The pack itself changed:** dev33 drops Oh The Biomes We've Gone, TerraBlender, Oh The
Trees You'll Grow, CorgiLib, GuideMe and CreativeCore, ships Terralith and Botania GTO
Edition, and disables Terralith's cheap redstone recipes itself (in its own Open Loader
pack). Effortless Building and MoreMoreLang are off by hand (`removed` in
[overlay.json](../tools/overlay.json)); AdvancementNoMore is back on, since Born in Chaos
was the mod that needed it off.

**Removed:**

| Group | Mods |
| --- | --- |
| Integrated structures and their libraries | Integrated API, Integrated Patches, IDAS, Integrated Dungeons Arise, Integrated Seven Seas, Integrated Villages, Integrated Cataclysm, Integrated Simply Swords, Integrated Mowzie's Mobs, Integrated BOMD, Create, Moonlight, Supplementaries, Amendments, quarkblocks, Reliable Recipes, Reliable Remover, Structurify |
| Combat and exploration | L_Ender's Cataclysm, Lionfish API, Cataclysm & BetterCombat compat, Mowzie's Mobs, Mowzie's Cataclysm, Bosses of Mass Destruction, Cerbon's API, Legendary Monsters, Moog's End Structures and Structure Lib, Illager Invasion, Apothic Combat, In Control, Alex's Mobs Continued, CodxLib, Alex's Mobs Continued Delight, Domestication Innovation, Citadel, Born in Chaos, Born In Configuration |
| Worldgen | Tectonic, Lithostitched, FastChunkGen |
| Maid add-ons | RPG Task, Attribute Display, Touhou Maid: Affection |
| Other | Particular Reforged, YACL |

**Added:**

| Jar | Mod | What it does |
| --- | --- | --- |
| `YungsBetterCaves-1.20.1-Forge-2.0.7.jar` | YUNG's Better Caves | Reworked cave carvers; GT's ore veins are placed separately |
| `YungsBetterEndIsland-1.20-Forge-2.0.6.jar` | YUNG's Better End Island | Reworked main End island and dragon fight |
| `YungsBridges-1.20-Forge-4.0.3.jar` | YUNG's Bridges | Bridges across rivers |
| `dungeons_enhanced-1.20.1-5.4.3.jar` | Dungeons Enhanced | Overworld structures, with its own spacing config |
| `structure_gel-1.20.1-2.16.2.jar` | Structure Gel API | Library Dungeons Enhanced requires |
| `PlayerRevive_FORGE_v2.0.31_mc1.20.1.jar` | PlayerRevive | Bleeding out instead of dying, so a maid or player can revive you; Maid Useful Task's revive task uses it |
| `CreativeCore_FORGE_v2.12.42_mc1.20.1.jar` | CreativeCore | Library for PlayerRevive and AmbientSounds; the pack shipped it until dev33 |
| `sophisticatedbuilding-forge-1.20.1-5.1.2.jar` | Sophisticated Building | Mirror, array and shape placement, in place of Effortless Building |
| `EffortlessBuilding-PlacementFix-1.0.jar` | Effortless Building - Placement Fix | Places at the crosshair with Shoulder Surfing's offset camera |
| `trashslotblacklist-forge-1.20.1-1.1.0.jar` | TrashSlot Blacklist | Items TrashSlot won't delete |
| `AmbientSounds_FORGE_v6.3.11_mc1.20.1.jar` | AmbientSounds | Biome and weather ambience; client only |
| `Drip Sounds-0.6.3+1.20.1-Forge.jar` | Drip Sounds | Water and lava drip sounds; client only |
| `cavedust-2.0.4-1.20.1-forge.jar` | Cave Dust | Dust particles underground; client only |
| `fusion-1.3.16-forge-mc1.20.1.jar` | Fusion | Connected textures for resource packs |
| `PresenceFootsteps-1.20.1-1.9.1-beta.1.jar` | Presence Footsteps | Replaces the 1.0.0 Forge port; client only |

**Maid add-ons**, picked to cover different jobs without overlapping (checked against
every 1.20.1 Forge add-on on Modrinth, 2026-11-20):

| Jar | Mod | What it does |
| --- | --- | --- |
| `1.20.1-maid_storage_manager_extension-1.4.5.jar` | Maid Storage Manager Extension | A maid logistics network: warehouse, courier and driver maids, cross-area delivery and player pickup |
| `tlm_maid_manager-1.0.3-beta2-forge1.20.1.jar` | Maid Manager | Tablet and work block to manage, summon and dispatch maids anywhere, other dimensions included |
| `maid-always-follow-1.20.1-1.0.2.jar` | Maid Always Follow | Chunk-loads owned maids and recalls following maids across distance and dimensions |
| `Touhou-Little-maid-senju1.4.0-1.20.1Forge.jar` | Senju | Several tasks per maid, switching to combat when enemies are near |
| `maidbuilder-release_1.2.0_forge1.20.1.jar` | Maid Builder | Maids build from `.litematic` blueprints |
| `Touhou-Little-Maid-Sophisticated-1.3.0.jar` | Maid Sophisticated | Maids wear Sophisticated Backpacks |
| `tlmforae-1.2.jar` | TLM for AE2 | An AE2 autocraft task that keeps an item above a stock limit; the pack's ME Requester does the same from a block |
| `maid_odyssey-1.0.8+mc1.20.1.jar` | Maid Odyssey | Cleans muffler hatch ash, repairs maintenance hatches and runs a combined factory housekeeping task |

**GTOMaid 0.1.1** (`gtomaid-0.1.1.jar`, [GitHub](https://github.com/krau/gtomaid)) was
added to Dev 34 on 2026-12-17. It adds the Time Twist task (maids use GTO's Time Twister
on working GT machines in their work area), lets maids spend Botania mana for tool
durability and attack Botania and ExtraBotany Gaia guardians, and makes a maid holding a
mana item immune to magic and player damage. Its release targets GTO 0.5.5beta and Forge
47.4.10; on Dev 34 both Botania mixins apply and `gtomaid:time_twist` appears in the maid
task list (staging trial, 2026-12-17). Cold-start and task registration passed; live
machine acceleration was not tested. Its defaults (`config/gtomaid.toml`,
`config/gtomaid-mixin.properties`) keep all features on, and `gto carry` copies both.

**Maid Odyssey 1.0.8** (`maid_odyssey-1.0.8+mc1.20.1.jar`,
[GitHub](https://github.com/zack-zzq/maid-odyssey)) was added to Dev 34 on 2026-12-17.
It adds Muffler Cleaning, Hatch Maintenance and Factory Housekeeping tasks for GTO
machines, and keeps maids away from muffler exhaust and hot machines. Maintenance uses
the maid's tools and damages them by 1 per problem; if a tool is missing, she can consume
one `gtceu:duct_tape` to patch all problems and reset the timer. It adds no recipes or
items and has no mixins; it requires Touhou Little Maid 1.4+. Staging world
`New Worldfgdhd` loaded with it and logged no mixin or startup errors. Its defaults
(`config/maid_odyssey-common.toml`) keep chat reports on, search radius 24, duct tape
and timer reset on; `gto carry` copies it.

**Maid Spell is on 1.8.2** (`touhou_little_maid_spell-1.8.2-forge+mc1.20.1-all.jar`,
Modrinth). The 1.9.3.2 bootstrap jar picked for the remake has a ModLauncher service,
which `gto_native` refuses ([below](#maid-addons-and-youkais-homecoming-2026-11-12)), and
1.8.0.1 is too old for Maid Storage Manager Extension, which requires 1.8.2 to below
1.10 (the game stopped at the mod loading screen, 2026-11-20). Both are left as
`.jar.disabled`; don't let Prism's update put 1.9 back.

**Maid configs for GT-size bases** (multiblocks put storage and work far apart):

| File | Setting | Why |
| --- | --- | --- |
| `touhou_little_maid-common.toml` | `MaidWorkRange` 64 (its max; was 32), `MaidNonHomeRange` 32 (max; was 16) | A farming maid scans every block in range, so give farm maids their own home point next to the field |
| `maid_storage_manager-common.toml` | `fast_path_schedule` true, `try_go_center_when_fail_pathfinding` true, Create compat off; speeds stay 1.0, solver `DFS_THREADED`, `max_layer_limit` 10000 | Faster pathing across big floors; a maid stuck behind a multiblock walks back to the work center instead of giving up |
| `defaultconfigs/maid_always_follow-server.toml` | `keepLoadedWhenOwnerOffline` false, `teleportDistance` 48, `checkIntervalTicks` 40 | It force-loads every owned maid's chunk; on the laptop server that ticked them all while you were offline. 48 blocks stops following maids blinking across a base you walk through |

After the first launch (2026-11-20), from the configs the new add-ons wrote:

| File | Setting | Why |
| --- | --- | --- |
| `tlm_maid_manager-common.toml` | `crossDimension` true, `maxRegisteredMaids` 64 (was 16), `listShowDimension` true | GTO spreads a base over planets and orbits; summon maids from any of them |
| `tlm_senju/task_filter.json` | `forge:ores` and `minecraft:logs` added beside its `c:` tags | On Forge 1.20.1 vanilla and GT ores are tagged `forge:ores`, logs `minecraft:logs`; the `c:` tags alone matched nothing |
| `defaultconfigs/maidbuilder-server.toml` | `maxScanPerSearch` 2048 (was 512), `ownerRangeWithoutHome` 32, `materialSourceRange` 128 (was 48), `maxScaffoldHeight` 96 (was 32) | Multiblock blueprints are large and tall, and the material chests sit far from the build site |

**Key bind search** (Controlling's search box) showed an empty list for any search
since dev27. The pack's Just Enough Characters 4.6.12 rewrites Searchables'
`StringUtils.containsIgnoreCase` into its own pinyin match, which is case-sensitive, so
no key name matched. JECh reads its targets only from `targets.json` inside its jar,
so [mixinpatch.py](../tools/mixinpatch.py) drops that one target (2026-11-20); pinyin
search in JEI and EMI is unchanged. Rerun it after each new pack build.

**First-launch log** (`gto check --against` dev27, 2026-11-20): EMI reloaded in 7.9 s.
The new signatures are harmless: hanging entities and sculk sensors from structure
templates, Terralith's thermal dripstone placing into a neighbour chunk, Maid Storage
Manager's Create tag, Curios' `feet` and `spellbook` slots that no mod registers, and
Distant Horizons' own `mapTest = "{}"` test value. Maidsoul Kitchen's Youkai kettle
mixin fails as before (its kettle task is off). The crash report was the Maid Spell
version stop.

**GTNH-style client QoL.** GTO already has multiblock auto-build, travel anchors and
staff, wireless energy, item magnets, GT ore veins on Xaero's map, the Ender Fluid Link
cover and quest-guided OPAC chunk loading, so only these were added, all client only:

| Jar | Mod | What it does |
| --- | --- | --- |
| `moreoverlays-1.22.7-mc1.20.2.jar` | More Overlays Updated | Light level and chunk border overlays (NEI's F7 and F9); copied back from dev27 |
| `ok_zoomer-forge-5.4.0-beta.9.jar` | Ok Zoomer | Scroll-adjustable zoom on C, like GTNH's; Modern UI's simpler zoom (Z) is unbound in `options.txt` |
| `entityculling-forge-1.12.3-mc1.20.1.jar` | Entity Culling | Skips rendering entities and block entities behind walls. Embeddium only culls outside the view frustum, and no GTO jar culls |
| `durabilitytooltip-1.2.0-forge-mc1.20.jar` | Durability Tooltip | Durability numbers in tooltips |
| `supermartijn642configlib-1.1.8-forge-mc1.20.jar` | SuperMartijn642's Config Lib | Library Durability Tooltip requires |
| `Highlighter-1.20.1-forge-1.1.9.jar` | Highlighter | Marks newly picked-up items in inventories |
| `Iceberg-1.20.1-forge-1.1.25.jar` | Iceberg | Library Highlighter requires |

`gto map --mod` found only class-level overlaps with GTO for all of them (2026-11-20).
Watch Entity Culling with GT's large multiblock renderers; one that pops out at the
edge of view goes in its `blockEntityWhitelist`.

## Before the staging setup

| Jar | Mod | What it does |
| --- | --- | --- |
| `DistantHorizons-3.3.3-1.20.1-fabric-forge.jar` | Distant Horizons | Renders simplified terrain past the normal view distance |
| `KeepStepping-Forge-1.20.1-1.0.0.jar` | Keep Stepping | Toggles smooth step-up, auto jump, or neither |
| `Resourcify (1.20.1-forge)-1.8.7.jar` | Resourcify | In-game browser for resource packs, data packs and shaders |
| `touhoulittlemaid-1.5.3-forge+mc1.20.1.jar` | Touhou Little Maid | Maid companions |
| `ysm-2.6.5-forge+mc1.20.1-release.jar` | Yes Steve Model | Replaces the player model (GeckoLib based) |
| `BetterControls-Forge-1.20+v1.3.0.jar` | Better Controls | New ways to control sprinting, sneaking and flying |
| `ShoulderSurfing-Forge-1.20.1-5.3.1.jar` | Shoulder Surfing Reloaded | Configurable third-person camera |
| `moreoverlays-1.22.7-mc1.20.2.jar` | More Overlays Updated | Light level and chunk border overlays, and a JEI item search highlight |
| `chromapatch-1.0.3-forge1201-1.20.1.jar` | Chroma Patch | Builds the coloured-light Eclipse edit from the Eclipse zip in `shaderpacks/` ([shaders.md](./shaders.md)) |

Better Controls (2026-11-08), Shoulder Surfing Reloaded (2026-11-10), More Overlays
Updated (2026-11-11) and Chroma Patch (2026-11-15) were added without a staging trial.
All four are client-only, so `gto server` leaves them out.

Distant Horizons, Touhou Little Maid and Yes Steve Model were also in the 0.5.6
instance at the same versions. dev27 ships Embeddium, Oculus and Xaero's maps itself.

## From Cosmic Frontiers (2026-11-07)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): YACL, then back
on 2026-12-20 for Structurify. Presence Footsteps is now the 1.9.1 build from
CurseForge.

Passed a staging trial in a new world on 2026-11-07, then copied to main. The Diagonal
mods from the same batch crashed on tag reload and were dropped
([candidates.md](./candidates.md#skip)).

| Jar | Mod | What it does |
| --- | --- | --- |
| `Presence Footsteps [FORGE] 1.0.0.jar` | Presence Footsteps | Footstep sounds by surface (Forge port) |
| `sound-physics-remastered-forge-1.20.1-1.5.1.jar` | Sound Physics Remastered | Sound attenuation, reverb and absorption through blocks |
| `coolrain-1.20.1-Forge-1.0.3.jar` | Cool Rain Reforged | Rain visuals |
| `entity_model_features-3.3.12-1.20.1-forge.jar` | Entity Model Features | Custom entity model (CEM) resource pack support |
| `entity_texture_features-7.2.7-1.20.1-forge.jar` | Entity Texture Features | Resource-pack entity texture features; EMF needs it |
| `smoothswapping-0.9.3.2-1.20.1-forge.jar` | Smooth Swapping | Animates items moving in inventories |
| `better_climbing-forge-3.jar` | Better Climbing | Climbing improvements |
| `trashslot-forge-1.20.1-15.1.5.jar` | TrashSlot | Trash slot in the inventory screen |
| `creeperoverhaul-3.0.2-forge.jar` | Creeper Overhaul | Biome-specific creepers |
| `endermanoverhaul-forge-1.20.1-1.0.4.jar` | Enderman Overhaul | Biome-specific endermen |
| `fzzy_config-0.7.7+1.20.1+forge.jar` | Fzzy Config | Library; Simply Swords needs it |
| `yet_another_config_lib_v3-3.6.6+1.20.1-forge.jar` | YACL | Library added for Sounds and MRU, which called it without declaring it; back on 2026-12-20 for Structurify |

Kotlin for Forge, which Fzzy Config needs, already ships in dev27. Sounds, MRU,
Particular and Particle Core were removed on 2026-11-08
([candidates.md](./candidates.md#skip)).

Ziplines: Rezipped! 1.3.0 and Reconnectible Chains 2.2.5 were removed on 2026-11-15:
Zipline's Connectible Chains compat crashed the client with a
`ConcurrentModificationException` while ziplining (2026-11-11).

**Configs:** EMF, ETF and Presence Footsteps crashed a dedicated server in Cosmic
Frontiers, so they're in `overlay.json`'s `clientOnly` list ([server.md](./server.md)).

The Eclipse pack is `Eclipse-Shader Warpledge Edit.zip` in `shaderpacks/`, the Eclipse
GTNH patch 1.2.0 build copied over on 2026-12-19 with GTO's own `.zip.txt` settings and
the generated LabPBR specular and PBR resource packs ([shaders.md](./shaders.md)).

## Storage and weapons (2026-11-07)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): Illager Invasion.

Passed a staging trial on 2026-11-07, then copied to main.

| Jar | Mod | What it does |
| --- | --- | --- |
| `toms_storage-1.20-1.7.1.jar` | Tom's Simple Storage | Cables, connectors and a search terminal over ordinary inventories, before AE2 |
| `Toms-Performant-Storage-forge-0.1.0+1.20.1.jar` | Tom's Performant Storage | Rebuilds the terminal's item list at most once a second, and only when the contents changed. CurseForge only, installed through Prism. Its `mods.toml` makes FTB Teams mandatory, which dev27 ships |
| `simplyswords-forge-neoforge-1.70.2-1.20.1.jar` | Simply Swords | Weapon types in iron, gold, diamond, netherite and runic, plus loot-only uniques |
| `SimplyTooltips-forge-0.1.5-1.20.1.jar` | Simply Tooltips | Library Simply Swords requires |
| `IllagerInvasion-v8.0.7-1.20.1-Forge.jar` | Illager Invasion | New illagers and the imbuing table |

Simply Swords Overhaul was dropped: it only works with Simply Swords 1.56.0
([candidates.md](./candidates.md#skip)).

### Recipe overrides

Since 2026-11-20 only Tom's, Simply Swords and Terralith get overrides; the Illager
Invasion, Cataclysm and Integrated Simply Swords rows are kept for history, and
gregify.py skips a mod whose jar is missing. dev33 also switches Terralith's five
recipes off in its own Open Loader pack.

The [warpledge-gto datapack](../datapack/warpledge-gto/) replaces these recipes;
[updating.md](./updating.md#recipe-overrides) has how it's built and installed.

| Mod | Recipes | Change |
| --- | --- | --- |
| Tom's Simple Storage | 16 | Steam/ULV tier: wrought iron plates and rods replace planks, trapdoors and sticks; bronze plates go in the connectors and the wireless terminal; vacuum tubes replace diamonds and glowstone. The 3 recipes with none of those stay |
| Tom's Simple Storage | 1 | The advanced wireless terminal is an LV crafting recipe instead of a netherite upgrade: 2 LV emitters, an LV circuit, 4 steel plates, an LV sensor and the wireless terminal |
| Simply Swords | 46 | Iron, gold and diamond weapons and sword-on-a-stick: ingots and diamonds become GT plates of the same material, sticks become iron rods. Netherite, runic and the uniques (loot only) stay |
| Illager Invasion | 1 | The imbuing table's 4 copper blocks become 2 copper plates and 2 LV circuits |
| L_Ender's Cataclysm | 11 | Iron, gold and diamond become GT plates in the 5 boss eyes, Belt of Beginner and Netherite Effigy that use them, and in 6 recipes [Integrated Cataclysm](#integrated-structures-2026-11-12) replaces with Create ones (written even where nothing swaps, to put Cataclysm's crafting recipe back). Boss-drop gear stays |
| Integrated Simply Swords | 15 | Its silver weapons, the only ones whose recipes load without Ice and Fire, Oreganized or Caverns and Chasms: GT silver plates and iron rods replace silver ingots and sticks |
| Terralith | 5 | Its cheap piston, dispenser, observer, dropper and lever recipes from any stone are switched off, since GT replaces those vanilla recipes |

**Tom's ranges** are per world in `serverconfig/toms_storage-server.toml`; the
instance's `defaultconfigs/` copy sets them for new worlds:

| Setting | Default | Set | Note |
| --- | --- | --- | --- |
| `wirelessReach` | 16 | 64 | The config's maximum; a higher value is reset to 16 |
| `advWirelessRange` | 64 | 512 | The config's maximum |
| `wirelessTermBeaconLvl` | 1 | 0 | Infinite range for the advanced terminal with any beacon block near the storage terminal |

## Worldgen and combat (2026-11-08)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): Tectonic,
Lithostitched and Apothic Combat. dev33 ships Terralith itself.

Passed a staging trial on 2026-11-08, then copied to main. **Worldgen changes need a
new world.** Alex's Mobs (EMI's reload failed; back on 2026-11-12 as
[Continued](#alexs-mobs-continued-2026-11-12)), Celestisynth, YUNG's Cave Biomes and the
other dropped mods are in [candidates.md](./candidates.md#skip). Tectonic and
Lithostitched were removed on 2026-11-08 for slow generation, then added back the same
day once FastChunkGen made it fast enough. Tectonic's mod jar has Terralith support
built in, so the separate Terratonic datapack isn't needed. Lithostitched isn't declared
on Modrinth, so Prism doesn't download it; Tectonic's `mods.toml` requires 1.4.11 or newer.

| Jar | Mod | What it does |
| --- | --- | --- |
| `Terralith_1.20.x_v2.5.4.jar` | Terralith | Replaces vanilla's overworld biomes with about 100 of its own. Can't be removed from a world later |
| `tectonic-3.0.17-forge-1.20.1.jar` | Tectonic | Reshapes overworld terrain: continents, mountain ranges, rivers |
| `lithostitched-forge-1.20.1-1.4.12.jar` | Lithostitched | Worldgen library Tectonic requires |
| `YungsApi-1.20-Forge-4.0.6.jar` | YUNG's API | Library for the YUNG's mods |
| `YungsBetterDesertTemples-1.20-Forge-3.0.3.jar` | YUNG's Better Desert Temples | Reworked desert temples |
| `YungsBetterDungeons-1.20-Forge-4.0.4.jar` | YUNG's Better Dungeons | Reworked and new dungeons |
| `YungsBetterJungleTemples-1.20-Forge-2.0.5.jar` | YUNG's Better Jungle Temples | Reworked jungle temples |
| `YungsBetterMineshafts-1.20-Forge-4.0.4.jar` | YUNG's Better Mineshafts | Reworked mineshafts |
| `YungsBetterNetherFortresses-1.20-Forge-2.0.6.jar` | YUNG's Better Nether Fortresses | Reworked Nether fortresses |
| `YungsBetterOceanMonuments-1.20-Forge-3.0.4.jar` | YUNG's Better Ocean Monuments | Reworked ocean monuments |
| `YungsBetterWitchHuts-1.20-Forge-3.0.3.jar` | YUNG's Better Witch Huts | Reworked witch huts |
| `bettercombat-forge-1.9.0+1.20.1.jar` | Better Combat | Melee combat system from Minecraft Dungeons: per-weapon swing animations and combos |
| `player-animation-lib-forge-1.0.2-rc1+1.20.jar` | playerAnimator | Animation library Better Combat requires |
| `ApothicCombat-1.20.1-1.1.0.jar` | Apothic Combat | Compatibility between Apotheosis (in dev27) and Better Combat |

All of these are carried by `gto carry`, along with these configs:

| File | Setting | Why |
| --- | --- | --- |
| `config/tectonic.json` | Tectonic 3.0.17's defaults in dev27; not carried after Tectonic was removed (2026-12-17) | The Cosmic Frontiers-style tweaks first used here (`ultrasmooth`, height -128 to 544, fewer oceans, no islands) were dropped; terrain stays at vanilla height, so GT's ore layers sit where the pack expects |
| `config/terrablender.toml` | `overworld_region_size` 3, unused while TerraBlender is disabled | Left from the BWG test; TerraBlender 3.0.1.11 is disabled with BWG on 2026-12-20 |
| `config/biomeswevegone/world_generation.json` | Not carried after BWG was disabled (2026-12-20) | The 1.8.3 default had 53 of 54 biomes on (`eroded_borealis` off) and region weights 8; the mod is disabled after structure breakage |
| `config/bettermineshafts-forge-1_20.toml` | `Enable Ore Deposits` false | Its deposits are vanilla ores outside GT's veins |
| `config/DistantHorizons.toml` | Desktop client: `numberOfThreads` 12, `threadRunTimeRatio` `"1.0"`, `chunkGeneratorMode` `FEATURES`, `generatorPlan` `CHUNKS_ONLY`, `limitIfServerUnhealthy` true, `pauseIfMovingQuickly` true, `playerBandwidthLimit` 500, `enableAdaptiveTransferSpeed` false, `lodChunkRenderDistanceRadius` 256, `verticalQuality` and `horizontalQuality` `HIGH`, `enableCaveCulling` false. Server copy: `numberOfThreads` 14, `threadRunTimeRatio` `"1.0"`, `chunkGeneratorMode` `FEATURES`, `generatorPlan` `CHUNKS_ONLY`, `limitIfServerUnhealthy` false, `pauseIfMovingQuickly` false, `playerBandwidthLimit` 0, `enableAdaptiveTransferSpeed` true, `verticalQuality` and `horizontalQuality` `MEDIUM`, `enableCaveCulling` true (2026-12-23) | `FEATURES` does not save real chunks during DH pregen; the earlier `INTERNAL_SERVER` mode saved structure starts and pieces without their template mobs, leaving pillager windmills and illusioner towers empty ([server.md](./server.md#distant-horizons)). `CHUNKS_ONLY` skips the rough surface pass for more accurate LODs at a slower rate, and DH LODs omit structures. The server copy uses `MEDIUM` quality with cave culling; the client keeps `HIGH` and cave culling off. `gto server` copies the client's file, so the server values above are reapplied after each build; `limitIfServerUnhealthy = false` lets pregen use the full CPU and can let ticks lag while playing. [server.md](./server.md#pregeneration-speed-2026-12-20) has the old-mode pregen timings. |

## FastChunkGen (2026-11-08)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): FastChunkGen.

**Re-added on Dev 34 (2026-12-19).** FastChunkGen 0.51 (`fastchunkgen-0.51-all.jar`
from [Linggango/FastChunkGen](https://github.com/Linggango/FastChunkGen)) is back in
`overlay.json`'s `mods` list and runs on the Dev 36 server. Its
`config/fastchunkgen.toml` leaves every key at `"default"`; the 0.43 overrides below
are history. With 12 GB heap and 16 CPUs, startup logs `Default worker threads: 14
(cpu bound: 14, heap bound: 20, 16 cpus, 12288 MiB heap)` and disables its
`gcFreeChunkSerializer` and `uncapvd` mixins itself. On the 2026-12-20 Dev 36 pregen
benchmark, disabling it took radius 48 from 47.8 s to 459.6 s;
[server.md](./server.md#pregeneration-speed-2026-12-20) has the other variants.

An unofficial Forge 1.20.1 port of C2ME: threaded world generation, async chunk IO and
threaded lighting. No GTO or GregTech test has been published, and a threading bug can
write broken chunks without crashing; after a throwaway singleplayer trial it goes to
the laptop server, where `gto server` copies it since it's in `overlay.json` and not in
`clientOnly`. Watch new terrain there for cut-off or missing chunks.

| Jar | Source |
| --- | --- |
| `fastchunkgen-0.43-all.jar` | Built from [shuttheirprayer/FastChunkGen](https://github.com/shuttheirprayer/FastChunkGen) at `18bbfe4`; no published releases. 0.40, from another download, came out the same day |

Built with JDK 17 (Gradle 8.8 can't run on Java 25, so `JAVA_HOME` has to point at it):

```bash
nix-shell -p jdk17 --run 'export JAVA_HOME=$(dirname $(dirname $(readlink -f $(command -v java)))); sh ./gradlew build --no-daemon'
```

Use `build/libs/fastchunkgen-<version>-all.jar`, which bundles its libraries. It accepts
any Forge 47, though it's built against 47.4.22. Its settings go in
`config/fastchunkgen.toml`, which `gto carry` copies.

With 0.43 defaults, creating a world crashed (2026-11-08): its `reduceAllocations`
mixin `NbtOps$NbtRecordBuilderASM` couldn't inject into `NbtOps$NbtRecordBuilder.build`,
which dev27's LeanObject (`leanobject`) had already rewritten. `reduceAllocations` was
set to false, which only drops that module. `disableLoggingShutdownHook` was false too
(2026-11-15), since its forced exit hung the dedicated server ([server.md](./server.md)).

With that, a new singleplayer world on the desktop ran DH generation at 68 chunks/s
(2026-11-08), against about 8 on the laptop server without it. With Tectonic added back
it ran at 32 chunks/s, far above Tectonic's earlier trial without FastChunkGen.

On the laptop server, with Tectonic, a new world's DH pregen (radius 256, 14 DH threads)
ran at 42 chunks/s with every CPU thread busy (2026-11-08). No broken chunks were seen
flying over the new terrain that day.

At startup FastChunkGen 0.43 warned `Could not disable ModernFix
mixin.perf.release_protochunks` with a `NullPointerException` (`"option" is null`). It
tried to switch off that ModernFix option, which frees a chunk's in-progress copy early
and could clash with threaded generation, but dev27's ModernFix 5.26.2 had no such
option: the jar has no mixin by that name and `config/modernfix-mixins.properties`
doesn't list it. Dev 36's 0.51 startup log has no such warning, and its
`overrideModernFixWorldGenAllocations` stays at `"default"`; check again if ModernFix is
updated. That option covers the ModernFix worldgen mixin that exists
(`perf.worldgen_allocation`).

## Integrated structures (2026-11-12)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): every jar in this
section, Create, Supplementaries and their libraries. libgate.py, quarkblocks and the
Reliable rules are dev27-only.

Passed a staging trial one layer at a time on 2026-11-11 and 2026-11-12 (each layer a new
world, EMI search, `gto check`), then copied to main. **The structures only generate in
new chunks.** [candidates.md](./candidates.md#integrated-mods) has what failed on the
way: Quark breaks EMI, and Integrated Dungeons Arise overlaps When Dungeons Arise.

| Jar | Mod | What it does |
| --- | --- | --- |
| `integrated_api-forge-1.20.1-1.9.2.jar` | Integrated API | Structure library the others run on |
| `integrated_patches v1.2.0-1.20.1.jar` | Integrated Patches | Fixes for the Integrated mods |
| `idas_forge-1.13.0+1.20.1.jar` | Integrated Dungeons and Structures | 95 structures: dungeons, towers, ruins, camps |
| `IDA_v2.1.3-1.20.1.jar` | Integrated Dungeons Arise | Rebuilds dev27's When Dungeons Arise structures with Create and Quark blocks |
| `ISS-1.20.1.jar` | Integrated Seven Seas | Ships, in the style of WDA: Seven Seas (not needed) |
| `integrated_villages-1.3.2+1.20.1-forge.jar` | Integrated Villages | 11 village types |
| `create-1.20.1-6.0.8.jar` | Create | Block library: its decor stays, its machines are banned |
| `supplementaries-1.20-3.1.44-forge.jar` | Supplementaries | Block library; nothing banned |
| `amendments-1.20-2.2.6.jar` | Amendments | Supplementaries' companion, needed by Integrated Dungeons Arise |
| `moonlight-1.20-2.16.39-forge.jar` | Moonlight Lib | Library Supplementaries and Amendments require |
| `reliable_remover-3.9.0+1.20.1-forge.jar` | Reliable Remover | Bans items by JSON: hidden in EMI, recipes, tags, loot, drops and trades stripped |
| `reliable_recipes-3.9.0+1.20.1-forge.jar` | Reliable Recipes | Removes recipes by JSON; Reliable Remover requires it |
| `quarkblocks-1.0.0.jar` | Quark Blocks | The 514 Quark blocks the structures use, built here ([tools/quarkblocks](../tools/quarkblocks/README.md)) |
| `integrated_cataclysm_forge-1.0.5+1.20.1.jar` | Integrated Cataclysm | Rebuilds Cataclysm's boss arenas with Create, Quark and Supplementaries blocks, with other mods' loot in their chests (added 2026-11-12) |
| `L_Enders_Cataclysm-3.31.jar` | L_Ender's Cataclysm | Bosses, their arenas and boss-drop gear |
| `lionfishapi-3.0.jar` | Lionfish API | Library Cataclysm requires |
| `integrated_simply_swords-forge-1.3.1+1.20.1.jar` | Integrated Simply Swords | Simply Swords weapons for other mods' materials; only the silver ones are craftable here. Back on 2026-11-15 |
| `IMM v1.3.2-1.20.1.jar` | Integrated Mowzie's Mobs | Rebuilds Mowzie's Monastery, Umvunthana Grove, Frostmaw and Wroughtnaut structures (added 2026-11-12) |
| `mowziesmobs-1.8.2.jar` | Mowzie's Mobs | Bosses and mobs; its gear needs their drops, so nothing is gregified |
| `mowzies_cataclysm-1.2.1.jar` | Mowzie's Cataclysm | Cataclysm-style locator eyes (Ender Eye recipes) for Mowzie's boss structures |
| `IBOMD v1.0.0-1.20.1.jar` | Integrated Bosses of Mass Destruction | Rebuilds BOMD's Lich Tower, Obsidilith and Gauntlet arenas (added 2026-11-12) |
| `BOMD-Forge-1.20.1-1.1.2.jar` | Bosses of Mass Destruction | Four bosses; its recipes need their drops or netherite scrap, so nothing is gregified |
| `CerbonsAPI-Forge-1.20.1-1.1.0.jar` | Cerbon's API | Library BOMD requires |
| `legendarymonsters-2.2.4 MC 1.20.1.jar` | Legendary Monsters | Bosses and their structures (added 2026-11-12); gear needs their drops, so nothing is gregified |

Critters and Companions 2.7.1 and More Mob Variants 1.3.0.1 were removed on 2026-11-15
to trim the mob mods.

**Integrated Cataclysm** reskins Cataclysm at the same 147 data paths, so the pack carries
all its data, as with Integrated Dungeons Arise. Its recipes stay out: it turns 6 of
Cataclysm's (Mechanical Fusion Anvil, Mech Eye, the Incinerator, Meat Shredder, Laser
Gatling, Wither Assault Shoulder Weapon) into Create recipes the bans below remove, and
[gregify.py](../tools/gregify.py) writes Cataclysm's own at those paths instead.

**Integrated Mowzie's Mobs** and **Integrated BOMD** do the same to their base mods, and
have no recipes.

**Quark isn't installed.** IDAS, Integrated Dungeons Arise, Seven Seas, Integrated
Cataclysm, Integrated Mowzie's Mobs and Integrated BOMD require it in
`mods.toml`; [libgate.py](../tools/libgate.py) patches that to optional in the jars
themselves, so a fresh download needs `libgate.py` rerun before it loads. It also
writes the `warpledge-gto-integrated` Open Loader pack (gitignored): their 812 templates
and 161 data files that name Quark, renamed to `quarkblocks:`, plus all of Integrated
Dungeons Arise's, Integrated Cataclysm's, Integrated Mowzie's Mobs' and Integrated
BOMD's other data. Since 2026-11-13 Quark's blocks, block entities, items and mobs keep
Quark's ids under `quarkblocks:` (see [quarkblocks](../tools/quarkblocks/README.md)), so
chests' loot, crates' contents, glass item frames, wraiths, forgotten and the rest load
as placed; only Quark entities quarkblocks lacks are dropped.
The same pack holds the village tag fix: Integrated Villages 1.3.2 names a
`swamp_village` it doesn't ship, which fails the whole `#minecraft:village` tag, so
every entry is made optional.

**Create** is gated by `libgate.py` too, through Reliable Remover and Recipes
(`reliable/` in the repo, installed into `config/` by `gto datapack`):

| Rule | What |
| --- | --- |
| Banned | 206 items: kinetics, logistics, processing machines, contraptions, trains, tools (wrench and goggles included) and machine parts. Structures still place them, but breaking one drops nothing |
| Kept | 479 items: cut and polished stone, windows, seats, sails, ladders, bars, doors, casings, copycats, zinc and brass materials, food |
| No right-click | The 21 processing machines (millstone, crushing wheels, press, mixer, basin, blaze burner, deployer, fan, spout, drain, mechanical crafter, arm, drill, saw, harvester, plough, roller, schematic machines). Cranks, levers, valves and contraption controls work, so the structures' doors and contraptions do |
| Recipes | Every Create machine recipe type removed (crushing, milling, mixing, pressing, washing and the rest), plus 3 crafting recipes for other mods' items |
| Worldgen | Zinc ore and Create's stone layers off (`forge:none` biome modifiers in the warpledge-gto datapack) |

Supplementaries needed no rules: none of its recipes turns vanilla ingredients into
vanilla items. Integrated Stronghold stayed out (frame rate), and Integrated API's
`dread_citadel` spawner list logs an error at every start because Ice and Fire isn't
installed; the structure needing it never generates.

**Integrated Simply Swords** registers its silver weapons only when it recognises a mod
that adds silver, and GT doesn't count; its creative tab icon is the silver cutlass, so
opening the tab crashed. `config/integrated_simply_swords/silver.json5` sets `ENABLED`
to `TRUE` (carried by `gto carry`). Its Born in Chaos dark metal weapons register too,
but their recipes check for Ice and Fire by mistake, so they never load. Removed with
Knaves' Needs earlier on 2026-11-15, it came back on its own the same day.

**Minka villages** (Integrated Villages) spawn in its `collections/floral` biome tag,
which names BWG's pre-rename `#byg:is_floral`; libgate.py adds `#biomeswevegone:floral`
to it in the integrated pack.

## Advancements and QoL (2026-11-12)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): Particular
Reforged. AdvancementNoMore is on again, since Born in Chaos is gone.

Passed a staging trial in a new world on 2026-11-12.

| Jar | Mod | What it does |
| --- | --- | --- |
| `LeavesBeGone-v8.0.0-1.20.1-Forge.jar` | Leaves Be Gone | Fast leaf decay after a tree is cut; Puzzles Lib ships in dev27 |
| `particular-1.20.1-Forge-1.5.7.jar` | Particular Reforged | Ambient particles; client only. Also in from 2026-11-07 to 2026-11-08 |

**AdvancementNoMore is off** (`advancementnomore-1.20.1-1.0.1.jar.disabled`, listed under
`removed` in [overlay.json](../tools/overlay.json), so `gto carry` disables it in a new
pack build and `gto server` leaves it out). GTO ships it to skip advancement checks for
performance, but Born in Chaos's infected diamond ore throws on every break without
the advancement it grants, and Nether Remastered crashed on joining a world
([candidates.md](./candidates.md#skip)), so that one can be retried.

**GTO loads no advancements anyway.** Every session's log, with AdvancementNoMore on
or off, says `Loaded 0 advancements`, and `/advancement grant @s only
minecraft:story/root` answers "Unknown advancement" (2026-11-12). No config or readable
mixin does it, so it's in gtolib's obfuscated or native code. Better Advancements, added
in this batch, showed an empty screen and was removed on 2026-11-12.

## Structure spacing (2026-11-12)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): Structurify;
nothing in dev33 stopped structures overlapping. **Back on 2026-12-20** with the Dev
36 tables and selective clean ground check
([structure-spacing.md](./structure-spacing.md#staging-check-2026-12-20)).

| Jar | Mod | What it does |
| --- | --- | --- |
| `structurify-forge-2.0.43+mc1.20.1.jar` | Structurify | Stops structures overlapping and thins the common structure sets; YACL ships in dev27 |

Its `config/structurify.json` is written by
[structures.py](../tools/structures.py), not the in-game screen.
[structure-spacing.md](./structure-spacing.md) has the settings, why, and what to do
when a structure mod is added.

## Nether and End (2026-11-12)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): MES and Moog's
Structure Lib; Incendium and Nullscape stay.

Passed a staging trial in a new world on 2026-11-12. GTO gates both dimensions itself
(gtocore 26.11.1 source): Nether portals never light, the Nether opens at HV through
the Nether Reactor Core (Nano suit for its missing oxygen), and the End at LuV through
End Remastered's 12 eyes. GTO adds GT ore veins to the Nether but none to the End:
`GTOOres.java` in gtocore 26.12.8 has 11 veins filtered to `THE_NETHER` and no
`THE_END` filter; its Endstone ore map sits inside an `if (false)` block. Vanilla's
End has no ore features, `config/gtceu.yaml` leaves `removeVanillaOreGen` false, and
Nullscape and YUNG's Better End Island add no ore features. GTO adds no
terrain, biomes or structures to either dimension, so Incendium, Nullscape and YUNG's
Better End Island do not overlap it.

| Jar | Mod | What it does |
| --- | --- | --- |
| `Incendium_1.20.x_v5.3.5.jar` | Incendium | Nether terrain and 8 biomes, 9 structures and loot-only weapons |
| `MoogsEndStructures-universal-1.20-2.1.0.jar` | MES - Moog's End Structures | 24 End structures, no recipes |
| `MoogsStructureLib-forge-1.20-3.1.2.jar` | Moog's Structure Lib | Library MES requires; held at 3.1.2 |
| `Nullscape_1.20.x_v1.2.8.jar` | Nullscape | End terrain and 3 biomes, no items |

**Jaden's Nether Expansion 2.3.5 and Elysium API 1.1.3 were removed on 2026-11-15**
to trim the Nether mods; Incendium stays. Jaden's added Nether mobs, blocks,
structures and the Black Ice Glaciers biome, and nothing was gregified. gregify.py
still lists it in `AIRLESS_JARS`, which skips a missing jar.

**Moog's Structure Lib stays at 3.1.2.** 3.3.0 and later add a `TagLoaderMixin` that
can't inject past gtolib's (the 3.4.2 crash in [candidates.md](./candidates.md#skip)),
and MES 2.1.0 came out while 3.1.2 was current.

**Incendium and Nullscape replace the dimensions' biome lists.** Nullscape drops End
Midlands, so the structures limited to Midlands and Highlands (Cataclysm's Ruined
Citadel, Dungeons Arise's End ones, Legendary Monsters' towers) only come in Highlands.
Incendium also rewrites vanilla's piston, dispenser, dropper, observer, comparator,
repeater and lever recipes at vanilla's ids, which GT's `removeVanillaBlockRecipes`
removes.

**Mobs need Ad Astra's tags to live there.** GTO makes the Nether and End airless (hot
and cold) and tags only vanilla's mobs, so Cataclysm's bosses and structure spawns died
in seconds. [gregify.py](../tools/gregify.py) writes `lives_without_oxygen`,
`can_survive_extreme_heat` and `can_survive_extreme_cold` with every entity of the mods
in its `AIRLESS_JARS` and vanilla's hostiles. A new mod whose mobs reach the Nether or
End goes in that list; on 2026-12-20 the list gained Touhou Little Maid, Maid Spell,
Creeper Overhaul, Illager Invasion and Zombie Variants Overhaul, taking the tags from
67 to 123 entities each after maids and those mobs suffocated in the End and Nether. In
a staging End test, a maid, jungle creeper, badlands zombie and Illager Invasion
alchemist survived.

## Food and weapons (2026-11-12)

Passed a staging trial on 2026-11-12. It gets no recipe overrides.

| Jar | Mod | What it does |
| --- | --- | --- |
| `Delightful-1.20.1-3.8.1.jar` | Delightful | Farmer's Delight foods, wild cantaloupe, mini melons and salmonberries, and knives from other mods' metals |

Delightful's knives are one GT ingot or gem and a stick, like Farmer's Delight's own
knives, which GTO leaves alone too.

**Knaves' Needs 3.1.0-beta.1 was removed on 2026-11-15** to trim the Simply Swords
stack: only Deeper Darker's Warden set loaded here (its resonarium set doesn't show,
since GTO reworks Deeper Darker's items in `DDItemsMixin`). The 3.1.0 beta is the only
build on Fzzy Config; 2.0 (2023) needs Architectury.

EMI logs `Exception thrown registering repair recipes` six times since this batch: an
item whose repair material is empty, so EMI skips its anvil recipe. It's harmless.

## Born In Configuration (2026-11-12)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): Born in Chaos and
Born In Configuration, and with them the spawn weight cut.

Passed a staging trial on 2026-11-12.

| Jar | Mod | What it does |
| --- | --- | --- |
| `born_in_chaos_[Forge]1.20.1_1.7.5.jar` | Born in Chaos | Horror mobs, bosses and their gear; needs GeckoLib (in dev27). Added from Prism on 2026-11-11; runs on both sides |
| `borninconfig-FORGE.jar` | Born In Configuration | Config file and screen for Born in Chaos's game rules, mob and item stats and per-mob spawning; 4.0, needs Born in Chaos 1.7.5 or later |

`config/borninconfiguration-general.toml` (common, carried by `gto carry`) keeps every
mob and item stat at -1, Born in Chaos's own value, and changes:

- `INFESTED_DIAMONDS_ENABLED = false`: the ore that throws without the advancement it
  grants, which never exists here (GTO loads no advancements, see above).
- `DAYS_TILL_NIGHTMARE = 20` (default 3) and `NIGHTMARE_STRENGTH_ENABLED = false`: the
  Nightmare Stalker came on day 3 and kept growing with world age, too early and too
  open-ended for GTO's pace.
- `KRAMPUS_HENCHMAN_DROPING_ENABLED = false`: its hits knocked items out of the
  inventory.

Chaotic Spring (Easter) and Chilling Horror (Christmas) stay date-based; forcing them
on makes their mobs carry and drop event gear all year.

## Maid addons and Youkai's Homecoming (2026-11-12)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): RPG Task, Attribute
Display and Touhou Maid: Affection. The patches and configs below still apply.

Passed a staging trial in a new world on 2026-11-12. None get recipe overrides: the
maid items are made at TLM's altar for power points or from cheap vanilla items, and
Youkai's utensils cost iron ingots like Farmer's Delight's cooking pot.

| Jar | Mod | What it does |
| --- | --- | --- |
| `1.20.1-maid_useful_task-1.4.2.jar` | Maid Useful Task | Logging, locate and revive-player tasks |
| `1.20.1-maid_storage_manager-1.15.6.jar` | Maid Storage Manager | Maids sort storage and craft from craft guides; any item inventory (GT machines included), AE2 and Create's stock keeper. Patched, see below |
| `maidsoulkitchen-1.20.1-alpha-v0.3.0.9-all.jar` | Maidsoul Kitchen | Maids cook and farm at other mods' stations (Farmer's Delight) |
| `touhou_little_maid_spell-1.8.0.1-forge+mc1.20.1.jar` | Touhou Little Maid: Spell | Maids cast from spell books (Ars Nouveau here); held at 1.8.0.1, structures off |
| `maid_rpg_task-release.jar` | Touhou Little Maid RPG Task | RPG-style combat tasks |
| `tlm_atrribute_display-1.0.2-forge+mc1.20.1.jar` | Attribute Display | A screen with a maid's attributes |
| `solmaid-1.0.1.jar` | Spice of Life: Maid | Spice of Life for maids |
| `solmaiddream-1.0.1.jar` | Spice of Life: Maids' Dream | Rewards maids for a varied diet |
| `touhou-maid-affection-1.7.5.2.jar` | Touhou Maid: Affection | Kissing and bond abilities: Emergency Rescue shields you from a fatal hit, Random Gift brings items |
| `youkaishomecoming-2.7.2.jar` | Youkai's Homecoming | Japanese food, crops and cooking utensils, sakura biomes, Hakurei Shrine and two nests, Touhou characters and animals; bundles L2 Harvester and its libraries. Patched, see below |

Tamable Fairy 1.2.0-beta.5 and Self-Talk 1.4.1 were removed on 2026-11-15 to trim the
maid add-ons.

**Maid Spell stays on a plain jar.** From 1.9.0 it's a bootstrap jar that registers a
ModLauncher service (`maidspell_hurt_head`), and `gto_native` refuses unknown services,
so the game stops before a crash report. dev27 pins 1.8.0.1; dev31 and dev33 run 1.8.2,
also a plain jar and the newest one before the bootstrap. Its own `ArsNouveauProvider`
and three Ars mixins let maids cast Ars Nouveau spells. 1.8.2 has 12 structure sets, six
of which gate themselves on Iron's Spells or Goety. The sets are built for Iron's
Spells (their loot names 49 Iron's items), so
[structures.py](../tools/structures.py) keeps them off in Structurify
(`DISABLED_NAMESPACES`). Where Structurify isn't installed, the
[warpledge-gto datapack](../datapack/warpledge-gto/) gates the six unconditional sets on
`irons_spellbooks` with `forge:mod_loaded`, so they load only while
[Iron's Spells](#irons-spells-2026-11-12) is in.

**Two jars are patched** by [mixinpatch.py](../tools/mixinpatch.py), rerun after
updating either: Maid Storage Manager's `JEIRecipeTransferHook` fails against the
pack's JEI 15.59 (it applies whenever JEI is installed) and left JEI's recipe transfer
button unloadable, and Youkai's `CriterionGridMixin` wrapped a call Better Advancements
0.6.0.73 doesn't make and crashed the game on launch.

**Maidsoul Kitchen can't run Youkai's kettle or fermentation tank**: it calls 9 methods
Youkai's 2.7.2 no longer has (its kettle accessor wants a `MAP` field that 2.6.1
lacks too), and blocks those tasks. `YhcTeaKettleTaskEnabled` and
`YhcFermentationTaskEnabled` are false in `maidsoulkitchen-common.toml`, but its Maid
Storage Manager kettle and fermentation tasks have no toggle, so its task check posted a
chat warning at every login. Since 2026-11-15 [classpatch.py](../tools/classpatch.py)
swaps in a `ReportErrorEvent` that never sends it (source in
`tools/classpatch/maidsoulkitchen/`); the two tasks stay off, and
`logs/maidsoulkitchen_task_clazz_analysis.txt` is still written. Kept, since its other
25 tasks load. It and Maid Storage Manager
log "task can not load" and "added for twice" lines at startup; both are harmless.

**Configs**, all carried by `gto carry`:

- `touhou_little_maid-common.toml`: `MaidWorkRange = 32` (default 12; the max is 64, but
  farm tasks scan every block in range) and `MaidNonHomeRange = 16` (default 8), for
  GTO-size bases. `MaidFairySpawnProbability = 5` (default 70; zombie is 100, enderman
  10); the client and server copies have the same value. Maid fairies drop only power
  points, which also come from every chest (1/3 chance of 1-2 items), fishing junk
  (1/10 chance) and the build-altar advancement (5 items), per Touhou Little Maid
  1.5.3's loot tables and global loot modifiers read 2026-12-22; Youkai's
  `small_fairy` drops 3-5 more when `smallFairyReplacement` is on. `TTSEnabled` and
  `STTEnabled` are off: both expect the Player2 app. `LLMEnabled` turns maid chat on and
  off.
- `touhou_little_maid/sites/llm.json`: a `local` site for llama-swap
  (`127.0.0.1:8090`), first `gemma-4-12b-it-qat-instruct` (thinking off, from the
  desktop's `localModels`), then plain `gemma-4-12b-it-qat`. DeepSeek, the default, is
  off. Gemma 12B (6.7 GB) is the largest model that leaves VRAM for the game.
- `maid_storage_manager-common.toml`: crafting, collect and place speeds 1.0 (default
  0.5).

Maid Spell's structures are off while Iron's Spells is out; the datapack gate above
also covers instances without Structurify.

## Alex's Mobs Continued (2026-11-12)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): every jar in this
section. The classpatch source stays for a return.

Passed a staging trial on 2026-11-12. None get recipe overrides: the Delight foods
follow Farmer's Delight, and no structures are added (only a structure tag).

| Jar | Mod | What it does |
| --- | --- | --- |
| `alexsmobs-2.3.0-forge+1.20.1.jar` | Alex's Mobs Continued | About 90 animals and monsters, their drops, gear and potions; the maintained fork of Alex's Mobs (1.22.9, 2024), same `alexsmobs` mod ID. Patched, see below |
| `codxlib-1.6.1-forge+1.20.1.jar` | CodxLib | Library Continued and its Delight require (Continued dropped Citadel) |
| `amcdelight-1.0.1-forge+1.20.1.jar` | Alex's Mobs Continued Delight | Farmer's Delight cuts and dishes from Alex's Mobs' meats |
| `domesticationinnovation-1.7.1-1.20.1.jar` | Domestication Innovation | Pet enchantments, beds and commands; no fork exists, works without Alex's Mobs |
| `citadel-2.6.3-1.20.1.jar` | Citadel | Library Domestication Innovation requires |

**Alex's Mobs broke EMI** (1.22.9, staging, 2026-11-08 and 2026-11-12): the
reload failed every time with a `NullPointerException` in gtolib's native recipe index
(`com.gtolib.ㅤࣱࣻࣾ`, which replaces EMI's `EmiRecipeIndex`). GTO's EMI fork ids each
Forge `BrewingRecipe` as `brewing/forge/<input>/<ingredient>/<output>` by item
(`EmiForgePlatform`), so Alex's Mobs' potion-to-potion recipes collide: every "long"
variant is `potion/redstone/potion`. Citadel alone passed; with Alex's brewing stubbed
out, EMI loaded. Continued's `ProperBrewingRecipe` still extends `BrewingRecipe`, so it
gets the same patch.

[classpatch.py](../tools/classpatch.py) replaces Alex's `ProperBrewingRecipe` with a
copy that implements Forge's `IBrewingRecipe` instead of extending `BrewingRecipe`
(source in `tools/classpatch/alexsmobs/`). EMI's Forge loop skips it, and the brewing
stand still brews every potion, but **EMI shows no recipe for Alex's potions**, and
its JEI plugin stays off ([EMI and JEI plugins](#emi-and-jei-plugins-2026-11-12)).
GTO's own potions come from GT's Brewery as fluids.

## EMI and JEI plugins (2026-11-12)

Since 2026-11-20 the list is Tom's Simple Storage, Touhou Little Maid, Maid Storage
Manager, Maidsoul Kitchen, TrashSlot, and the new Maid Storage Manager Extension
(`BusinessLicenseJeiPlugin`) and TLM for AE2 (`TlmforaeJeiPlugin`) JEI plugins; Create,
Supplementaries, Cataclysm and the Reliable plugins went with their mods.

On Dev 34 (2026-12-17) the pack drops JEI, so `config/gtocore.yaml` enables only
Touhou Little Maid's `MaidEmiPlugin`, Maid Storage Manager's `Plugin` and Maidsoul
Kitchen's `MaidEmiPlugin`. Maid Storage Manager Extension's and TLM for AE2's JEI
plugins are skipped, and TLM for AE2's AE2 task still registers without recipe transfer
support. All three EMI plugins loaded and EMI reloaded in 11.7 s in the staging trial.

GTO loads only its own list of EMI and JEI plugins
([internals/mixins.md](./internals/mixins.md#emi-and-jei)), so 13 of the added mods'
plugins never ran. Ten are now listed under `misc.enableEmiJeiExternalPlugins` in
`config/gtocore.yaml` (each mod's EMI plugin where it has one, else its JEI plugin):
Create, Supplementaries, Tom's Simple Storage, Touhou Little Maid, Maid Storage
Manager, Maidsoul Kitchen, Cataclysm, Reliable Recipes, Reliable Remover and TrashSlot
(Iron's Spells' `JeiPlugin` went with it on 2026-11-15). They passed staging on
2026-11-12, with EMI loading and its search working. The file is
in `overlay.json`'s carry list. Three stay off:

- **Youkai's Homecoming** (`YHJeiPlugin`): crashed the game on load. GTO loads listed
  classes while mods are still being built, and this one's static fields start
  `YoukaisHomecoming` too early, so the mod fails with `NoClassDefFoundError`.
- **Delightful** (`JEIPlugin`): JEI refuses its call to hide items from the loader
  thread (`IllegalStateException`), so it only adds an error.
- **Alex's Mobs Continued**: its brewing broke EMI before (above).

## spark and Clumps (2026-11-12)

Passed a staging trial on 2026-11-12. Both were checked first with `gto map --mod`:
spark patches nothing, and Clumps only patches XP orbs. **spark was removed the same
day** ([candidates.md](./candidates.md#skip) has why); Clumps stays.

| Jar | Mod | What it does |
| --- | --- | --- |
| `Clumps-forge-1.20.1-12.0.0.4.jar` | Clumps | Merges nearby XP orbs into one |

spark's native profiler also crashed Java 25: with `backgroundProfiler` on (its
default), world creation killed the JVM (SIGSEGV in `libasyncProfiler.so`) with no
crash report. If it comes back, set `"backgroundProfiler": false` in
`config/spark/config.json` and profile with `/spark profiler start --force-java-sampler`.

The trial's two-minute profile ([report](https://spark.lucko.me/B0mnQ0C3Z9)) had a
median tick of 3.9 ms (5.4 ms over five minutes) and a 95th percentile of 13 to 22 ms;
the 2.8 s worst tick was world creation. Block entity ticking took 36% of tick time,
led by Supplementaries hourglasses (5.7%) and Create machines (3.6%), likely placed by
the Integrated structures near spawn.

## Iron's Spells (2026-11-12)

**Iron's Spells 'n Spellbooks 3.16.3, Iron's Lib 2.2.0 and Mana Unification 2.0.0
were removed on 2026-11-15** to trim the magic mods; Ars Nouveau stays. Mana
Unification requires Iron's. The notes below are for bringing them back: gregify.py's
`IRONS_*` code still runs whenever the jar is in `mods/`, its JEI plugin
(`io.redspace.ironsspellbooks.jei.JeiPlugin`) goes back in `gtocore.yaml`, and Maid
Spell's namespace comes out of `DISABLED_NAMESPACES`.

It passed two staging trials on 2026-11-12. `gto map --mod` found no ModLauncher
service and no mixin GTO overwrites; Curios, GeckoLib and Player Animator already ship
in dev27. It came from the Integrated MC instance, with spells, spell books, scrolls,
mage armour, curios, bosses and 9 structure sets; Mana Unification (added 2026-11-13)
gave it and Ars Nouveau one mana pool.

**Mithril is GTOCore's.** GTOCore has its own MV Mithril, which Iron's recipes don't
accept (its parts are under `c:`, Iron's asks for `forge:ingots/mithril`). So Iron's
mithril recipes take GTOCore's ingot, its mithril ore is off (a `forge:none` biome
modifier), and `reliable/reliable_remover/irons_spellbooks.json` hides its ore, raw
mithril and ingot. Mithril scrap, which most rings and curios need, comes from blasting
GTOCore's ingot or salvaging Iron's gear. All of it is written by
[gregify.py](../tools/gregify.py) (`IRONS_*`), with the plate swaps in
[Recipe overrides](#recipe-overrides).

**Two loot tables are rewritten for 1.20.1**: 3.16.3 ships `chests/catacombs/crypt_loot`
with a 1.21 table reference (`value` for `name`) and `chests/citadel/citadel_tomes`
with 1.21's `set_written_book_pages`, so neither loaded. gregify.py rewrites both from
the jar (the tome pages go in through `set_nbt`).

Its JEI plugin was listed in `gtocore.yaml` ([EMI and JEI plugins](#emi-and-jei-plugins-2026-11-12)).
Harmless log lines: EMF gives up on the pyrium staff's two model parts, and Maid
Storage Manager logs `cooked_ice_spider_egg_from_campfire_cooking` as added twice.

**Mana Unification** (staging trial 2026-11-13) hooks 7 classes in GTO's Ars Nouveau
fork (mana capability, regen, `ManaUtil`, the spell resolver's mana checks, the mana
HUD) with a required mixin config; every method and field it names exists in the
fork's 4.12.24, so check them first when GTO updates its Ars Nouveau. Its Apotheosis,
EB Wizardry and Put Mana In mixins skip, since the pack has none of those classes. Its
conversion rates are the 1.0 defaults in `config/manaunification-common.toml`.

## Mob tuning (2026-11-15)

**Removed 2026-11-20** ([Dev 33 remake](#dev-33-remake-2026-11-20)): In Control,
Cataclysm & BetterCombat, and the boss mods these configs tuned.

In staging since 2026-11-15, trial pending. Modelled on Integrated MC 1.6.9's configs,
with boss buffs halved because GTO already boosts mobs. All of it stays clear of GTO's
own mob code: no rule or value touches vanilla's or GTO's mobs, spawn rates, light
checks, despawning or regeneration.

**GTO's boost** (gtocore 26.11.1 `MobMixin`, rule `survival.mob_enhancement`): when a
mob spawns, every boss (Jade's boss check) and half of the other mobs get extra max
health and attack damage, a random amount between `base / 2` (bosses) or `base / 10`
(others) and `base`, times difficulty / 2. On Hard that's +75 to 150% for bosses and +15
to 150% for the rest, on top of whatever base the mod's own config sets.
`mobConfig.naturalRegeneration` in `gtocore.yaml` also makes every mob regenerate, so no
boss healing below goes up.

| Jar | Mod | What it does |
| --- | --- | --- |
| `incontrol-1.20-9.5.1.jar` | In Control! | Rule files that allow or deny spawns; here, Born in Chaos's day phases |
| `cataclysm_compat_1.20.1-1.0.2.jar` | Cataclysm & BetterCombat - Compatibility | Data only: Better Combat weapon attributes (swing animations, reach) for 20 Cataclysm weapons, several of which had none |

`gto map --mod` found no mixin target shared with GTO, and gtocore subscribes to no
Forge spawn event (only `EntityJoinLevelEvent`), so In Control's checks don't collide.

**Born in Chaos spawn weights are a third of its own**: its 44 `forge:add_spawns` biome
modifiers add 544 weight to every biome (a plains biome's vanilla hostiles total about
515), now 181. [gregify.py](../tools/gregify.py) rewrites them from the jar
(`BIC_WEIGHT_DIVISOR`), keeping their `forge:any` biomes so the airless tags still
apply.

**In Control** (`config/incontrol/spawn.json` and `phases.json`, Integrated MC's rules
for the mods GTO has; first match wins):

| Rule | Mobs |
| --- | --- |
| Always denied | Born in Chaos: zombie clown (both), dire hound leader, glutton fish, maggot, corpse fly, swarmer, dark vortex, bloody gadfly, baby spider, krampus. Also Alex's crow and Cataclysm's five deeplings (Integrated MC's koi fish rule left out with Critters and Companions) |
| Day 5, 75% | door knight, baby skeleton, zombie lumberjack, zombie fisherman, zombie bruiser |
| Day 10, 25% | skeleton demoman, skeleton thrasher |
| Day 15, 75% | bonescaller, siamese skeletons, phantom creeper, restless spirit, seared spirit |
| Day 25, 50% | mother spider, spirit guide, spirit guide assistant |
| Day 50, 50% | missioner, spirit of chaos, supreme bonescaller |
| Day 75 | fallen chaos knight (50%), nightmare stalker (60%) |
| Day 100, 50% | lifestealer |

A phased mob is denied before its day, and after it spawns at the given share of its
(already cut) weight. Zombie bruiser isn't in Integrated MC's final deny, so nothing
denies it and it spawns from day 1 at its full (cut) weight; kept as Integrated MC has
it. Its
rules for Alex's Caves biomes and mods GTO lacks (Biome Makeover, Eidolon, Quark,
Forbidden Arcanus, Upgrade Aquatic, Caverns and Chasms) were left out.

**Boss stats** take half of each Integrated MC buff: a multiplier m becomes
1 + (m - 1) / 2, and a flat value moves halfway from the default to Integrated MC's.

| File | Changed |
| --- | --- |
| `bosses_of_mass_destruction.json5` | Night Lich health 300 to 400, missile damage 9 to 10.5, comet explosion 4 to 5.5; Void Blossom idle healing 0.5 to 0.4 |
| `mowziesmobs-common.toml` | Frostmaw health 1.75, attack 1.65; Ferrous Wroughtnaut 1.25 and 1.25 |
| `legendary_monsters-common.toml` | 45 Mob Settings multipliers: most to 1.25; Ancient Guardian damage 2.5, health 3.5; Cloud Golem and Dune Sentinel 1.5 and 2.0; Frostbitten Golem, Bomber and Skeletosaurus health 1.5; Withered Abomination damage 1.75, health 1.5; Obliterator 1.5 and 1.75; Flame Drifter and Wandering Eye 1.5; Mossy Golem damage 1.15. Damage caps and toggles unchanged |

Taken as Integrated MC has them: BOMD's `eternalNighttime` false (the Night Lich no
longer keeps it night) and `numEntitiesKilledToDropSoulStar` 50 to 1000, Mowzie's
`suns_blessing_duration` 60 to 120, and Citadel's April Fools content off. Integrated MC
left Cataclysm, Alex's Mobs and Born in Chaos's own stats at their defaults, and so does
this.

## Overlay

The same jars, with their modIds and sources, are in
[overlay.json](../tools/overlay.json), which `gto carry` reads to copy them into a new
build. A mod added or removed here changes there too. Candidates from Cosmic Frontiers
are sorted by risk in [candidates.md](./candidates.md), and the trial steps are in
[updating.md](./updating.md#a-mod-trial).
