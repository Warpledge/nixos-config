# GTNH 2.9.2 Omni

The default GTNH client since 2026-12-11: a solo-play copy of the modified 2.9.2 pack for
a fresh world. It cuts the content mods that skip progression and moves AE2 storage down to LV
and MV and autocrafting to HV. Everything not listed here matches the now deprecated 2.9.2 instance, whose notes
stay in [../2.9.0/](../2.9.0/index.md). New client mods, mod builds and config changes go
here, and their notes go in the 2.9.0 files or here when only Omni has them.

- Instance: `GT_New_Horizons_2.9.2_Omni` (Prism name "GTNH 2.9.2 Omni"), client only
- Path: `~/.local/share/PrismLauncher/instances/GT_New_Horizons_2.9.2_Omni/.minecraft/`
- Copied without `backups/`, `saves/`, `mods.bak-*`, the Distant Horizons server data,
  logs and crash reports (2.6 GB). The translation agent's `-javaagent:` path in
  `instance.cfg` points at the copy's own jar.

## Mods removed

The jars, their configs and the two scripts that named their items are in the instance's
`backups/removed-mods/2026-12-11/`. None of the remaining mods hard-requires them (each
jar was checked for `required-after`); GT:NH Processing+ only loads after GTNL when it's there.

| Mod | Why |
| --- | --- |
| GT: Not Leisure 0.2.7 and Better Questing API 1.1.4 | Steam-age machines and Breel gear far stronger than the tier around them, and late machines with no balance settings (the Nine Industrial Multi Machine advertises 2,147,483,647 parallels). GT-Steam-Reborn and Twist cover nearly every kind of machine it adds; the gaps are steam-age circuit making and AE crafting multiblocks |
| 123Technology 2.2.1.4 | Mostly larger copies of Twist and GT++ machines plus meme content; its README lists Twist as a requirement and credits it as a reference |
| GTNH Modernization Upgrade 0.4.3 | Alpha; its structure terminal overlaps GT-Miao-Blueprint |
| EZStorage 1.8.4 and EZStorage Craft Fix | Not needed with AE2 storage at LV |
| ThinkTech 0.3.6, WTCT 1.0.63-rc1, Wildcard Pattern 1.1.1, Effortless Building Gadgets 0.10.1 | Side B content, unused; disabled before the cut |
| Patchee 1.7.3 | Its cross-mod fixes (VeinMiner kept server-side, ServerUtilities chunk cap by best rank, Super Tank and Super Chest carry effects off, JABBA bee housings, Mattock speed, F7 overlay, Twilight Forest block speeds) go with it |
| Better Search 1.6.4, DEConfig Integration, MineMenu, Shoulder Surfing Reloaded, Smooth Swapping, Vintage Resourcify 1.0.6 with AngelLib, World Preview NH, FPS Reducer, Euphoria Patcher | Client add-ons, unused; Euphoria only served the NeonTech shader fallback |

123Technology's quest line had been added by hand to
`config/betterquesting/DefaultQuests/` (its `Quests/` and `QuestLines/` folders and a line
in `QuestLinesOrder.txt`); those moved to the same backup folder. A world created before
that keeps the chapter until `/bq_admin default load`. GTNL's quests came from the mod at
runtime and went with it.

The side B mods above stay on the 2.9.2 debug server and legion, which still run the
old world. MouseSideButtonFix stays.

GTNLLib stays: World Tooltips, NEI Guess, MyCTMLib, AE2Things and DiskTerminal come
from the same authors. Its own `config/GTNotLeisure/gtnllib.cfg` was kept.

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

Stock 2.9.2 gates AE2 at EV: the storage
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

Everything the chain needs is reachable without planets (GT 5.09.54.277's `OreMixes`
and `SmallOres`): certus quartz and nether quartz from Nether veins, the lens gems as
Twilight Forest small ores (sapphire for blue, green sapphire for cyan, yellow garnet for
yellow), diamond for the white and diamond lenses (Overworld and Twilight Forest, or a
glass lens for white), and gold, redstone and iron in the Overworld.

## Server

The desktop test copy at
`~/Documents/Minecraft_Servers/GT_New_Horizons_2.9.2_Server_Modified` was matched to this
pack on 2026-12-12: the 12 side-B mods cut here moved to `mods.removed-2026-12-12/`, Omni
Utilities went to 16-pre81, and the client's `config/`, `scripts/` and ServerUtilities
files were copied over. `InGameInfoXML` and `JourneyMapServer` stay, and Distant Horizons
keeps its own server-side config. The server has no world folder yet, so the first start
generates a fresh one. The old `omniminer/omniminer_server.cfg` is left for 16-pre81 to
migrate.

The folder was copied to the laptop for testing on 2026-12-12. Keep its old 2.9.2 folder,
which holds the old world, renamed rather than replaced; the `gtnh` launcher and Omni
Server entry both point at this path.

## Sources

- GTNH's AE2 recipes: [ScriptAppliedEnergistics2.java at 2.9.106](https://github.com/GTNewHorizons/NewHorizonsCoreMod/blob/2.9.106/src/main/java/com/dreammaster/scripts/ScriptAppliedEnergistics2.java),
  plus `ScriptCoreMod.java` and `gthandler/recipes/CircuitAssemblerRecipes.java` there
- GT 5.09.54.277: [LaserEngraverRecipes.java](https://github.com/GTNewHorizons/GT5-Unofficial/blob/5.09.54.277/src/main/java/gregtech/loaders/postload/recipes/LaserEngraverRecipes.java),
  `FormingPressRecipes.java` and `AssemblerRecipes.java` beside it
- GT 5.09.54.277 ore spawns: [OreMixes.java](https://github.com/GTNewHorizons/GT5-Unofficial/blob/5.09.54.277/src/main/java/gregtech/api/enums/OreMixes.java),
  `SmallOres.java`; lens colours come from `MaterialsInit.java` (transparent materials) and
  `OreDictRegistrationHandler.java`
- [123Technology README](https://github.com/CallmeSHaobe/123Technology)
