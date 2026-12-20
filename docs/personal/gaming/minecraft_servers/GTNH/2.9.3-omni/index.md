# GTNH 2.9.3 Omni

The default GTNH client since 2026-12-18: a solo-play copy of the 2.9.3 pack with the same
content cuts and AE2 retier as [2.9.2 Omni](../2.9.2-omni/index.md), which stays for
rollback. Everything not listed here matches the 2.9.2 instance notes in
[../2.9.0/](../2.9.0/index.md). New client mods, builds and config changes go here, and
their notes go in the 2.9.0 files or here when only Omni has them.

- Instance: `GT_New_Horizons_2.9.3_Omni` (Prism name "GTNH 2.9.3 Omni"), client only
- Path: `~/.local/share/PrismLauncher/instances/GT_New_Horizons_2.9.3_Omni/.minecraft/`
- Built on 2026-12-18 from `GT_New_Horizons_2.9.3_Java_17-26.zip`: Java 25, lwjgl3ify
  3.1.0, GT 5.09.54.279, AE2 `rv3-beta-1104-GTNH`, GTNHLib 0.11.60, NEI 2.8.178.
- Carried from 2.9.2 Omni: three-way merged `config/` (2.9.2 pack, old Omni, 2.9.3 pack),
  `options.txt`, `optionsnf.txt`, `localconfig.cfg`, `servers.dat`, `resourcepacks/`,
  `shaderpacks/`, `eclipse-tuning/`, `photonics/`, `scripts/`, `serverutilities/`, the
  `angelica/`, `craftchain/`, `blueprints/`, `MiaoBlueprints/`, `MiaoTrade/`,
  `omnicrafter/`, `omniminer/`, `omniutilities/`, `wayfarmap/`, `ESM/`, `TCNodeTracker/`,
  `visualprospecting/`, `gtnhplanner/`, `LootBagStorage/`, `Distant_Horizons_server_data/`
  and `betterquesting/` data folders, and the `World`, `New Worldfdhdfghjgf` and `NEI`
  saves.
- The old `GT_New_Horizons_2.9.2_Omni` instance and its backup zip stay untouched.
- Launched into the fresh world on 2026-12-18 and flew around in creative without issues;
  the copied `World` save is not yet tested on 2.9.3.

## Mods removed

The content cuts from 2.9.2 Omni are unchanged; those mods were never installed in this
instance. The 2.9.3 pack ships JourneyMap and InGameInfoXML again, and both were removed
from `mods/` into `backups/removed-mods/2026-12-18/`, with Omni still using Wayfarer's Map
and InfoHUD. Photonics NH 0.2.1 is in `mods/` with Angelica 2.2.56 (see below).

| Mod | Why |
| --- | --- |
| GT: Not Leisure and Better Questing API | Steam-age machines and Breel gear stronger than the tier around them; GT-Steam-Reborn and Twist cover nearly all of it |
| 123Technology | Mostly larger copies of Twist and GT++ machines plus meme content |
| GTNH Modernization Upgrade | Alpha; its structure terminal overlaps GT-Miao-Blueprint |
| EZStorage and EZStorage Craft Fix | Not needed with AE2 storage at LV |
| ThinkTech, WTCT, Wildcard Pattern, Effortless Building Gadgets | Side B content, unused |
| Patchee | Cross-mod fixes for the cut setup |
| Better Search, DEConfig Integration, MineMenu, Shoulder Surfing Reloaded, Smooth Swapping, Vintage Resourcify with AngelLib, World Preview NH, FPS Reducer | Client add-ons, unused |

GTNLLib stays: World Tooltips, NEI Guess, MyCTMLib, AE2Things and DiskTerminal come from
the same authors.

## Hand-added overrides

- Angelica 2.2.56 overrides the pack's 2.2.53 since 2026-12-19, paired with Photonics NH
  0.2.1, which supports Angelica 2.2.54+. 2.2.57 was tried on 2026-12-20 and rolled back
  the same day: Photonics NH 0.2.1 calls `RenderBackend.isSDLGPU()`, which 2.2.57
  removed. It was on 2.2.47 before 2.2.56 (rolled back on 2026-12-18 because Photonics
  0.1.0 lost world reflections on 2.2.54+); 2.2.47 needs `multi_draw_mode=DIRECT` in
  `angelica-options.json`. MIAOKATZE Core 1.0.9 stays.
- Photonics NH 0.2.1 (pre-release) is in `mods/` with the official `Photonics-0.3.4.jar`
  in `photonics/`; first load rebuilds its look cache once. Reflections were confirmed on
  0.1.0 on 2026-12-18; 0.2.1 loaded in game on 2026-12-19.
- Euphoria Patcher 1.11.7 is back in `mods/` since 2026-12-19 with
  `ComplementaryUnbound_r5.10.1.zip` in `shaderpacks/`, for ChromaPatch 1.2.0's Unbound
  GTNH patch. It generated `Unbound GTNH [OBS07-Chroma Patch].zip`, which was selected
  and worked in game on 2026-12-19.
- CropsNH Analyzer 1.1.4 and SlotLock 1.1.0 joined `mods/` on 2026-12-20 as client-only
  addons; see [mods.md](../2.9.0/mods.md).
- GTNH Surface Rocks 0.1.0 joined `mods/` on 2026-12-20 as a side B addon from
  `~/Projects/gtnh-surface-rocks`; see [mods.md](../2.9.0/mods.md).
- Realistic World Gen 2 2.1.3 overrides the pack's 2.0.10; `rwg2.cfg` keeps `Biome Size
  Multiplier` at 1.7.
- GTNHLib 0.12.14 overrides the pack's 0.11.60 so Dashboard 1.0.33 can load.
- BetterSprinting 1.1.3 stays; 2.3.0's coremod does not find its insertion point on 2.9.
- The old pack jars are in `backups/replaced-mods/2026-12-18-pack/`; Angelica 2.2.56 and
  its configs are in `backups/replaced-mods/2026-12-18-angelica-2.2.56/`, and the
  2026-12-19 and 2026-12-20 updates' old jars are in `backups/replaced-mods/2026-12-19/`
  and `backups/replaced-mods/2026-12-20/`, with the rolled-back `angelica-2.2.57.jar`.

## BetterQuesting

The 2.9.3 pack moved the default quest book from `config/betterquesting/DefaultQuests/`
to a single `config/betterquesting/DefaultQuests.json.gz`. The merged gzip carries the
2.9.3 quest book plus the three custom lines from 2.9.2 Omni (Twist Space Technology, The
Great Lord of the Benzene Rings, Processing Plus), 49 lines, 4,202 quests and 4,337
placements. The old editable folder was not copied. `/bq_admin default load` loads the gz;
to edit, run `/bq_admin default save` to export the editable JSON and update the gzip.

## AE2: storage at LV and MV, autocrafting at HV

Pure storage replaces Simple Storage, removed for its TPS cost on the server, so it
arrives at late LV; autocrafting waits for late HV (since 2026-12-13, MV before).
Three CraftTweaker scripts, tracked in [scripts/](./scripts/) and copied into the
instance's `scripts/` after an edit. Restart the game to test a change: `/mt reload`
re-adds GT machine recipes on top of the old ones.

- `omni_ae2_early.zs`: the crafting-table recipes and the GT machine recipes for the parts
- `omni_ae2_twins.zs`: GT makes an assembler copy (programmed circuit 2) of most
  tool-free crafting recipes at load, which keeps the titanium version. This removes those
  copies and adds LV/HV ones (72 mB molten tin each, since GT rejects an empty fluid
  slot). It's a separate file because one bad line stops the rest of a script.
- `omni_ae2_cells.zs`: the 4k cell at LV and the 16k at MV, including their components
  (no cleanroom, programmed circuit 2) and the 16k's Item Processor Tier II chain. 64k and
  larger stay at HV.

The NewHorizonsCoreMod AE2 recipe script is unchanged from 2.9.106 to 2.9.108 and GT
5.09.54.277 to .279 does not change these recipes, so the scripts are carried as-is.

Stock 2.9.3 gates AE2 at EV: the storage
and crafting blocks need titanium plates plus EV hulls, assemblers or electrolyzers, and
the four inscriber presses come from an EV laser engraver. Printing and processor
assembly were already LV.

| Tier | Recipes changed |
| --- | --- |
| LV | Inscriber presses (laser engraver), printed silicon from plain silicon, engraved gold chip with a diamond lens, Item Circuit and Item Processor Tier I (inside the 1k component), ME glass cable, controller, energy cell, ME chest, drive, charger, inscriber, cell workbench, IO port, 1k and 4k cells and components, ME terminal |
| MV | 16k cell and component, Item Processor Tier II |
| HV | Crafting unit (stainless plates, HV circuits), molecular assembler (HV assembler), ME interface block (HV casing) |

Unchanged: 64k and larger cells, the storage housing (so housing plus component stays a
stainless route), the co-processors and crafting storage (the 1x and the 1k to 16k
storage are stock HV assembler recipes), spatial, quantum and
condenser blocks, the growth accelerator, and GT's own ME hatches and buses (patterns run
through interfaces into normal input buses). The AE2 quests still sit in the EV chapter.

Everything the chain needs is reachable without planets (GT 5.09.54.279's `OreMixes`
and `SmallOres`): certus quartz and nether quartz from Nether veins, the lens gems as
Twilight Forest small ores (sapphire for blue, green sapphire for cyan, yellow garnet for
yellow), diamond for the white and diamond lenses (Overworld and Twilight Forest, or a
glass lens for white), and gold, redstone and iron in the Overworld.

## Server

The 2.9.2 debug server and legion stay on 2.9.2 for the old world. This client is solo-only
until the server moves; copy the 2.9.3 strings after that move.

## Sources

- GTNH's AE2 recipes: [ScriptAppliedEnergistics2.java at 2.9.108](https://github.com/GTNewHorizons/NewHorizonsCoreMod/blob/2.9.108/src/main/java/com/dreammaster/scripts/ScriptAppliedEnergistics2.java),
  plus `ScriptCoreMod.java` and `gthandler/recipes/CircuitAssemblerRecipes.java` there
- GT 5.09.54.279: [LaserEngraverRecipes.java](https://github.com/GTNewHorizons/GT5-Unofficial/blob/5.09.54.279/src/main/java/gregtech/loaders/postload/recipes/LaserEngraverRecipes.java),
  `FormingPressRecipes.java` and `AssemblerRecipes.java` beside it
- GT 5.09.54.279 ore spawns: [OreMixes.java](https://github.com/GTNewHorizons/GT5-Unofficial/blob/5.09.54.279/src/main/java/gregtech/api/enums/OreMixes.java),
  `SmallOres.java`; lens colours come from `MaterialsInit.java` (transparent materials) and
  `OreDictRegistrationHandler.java`
- [123Technology README](https://github.com/CallmeSHaobe/123Technology)
