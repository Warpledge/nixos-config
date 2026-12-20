# GTNH 2.9.0 Added Mods

The hand-added mods, checked against the 2.9.0 pack and against each mod's releases on
2026-11-01. This page records which build to use and what changed; the longer write-ups
of what the carried-over mods do are in `2.8.4/mods.md` in git history (see
[the GTNH index](../index.md)). Every mod below was looked up on GitHub, Modrinth or
CurseForge.

`Side`: **B** goes on client and server, **C** is client only.

## Shipped by 2.9.0 now

Do not add these: the pack carries its own copy.

| Mod | Pack version | Note |
| --- | --- | --- |
| Extreme Sound Muffler Legacy | 1.1.1 | Was `esm-legacy-1.0.13` by hand in 2.8.4 |
| FalsePatternLib | 1.12.2 | Was `1.10.7` by hand in 2.8.4, as a LagGoggles dependency |

## Carry over, 2.9 build exists

| Mod | 2.9 build | Side | Evidence |
| --- | --- | --- | --- |
| GTNHRates | 1.12.0-2.9 | B | release tag, 2026-11-01 |
| Twist Space Technology | 0.8.6 | B | 0.8.1 and 0.8.2 both crash world start on the Bottled Chaos null, fixed by 0.8.5; 0.8.6 (2026-12-07) fixes the Bottled Chaos capacity block II recipe, sets Meteor Miner overclock by tier, and fixes the virtual star animation and render settings, advanced circuit imprint matching, the Tower of Abstraction structure check and IndustrialMagicMatrix's speed bonus |
| 123Technology | 2.2.1.4 | B | its README says 2.1.9+ supports GTNH 2.9.0; 2.2.1's release notes say it's adapted to 2.9.0 stable; 2.2.1.4 (2026-12-06) is tagged WIP and adds the Void Link Matrix, SpeakingStone, a large essentia generator and a circuit rework |
| Omni Utilities | 16-pre47 | B | warpledge's fork of EZMiner 6.6, renamed Omni Miner on 2026-11-18, Omni Hand on 2026-11-26 and Omni Utilities at 16-pre1, then merged Omni Tweaks by 16-pre8; local fork at `~/Projects/ezminer-balanced`, pushed to the private `Warpledge/omni-hand` since 2026-11-27; ten Tinkers tiers, per-tool block lists, one-tree felling, empty-hand ground clearing, feature switches and a building-only Block Swap, see below. 6.4 fixed a toolbox crash; 6.5 and 6.6 add a config validation tooltip and fix its message system, and 6.6's `dependencies.gradle` sets `gtnhVersion = "2.9.0"`. 15-pre10 (tagged in the fork) has the mode-group work, Logistics and the Block Swap sub-modes; pre11 adds the hold-Alt mode menu and Swap on right-click, pre12 the menu-style HUD and settings, and 15-pre13 Building (placement shapes, undo, Reach Upgrades), 15-pre14 click-to-place, sliders, HUD cards, bigger limits, Pulse Wave preview, crumble and item pull, 15-pre15 Mirror, Array and Radial modifiers, blocks from backpacks and AE2, breaking in shapes and slab merging (committed with pre14 as `6352784`), 15-pre16 Guides and 15-pre17 Guide's controls as buttons beside Undo and Redo (both tested and committed as `a464936`), 15-pre18 the tabs-and-cards menu with mode previews, a size setting and the Graphite look, 15-pre19 the Look panel with three layouts and the menu's visual settings, 15-pre20 a new Settings panel and mode keys (pre18 to pre21 tested and committed as `1f92759`), and 15-pre21 to 15-pre23 batches 1 and 2 of `docs/todo/omni-hand-batches.md` (pre23 committed as `53b2b5e`), and 15-pre24 batch 3: World and Building sets, zen view, the hotbar menu and one settings window (committed as `9d1bb71`), and 15-pre25 batch 4: Swap's Pipes for GT, AE2 and EnderIO pipes (committed as `49d261a`; it swaps on the server, so a multiplayer server needs the jar too), 15-pre26 the Alt menu views and widgets (`199f9a5`), and 15-pre27 to 15-pre30 the multiblock planner, hologram and Settings by mode (`1dff80c`), and 15-pre31 multiblock building and hatches by hand (`992c720`), and 15-pre32 the multiblock editor, hatch picks, tiers and templates (`ca8d199`), and 15-pre33 multiblock disassemble (`30a71f1`), and 15-pre34 the multiblock performance pass (`afe55d7`), and 16-pre1 the rename to Omni Utilities (jar `omniutilities-<version>.jar`, `1133a0e`), 16-pre2 Omni Tweaks' trash, step-up and climbing (`2856fdf`), 16-pre5 its inventory flair (`fde49ed`), 16-pre6 Settings reopening where it was left (`1ec4587`), and 16-pre7 phase 1 of the UI overhaul (finished 2026-12-03 in 16-pre12): Settings bug fixes (a hidden-sub-mode crash, mode resets, previews following the hovered row) and the hotbar menu's sub-mode scroll the right way up (`fcfe6c7`), and 16-pre8 phase 2: textured, lit mode previews with drops flying in, General › Previews, and the chain ripple (chains break ring by ring with cracks ahead, drops fly to you in the picked style; `a7a7a9f`), and 16-pre9 phase 3: a centred, resizable Settings window with a labelled sidebar, hover previews and one home per setting, and Edit HUD's HUD and Alt menu tabs (`a434792`), and 16-pre10 phase 4a: the side rail Alt menu with the Mode panel and quick buttons, double-tap Alt for block modes, its own UI size, and the old layouts retired (`be291df`), and 16-pre11 phases 4b and 4b2: the hotbar strip, ring and carousel switchers, with the ring's settings as preview pills by default (`bd4096e`), and 16-pre12 phase 4c: widget places per switcher (clear of the switcher to start), layout mode, the eye on widget titles, a slim frame for pinned widgets and the Widgets page's frame and button settings (`664b75f`), and 16-pre13 and 16-pre14 quick fixes (2026-12-03): break shapes grow both ways from the first click with the whole box outlined, an amber reach marker while breaking, Block Swap and undo returning real GT and crop items, and reach checked from where you stand at each click (`2f66c4f`; Swap and reach fixes are server side), see below |
| EZNuclear | 1.1.1 | B | README table: 2.9+ uses 1.0.8 to 1.1.1 |
| EZStorage | 1.8.4 | B | parked on 2026-12-06 with 1.8.4 installed, because 1.8.5 shipped without a changelog; builds against GTNHLib 0.11.52, NEI 2.8.158 |
| Programmable Hatches | 0.2.1p14-beta | B | p14 (2026-12-12) fixes the cover-setting StackOverflowError disconnect, saves P2P cover settings with the machine and lists furnace and microwave smelting recipes in the pattern generator; p13 (2026-12-05) adds a Russian translation and fixes the chance pattern toolkit icon; p12 (2026-12-02) rebuilds for 2.9.2 and adds GT-Never-Reset 2-in-1 terminal support, and p9 fixes a Crafting Dumper stall on item-and-essentia patterns. v0.3.0p2-beta is the 2.10 daily line: it needs AE2-NH and says it does not work on 2.9.x |
| NH-Utilities | 1.7.0 | B | commit "Fit 29x" |
| MineMenu | 1.2.0.B44 | C | latest on Modrinth, 2025-12-07 |
| FPS Reducer | 1.10.3 | C | latest, 2023-09-06 |

Trash Slot 1.0.31 was removed on 2026-11-21: Omni Tweaks 0.3.0 replaces it (see below).

**2026-11-24: four client-only updates and Better Foliage back, on the 2.9.0 client.**
Angelica 2.2.46 → 2.2.47 (translucency sorting, early TESR draws, layer and terrain split,
glow depth and depth peeling, and flowing water through LiquidLogged blocks), AngelLib
1.0.2 → 1.0.3 (the Java4Shell Base64 fix), Dashboard 1.0.23 → 1.0.25 (Extra Utilities TPS
line, redone bar atlas and Customize screen, new themes) and MyCTMLib 1.4.7-290 → 1.4.9-291
(1.4.8 moves to GTNHLib 0.11.58 and NEI 2.8.175, the 2.9.1 pair; 1.4.9 adds Forestry
machine and escritoire models). MyCTMLib is unproven on 2.9.0, which has GTNHLib 0.11.54
and NEI 2.8.171. Better Foliage 2.0.1 is back with both configs restored; its notes still
name no performance fix, so watch the FPS. Angelica#2092 is still open, so check
ChromaPatch and the shaders, Distant Horizons and Xaero's maps at launch. The four old
jars are in `backups/replaced-mods/2026-11-24/`.

**2026-11-24: GT-Interesting-Thing was tried and removed the same day as too cheaty.**
`gtit-v2.1.31.jar` went onto the 2.9.0 client and eclipse's debug server and came straight
back out: the base shop's rings, pocket, Infinity Unit, loot bags, TConstruct smeltery and
EnderIO travel anchor skip progression, and only the AE storage-only shop preset was
reasonable. The jars and the `MiaoTrade/ae-storage-only.json` preset are in
`backups/removed-mods/2026-11-24/`; the old 2.1.6 jar stays in `2026-11-10/`.

**The 2026-11-08 update is on the client and the laptop server:** GTNLLib
1.1.5, YesSteveModel Unofficial 2.3, MIAOKATZE Core 0.2.6, GT-Steam-Reborn 2.1.28,
GT-Interesting-Thing 2.1.6, GT-Simple-Wireless-Network 2.1.19 and Realistic World Gen 2
2.1.1. The three Miao mods need
Core 0.2.6 and their release notes say "compatible with GTNH 2.9.0 final"; GTNLLib and
YSMU name no pack version. GTSWN 2.1.19 lets items and fluids in through the covered face of
both wireless covers by default (screwdriver or cover UI to turn it off). Not launched yet.

**The 2026-11-09 update is on the client only:** EZMiner 6.4 (toolbox crash fix) and
YesSteveModel Unofficial 2.5 (disables the lighting map, built against 2.9.0). The laptop
server still has 6.3 and 2.3.

**The 2026-11-11 update is on the client only:** YesSteveModel Unofficial 2.8, Neo ECO AE
Extension 7.3.10 and GTNH Modernization Upgrade 0.3.5-alpha-GTNH-2.9.0. YesSteveModel's
releases carry almost no notes (2.8 none, 2.7 warns off its WIP features) but build
against 2.9.0. Neo ECO's notes say 2.9.0-RC1 and later. GTNH Modernization says it
requires 2.9.0, but its testing stopped at a headless server, and 0.3.5 is a
pre-release. All three are side B, so the laptop needs the same jars.

**The 2026-11-15 update is on the client only, thirteen jars.** Side B, and legion got
the same ten later: EZMiner 6.6, EZStorage 1.8.3, YesSteveModel
Unofficial 2.9, Realistic World Gen 2 2.1.2, MIAOKATZE Core 0.2.15, GT-Miao-Blueprint
0.3.30, GT-Steam-Reborn 2.1.45, GT-Simple-Wireless-Network 2.1.34, ThinkTech 0.3.3 and
Neo ECO AE Extension 7.3.11. The three Miao mods name Core 0.2.15 as their prerequisite,
and all four say they are compatible with 2.9.0 final. GT-Steam-Reborn 2.1.45 moves its
portable assembler recipes to configuration circuit 24: existing patterns and machine
selectors need setting to 24, though the ingredients and costs are unchanged.
Realistic World Gen 2 2.1.2 renames `rwg_data.dat` to stop it clashing with the RWG 1.5.3
jar in the same `mods/`. Side C, client alone: Angelica 2.2.46, AngelLib 1.0.2 and Better
Search 1.6.4. Later that day ChromaPatch went to 1.0.3 and Eclipse to `e89e6c6`, the
commit 1.0.3's patch targets, with the old Eclipse zip moved to the same backup folder
(see [shaders.md](./shaders.md#eclipse-with-chromapatch)). Old jars are in
`backups/replaced-mods/2026-11-15/`. Neo ECO AE Extension then went to 7.3.12 the same
day on the client. Legion has the side B jars above too, with Neo ECO at 7.3.13 (checked
2026-11-21).

**The 2026-11-16 update is on the client only:** 123Technology 2.2.1.3 and MyCTMLib
1.4.6-290. 123Technology is side B; legion has 2.2.1.3 too.
Its release adds a Positron_e+ artillery piece, AbstractSanctum and Steam9in1 fixes and a
Fishtorio loot-table blacklist update, and its body says it contains WIP content.
2.2.1.3 renamed its mod id to `123technology` and so reads a new `123technology.cfg`; the
edits in the old `123Technology.cfg` were not applied until they were moved over on
2026-11-19 (see [config-tweaks.md](./config-tweaks.md#balance-edits-2026-11-03)). MyCTMLib adds JSON models for the redstone
torch, repeater and comparator and renames a config node (`mc` to `minecraft`); the agent's
table was re-keyed for two strings 123Technology moved between classes, and its one new
string is a log line, left untranslated. Old jars are in `backups/replaced-mods/2026-11-16/`.
Not launched yet.

**The 2026-11-17 update is on the client only, eight jars.** Side B, and legion got the
same eight later: YesSteveModel Unofficial 3.0, MIAOKATZE Core 0.2.21, GT-Miao-Blueprint
0.3.34, GT-Steam-Reborn 2.1.52, GT-Simple-Wireless-Network 2.1.39, Neo ECO AE Extension
7.3.13, GTNH Modernization Upgrade 0.3.6-alpha and AE2Things 1.3.4. The three Miao mods
require Core 0.2.20 or newer, and all four name 2.9.0 final. GT-Steam-Reborn adds
dimension-bound stone making and retires the legacy natural singularity item.
GT-Miao-Blueprint adds public library permissions, and its 103 new hard-coded Chinese
strings were added to the translation table; GT-Steam-Reborn and GT-Simple-Wireless-Network
only added version and log lines. **Twist 0.8.2 was tried and crashed world start with the
same Bottled Chaos null as 0.8.1, so Twist stays 0.8.0.** GTNH Modernization 0.3.6 is a
pre-release. Old jars are in `backups/replaced-mods/2026-11-17/`. The client reached the
main menu with the eight; a world still needs a launch after the Twist rollback.

**2026-11-18: EZMiner is now Omni Miner, the local fork `6.6-balanced.12`, client only so
far.** The source is still `~/Projects/ezminer-balanced`; the jar is
`mods/omniminer-6.6-balanced.12.jar` (replaced by `.13` below), and upstream's jar is
disabled beside it as `EZMiner-6.6.jar.bak-2026-11-17.disabled`. The mod id is `omniminer`, so
its configs moved to `config/omniminer/omniminer.cfg` and `omniminer/omniminer_server.cfg`,
copied from the EZMiner files. Blast is gone, leaving Chain and Special; the mode key
cycles those two and the packet carries three indices. Chains now pass only through a
tool's own blocks: pickaxe for stone and ores, shovel for dirt and sand, axe for wood,
and shears for leaves, wool, vines and webs. A mattock uses the shovel and axe lists
together. A scythe starts no chain because it already clears an area itself. Hammers,
excavators and lumber axes start no chain; empty hands, swords and the wrong tool for
the target block are refused with the no-tool message, while a held axe still fells
trees through the tree founder. The founder now uses a 4-block horizontal radius (2..16,
`Axe Tree Radius`) and up to 32 blocks vertically, so it fells one tree instead of the
forest, and it treats leaves as part of the tree, so a branch log behind leaf layers is
still felled; leaves never trip `stopOnUnbreakable`. Shears use tier 1. Each family has an extra-blocks and a blocked-blocks
list under `tools { }`, one entry per block type so it covers every metadata variant; the OP
server tab opens a NEI-style editor per family with icons,
a search box, hover name and id, right-click removal and a list reset. Every config row
shows its full help text and action on hover, and a hovered `R` explains the reset. The unbound
`Add Block to Tool List` key adds the block under the cursor or the NEI item under the
mouse (Shift removes). The server allows that only for OPs, a cheats-enabled
single-player world, or the server-owner list. The GUI cycles named options instead of
numbered fields, every row has an `R` reset button, and Block Swap's preview now shows
every matching block in the swap radius instead of a connected chain.
`stopOnUnbreakable` and `fireBreakEvent` stay true, `smallRadius=1`,
`addExhaustion=0.01`, `breakPerTick=128`, and the tier table is unchanged. Side B, so
legion has the same jar and no `EZMiner` jar: the mod id
changed, so a client without it is rejected by a server that still has EZMiner.
Omni Miner is warpledge's own fork and takes upstream EZMiner changes only when needed
(crash, 2.9 or pack fixes). `mod-sources.json` tracks upstream as a parked `EZMiner`
entry with `lastTried` 6.6, so a new EZMiner release shows up for review.

**2026-11-18, later: Omni Miner `6.6-balanced.13` (fork commit `c83b3f5`), client only.**
The jar is `mods/omniminer-6.6-balanced.13.jar`; the test builds sit beside it as
`omniminer-6.6-balanced.13-pre{2,3,4}.jar.disabled`. What changed from `.12`, tested in game:

- **Built-in lists:** each tool's defaults come from the ore dictionary and block types
  instead of material, which had let GT machines, casings, chests and glass in. Pickaxe:
  ores and natural stone (GT granites, basalt, marble, cobble, netherrack, end stone,
  obsidian, sandstone, hardened clay). Shovel: dirt, grass, sand, gravel, clay, snow.
  Axe: logs and huge mushrooms. Shears: leaves, vines, webs, wool. Blocks with a tile
  entity (ores aside) and crafted shapes (bricks, slabs, stairs, storage blocks) never
  chain. `/omniminer dumplists` writes every family's effective list to
  `config/omniminer/default-lists.txt`.
- **Exact variants:** an entry is `mod:name@damage`, one variant, so adding one GT casing
  no longer adds all its siblings; a bare `mod:name` still covers every variant. The
  editor shows one icon per variant and has a fifth tab, Hand.
- **Trees:** the axe fills one connected tree up to 4 blocks sideways (2..4), walks up to
  2 leaves in a row to reach branches but never breaks them, and takes up to
  `logBlockLimit` (1024) logs of the clicked kind. Lumber axes don't fell, and the axe
  blocked list applies.
- **Empty hand:** clears up to 16 tall grass, ferns, flowers, double plants and dead bushes
  within 8 blocks; anything else with an empty hand still refuses.
- **Defaults** now match warpledge's settings: Minesweeper and Sudoku on, wave HUD
  animation, full-inventory smart tool switch, 0.1 s probe cooldowns, prospect probe 3600 s.
  The probe settings had been saved with category and key swapped; they now sit in
  `general` and the old sections are migrated away.
- **Settings screen:** client tab Preview, HUD, Controls, Smart Tool Switch; server tab
  Modes, Tool Tiers, Tool Block Lists, Mining, Tree Felling, Block Swap, Item Collection,
  Performance, Stability. New HUD Text Size (50 to 150%, default 75%).
- **Fixes:** block variants use `getDamageValue`, so a dedicated server matches blocks the
  way clients do; a world reloads its own server config, so a remote server's lists and
  tiers no longer leak into single player; tier limits are capped by `bigRadius` and
  `blockLimit`; list edits reach every player and stop at 32000 characters; a mouse-bound
  tool list key no longer crashes the client; GT electric snips count as shears.

Still open in the fork: cached chain mode (off) skips the tool gate, the GT toolbox is
resolved by reflection per block off the main thread, and Witchery vampires lost
bare-hand chaining.

**2026-11-26: test build `6.6-balanced.15-pre3`, client only.** The jar is
`mods/omniminer-6.6-balanced.15-pre3.jar`; pre2 sits beside it as `.disabled`. It carries the
in-progress mode groups (Mining, Farming, Games, Building), chain effects and per-mode
ranges. The chain key now reads the keyboard and mouse directly instead of its key binding:
GTNH's Controlling treats the Shift+V `Next Mode` binding as replacing the plain V chain
binding while Shift is held, which stopped the chain, hid the HUD and let the wheel scroll
the hotbar instead of switching modes. With V held, Shift+scroll now steps the four groups,
Alt changes the radius and Ctrl the block count.

**2026-11-26, later: test build `6.6-balanced.15-pre5`, client only.** The jar is
`mods/omniminer-6.6-balanced.15-pre5.jar`; pre4 (a local-model attempt at the summaries,
replaced) sits beside it as `.disabled`. Changes, not yet tested in game:

- **Loot summaries are counted on the server.** Every mode ends with item icons and counts
  rising over the area: Mining and Farming `[icon] +N Name` (up to three lines), planting
  `+N` seeds, and Block Swap `[icon] N placed ⇄ [icon] N taken`. pre4 counted on the client
  by watching blocks change, which missed IC2 and CropsNH crops (harvested through their tile
  entity) and dropped a summary when the next harvest started. The HUD toast shows for Mining
  and Block Swap. New client switch: Floating Summary.
- **The item stream reaches you on long veins.** Its sprites were particles, and the game
  keeps 4000 per layer and drops the oldest, so the break wave pushed them out mid-flight.
  They're drawn on their own now.
- **Keys move to the mode key (V)**, read physically so Controlling's modifier bindings can't
  hide it: tap for the next mode, V+scroll for the mode, Shift+V+scroll for Basic/Fuzzy,
  Ctrl+V+scroll for the block count, Alt+V+scroll for the radius (1 to 16 in every mode with
  an area). Chain key + scroll does nothing. Tool tiers now cap only Mining's block count;
  the tier table lost its radius column.
- **Removed:** the Virtual Prospecting mode (mining an ore still adds its vein to
  VisualProspecting's map) and Smart Tool Switch. Tool Break Handoff stays and now picks the
  replacement tool itself. Crop Harvest and Planting share one Farming switch.
- **Settings:** Controls come first on the client tab; the server's Modes list follows the
  mode order with plain names, and the effect and range tooltips name the V combos.

**2026-11-26, later: test build `6.6-balanced.15-pre6`, client only.** The jar is
`mods/omniminer-6.6-balanced.15-pre6.jar`; pre5 sits beside it as `.disabled`. From testing
pre5 (the chain key here is V, the separate mode key was Page Down):

- **Controls live on the chain key.** While chaining, scroll changes the mode, Ctrl+scroll
  the block count and Alt+scroll the radius. The mode key and its tap are gone: the tap
  stepped the mode on release and got in the way. Basic/Fuzzy is the client setting Mining
  Match, default Fuzzy. The Lock Hotbar setting went too, since the wheel always belongs to
  the mode controls while chaining.
- **The floating summary shows what reached the inventory**, counted from the drop event
  (crushed ore, seeds and so on), falling back to the block or crop when no drop came through
  it (IC2 and CropsNH crops spawn theirs directly). It rises over the block the chain started
  from instead of the middle of the vein, which could be off screen.
- **The item stream is removed**; the floating summary and the toast already show the loot.

**2026-11-26, later: test build `6.6-balanced.15-pre7`, client only.** The jar is
`mods/omniminer-6.6-balanced.15-pre7.jar`; pre6 sits beside it as `.disabled`. Not yet tested
in game. It adds a fifth mode, **Logistics**, for refuelling early machines without opening
their GUIs:

- Hold the chain key, sweep the crosshair over machines, let go. **Insert** spreads every
  stack in the inventory matching the held item evenly over them (a machine that's full or
  refuses passes its share to the others); **Extract** takes their outputs into the
  inventory, as far as it has room. Chain key + Shift + scroll switches Insert and Extract,
  and in Mining Basic and Fuzzy again; the Mining Match setting is gone, and both
  sub-modes are saved in the client config.
- **Machines it touches:** the GT coke oven (logs and other recipe inputs into slot 0,
  charcoal from slot 1), GT small boilers (valid fuel in, ash and empty containers out), GT
  single-block machines and vanilla furnaces (their own automation rules). Walls, casings,
  storage (chests, drawers, AE2 interfaces) and every other GT machine can't be picked.
  The coke oven needs a map because its automation rules accept any item into both slots
  from "no side" and let automation pull from both; small boilers because GT's config turns
  their automation off by default (checked in GT 5.09.54.265).
- **Safety:** the server re-checks reach (18 blocks), land claims and the machine for each
  pick, counts a multiblock once, takes items from the player before offering them, and
  returns or drops whatever a machine doesn't accept. A count mismatch is logged.
- **Visuals:** a white outline on the machine under the crosshair, a snap-in pulsing box per
  pick (cyan Insert, amber Extract, or the preview's rainbow and gradient styles) with a
  rising click and particles, a line through the picks in order, a numbered label with each
  machine's share, and a HUD count. On release each machine flashes green with `+N`/`−N` or
  red with why, then the summary (`[icon] 640 → 10 machines`, or the outputs taken) and the
  HUD toast.

**2026-11-26, later: test build `6.6-balanced.15-pre8`, renamed Omni Hand, client only.** The
jar is `mods/omnihand-6.6-balanced.15-pre8.jar` (the build still names it `omniminer-…`);
pre7 sits beside it as `.disabled`. pre7 worked on coke ovens, small boilers and furnaces
(fuel into the bottom slot). The mod is now called **Omni Hand**, since it farms, builds and
moves items too; the mod id `omniminer`, config file, keybinds and Block Swap's placed-block
records are unchanged. Not yet tested in game:

- **Furnace:** surplus fuel no longer spills into the smelting slot. Fuel goes only to the
  fuel slot and smeltables only to the input; logs (both) follow the face, top smelts.
- **GT small boilers:** water cells and buckets go into the water slot as well as fuel.
- **GT buses:** input buses (steam and compressed too) take Insert, output buses give
  Extract, through their own rules, so every bus-fed multiblock works, large boilers
  included. ME and debug buses can't be picked, and a bus can only be picked in the
  direction it works.
- **EnderIO:** Stirling Generator, Alloy Smelter and SAG Mill, through their own rules
  (input slots in, output slots out, faces disabled in their IO config respected; checked
  in EnderIO 2.10.51). Buffers and other EnderIO storage can't be picked.
- **Amounts:** in Logistics, chain key + Ctrl + scroll sets the most per machine (8 to 256
  or all of it), chain key + Alt + scroll switches add and top up (fill each machine to the
  amount, counting what's inside). The share labels and the HUD show it; it's saved.
- **Sounds:** a positional pop per machine as the result arrives, one after another, rising
  for Insert and falling for Extract, a thud for a machine that took nothing. New client
  setting: Logistics Sounds.

**2026-11-26, later: test build `6.6-balanced.15-pre9`, client only.** The jar is
`mods/omnihand-6.6-balanced.15-pre9.jar`; pre8 sits beside it as `.disabled`. pre8 worked in
game. Not yet tested in game:

- **Block Swap is a building tool now.** The player-placed rule is gone (its tracking and
  setting removed; the old `EZMiner_PlayerPlacedBlocks` world data is left unused). Instead
  it never swaps ores, unbreakable blocks, fluids, blocks harder than the new server setting
  Block Swap Max Hardness (10: stone, bricks and iron blocks yes, obsidian no) or blocks with
  a tile entity, except GT cables and pipes. The old block comes back as itself.
- **Five sub-modes** on chain key + Shift + scroll: **Area** (as before), **Surface** (the
  connected same block on the clicked face's plane whose face is open, so a floor stays a
  floor), **Paint** (drag across blocks; Alt brush 1×1/3×3/5×5, Ctrl same block only),
  **Line** (two points; Alt spacing 0-9 for lights every few blocks, Ctrl snap to axis) and
  **Shape** (a rectangle or circle on a face; Ctrl pattern Fill/Border/Grid/Checker/Ring/
  Disc, Alt spacing). Paint, Line and Shape swap on release.
- **Visuals:** ghosts of the held block over what will swap, dotted outlines on cells the
  spacing skips, red on refused ones, a guide line or rectangle or circle, in-world length,
  size, radius, gap and shortfall labels, and a ring wave on every swap (old block crumbles,
  new one pops in).
- **HUD:** every mode and every sub-mode of the current one as chips in the mode's colour
  (Mining gold, Farming green, Games pink, Building aqua, Logistics orange), and small key
  tags (`scroll`, `⇧ scroll`, `Ctrl`, `Alt`) beside what they change.
- **Sounds:** one sound per Logistics drag and per Block Swap instead of one per machine or
  block; the setting is now called Result Sounds.

**2026-11-26, later: `6.6-balanced.15-pre10`, a crash fix.** pre9 let Paint place a ring
of GT machines; wrenching one off crashed the game (server crash report
`crash-2026-11-26_07.29.35-server.txt`): Block Swap placed them without an owner, and GT's
`GTPowerfailTracker.getMachineOwner` throws a NullPointerException in
`MTEMultiBlockBase.onRemoval` when a multiblock has none. Reloading the world in the same
game session then hung on "loading world": the crashed server left GT's server-tick lock
(`GTProxy.onServerTickEvent`) held, so a full game restart is needed after such a crash.
pre10 (jar `mods/omnihand-6.6-balanced.15-pre10.jar`, pre9 `.disabled`):

- Block Swap refuses a held block with a tile entity (machines, chests); GT cables and pipes
  still swap, and the GT blocks it places now get the player as owner.
- Breaking an ownerless GT machine first gives it the breaking player as owner, so the
  machines pre9 placed can be wrenched or mined off without the crash.

**2026-11-26, later: test build `6.6-balanced.15-pre11`, client only.** The jar is
`mods/omnihand-6.6-balanced.15-pre11.jar`; pre10 sits beside it as `.disabled`. pre10 is
committed and tagged `6.6-balanced.15-pre10` in the fork. This is phase 1 of the menu, Build
mode and Guides plan (design picks: the "Omni Hand Menu Picks" artifact). Not yet tested in
game:

- **Mode menu:** hold Left Alt (new keybind Mode Menu) for a ring of modes, the hovered mode's
  sub-modes fanning out beside it, its settings on the left (block count and radius, brush,
  spacing, snap, pattern, Logistics amount and top-up) and Settings on the right. Clicking
  applies and keeps the menu open; letting go applies what's under the cursor; 1 to 7 pick a
  mode; Esc closes. A soft click plays on hover (client setting Menu Hover Sounds). IC2's
  "ALT Key" is also Left Alt, so its Alt combos open the menu too; rebind one of them if
  that gets in the way.
- **Swap is its own mode** (periwinkle), split from Building, and runs on **right-click with a
  block in hand** instead of the chain key: Area and Surface on a click, Paint, Line and Shape
  while right-click is held, swapping on release. The Area and Surface preview shows whenever
  Swap is ready. Clicking the menu's centre (or "Block modes on/off") turns block modes off
  so a held block places normally.
- Building (aqua) and Guide (violet) are in the mode list but hidden until their phases land.
- Chain key + scroll still changes modes and settings as before.
- Fix: non-block items in hand no longer count as placeable for Block Swap.

pre11's menu worked in game. **pre12** (jar `omnihand-6.6-balanced.15-pre12.jar`, committed in
the fork as `c14c564`) swaps the menu's item icons for the line-drawn ones from the design
mockup, rebuilds the HUD as a panel in the menu's look (mode and sub-mode, the menu's
settings, live figures and the limit, no key tags or brand animation; new client setting HUD
Shows: while in use or always), restyles the settings and tool block list screens to match,
and removes the inventory settings button (the menu's Settings opens the same screen). Not
yet tested in game.

**2026-11-26, later: test build `6.6-balanced.15-pre13`, client only, with Building.** The jar
is `mods/omnihand-6.6-balanced.15-pre13.jar`; pre12 sits beside it as `.disabled`. Phase 2 of
the plan, not committed in the fork until it's tested. Not yet tested in game:

- **Building** (aqua) is a mode: hold a block, right-click and drag the base, let go; shapes
  with a height then follow the cursor up or down until the next right-click. Left-click
  cancels. Fourteen shapes: Single, Line, Wall, Floor, Cube, Diagonal Line, Diagonal Wall,
  Slope, Circle, Cylinder, Sphere, Pyramid, Cone and Terrain, each with its options in the
  menu (filling, thickness, start point, raised edge, terrain type and edges), plus Hotbar
  palette (on/off) and Replace (air only, air and blocks, blocks only).
- **Preview:** ghosts of the held block, aqua outlines, dotted red cells it will skip, solid
  red past what the inventory holds, and size, count and shortfall floating above. The HUD
  shows the step, the count against the blocks carried, and a placing bar.
- **Placing:** the server rebuilds the shape from the points, places 64 blocks a tick (server
  setting Build Blocks Per Tick), through each block's own item placement and Forge's place
  event, so claims can block it. Replaced blocks come back to the inventory. A pop per block
  with rising pitch as it lands.
- **Undo and redo:** Ctrl+Z and Ctrl+Y (rebindable) or the menu's buttons, 50 steps per player
  (server setting Build Undo Steps), for Building and Swap. Survival undo gives blocks back.
- **Reach Upgrades I to III:** assembler recipes with LV, MV and HV sensors, emitters,
  circuits and plates (each needs the one before); right-click to learn. Caps per tier: 32,
  128, 512 and 2048 blocks (server setting Build Max Blocks), 8, 16, 32 and 64 per side,
  reach 5, 16, 32 and 48. Creative gets the top tier.
- Not in this build: slab merging and the offhand replace filter (1.7.10 has no offhand);
  modifiers, backpack and AE2 sources and breaking in shapes are phase 3. Effortless
  Building Gadgets stays installed until Building is tested.

pre13 worked in game (undo, upgrades and every check passed) and is committed in the fork as
`420db91`.

**2026-11-26, later: test build `6.6-balanced.15-pre14`, client only, a usability batch.** The
jar is `mods/omnihand-6.6-balanced.15-pre14.jar`; pre13 sits beside it as `.disabled`. Not
committed in the fork until it's tested. Not yet tested in game:

- **Click to place:** Building goes click, click (and a third click for the height); Swap
  Paint, Line and Shape go click to start, click to swap. Left-click or another item in hand
  cancels.
- **Wheel:** a mode or sub-mode takes focus after resting on it 0.3 s, so crossing the wheel
  to the panel changes nothing; letting go of Alt applies only a rested-on one. Chain key +
  scroll is gone (the wheel is the hotbar again); the chain key itself stays for Mining.
- **Limits:** Building flat at 32768 blocks and 256 per side (server settings Build Max Blocks
  and Build Max Per Side); Reach Upgrades set only reach: 8, 24, 48 and 96. Previews past
  4096 cells outline the outer edges only, with ghosts on the nearest 1024. Swap up to 2048
  blocks. Fresh configs double vein mining's block counts (menu 1024, server 2048, tiers 32 to
  1024; radius stays 16), axe radius 16 and 8192 blocks, Farming radius up to 32 and 128
  plants. Food cost 0.
- **Sliders:** the menu's ranges and spacing are notched sliders (Shift drags freely); the
  settings screen's tier, Swap, farming and axe numbers too (Shift-click types a value).
- **HUD cards** under the HUD panel replace feature chat messages (red for refusals; the idle
  countdown updates one card); summaries for mining, farming, planting, Swap, Logistics and
  Build. Commands still answer in chat.
- **Removed:** Show Completion Message, Hide IGI HUD, and the cached chain sub-modes (a saved
  Cached or Cached Fuzzy loads as Basic or Fuzzy).
- **HUD position screen** shows the real panel with sample lines; drag it anywhere.
- **Effects** (picked on the Omni Hand Effect Picks page,
  https://claude.ai/artifact/TEg5qSSuSQ694vn1nZp2Zr): render style 5 Pulse Wave, the new
  default (existing configs move to it once): the vein's outer edges in the mode colour, a
  ring rippling from the aimed block, corner brackets and the block count. Broken blocks
  crumble (shrink and sink over 150 ms, at most 512 a frame). Item pull (client setting, on):
  icons streak from each broken block to you, with a running "+N" above the hotbar. The
  server sends what each chain tick broke (new packet), so every chain plays them while the
  key stays held; cubes and icons take the world's light, so they aren't full bright in caves
  or under shaders (fixed in a rebuild of the same jar after the first test).
- **Drops** now reach the player once a tick while the chain runs, instead of waiting for the
  chain key to be let go; XP still comes at the chain's end.
- Packet IDs shifted (the cached-chain packet went), so client and server need the same jar.

**2026-11-26, later: test build `6.6-balanced.15-pre15`, client only, phase 3 of Building.**
Built on the untested pre14 code. The jar is `mods/omnihand-6.6-balanced.15-pre15.jar`;
pre14 sits beside it as `.disabled`. Not committed in the fork, not yet tested in game. Visual
picks are on the "Omni Hand Modifier Picks" page, https://claude.ai/artifact/Nj4p8Y5ivMz6my8tPeTYrG.

- **Modifiers:** Mirror, Array and Radial buttons in the menu's action column while Building
  has focus; each one's rows sit under the shape's settings (the panel scrolls with the
  wheel when it's taller than the screen). Mirror copies across any of X, Y and Z; the plane
  sits on the point's edge (copies meet) or through its middle (they share a row). Radial
  makes 3 to 16 turned copies around Y, X or Z, with no holes at odd angles. Array repeats
  the result at an X/Y/Z offset (-64 to 64) up to 100 times. All three combine, in that
  order. Planes and the radial centre go through the shape's first point, or the block under
  the crosshair after "Set here". Stairs, slabs and logs flip and turn with their copy.
  Copies stay within twice the per-side cap of that point. The preview draws the plane as a
  faint gridded sheet, the radial centre as a three-axis cross with slice lines, and the
  label counts copies.
- **Block sources:** Building and Swap take from the inventory, then backpacks carried or
  worn (Eydamos, Adventure, Forestry), then an AE2 wireless terminal in the inventory or a
  Baubles slot (in range, powered, 1 AE per block). The preview asks the server for that
  total every 2 s (new packets), so backpack and AE2 blocks count toward "needed".
- **Break in shapes:** a tool in hand in Building mode sets the shape's points with
  left-clicks (right-click cancels) and breaks the cells with the tool: durability per
  block, drops at the player each tick with the crumble and item pull, undo puts blocks
  back (survival undo costs the block itself, as for placing). Skipped: blocks the tool
  can't harvest, every tile entity, ores, fluids. Preview: red outline and tint, skipped
  cells dotted grey. While a tool is in hand in Building mode, left-click never mines
  normally.
- **Merge slabs:** a slab placed on the same single slab makes the double slab, in any
  replace mode.
- **Machines:** placing and Swap already refused tile entities (GT cables and pipes aside);
  breaking refuses all of them.
- Two packets added at the end, so client and server still need the same jar.

pre15 worked in game; pre14 and pre15 are committed together in the fork as `6352784`.

**2026-11-26, later: test build `6.6-balanced.15-pre16`, client only, Guides (phase 4).** The
jar is `mods/omnihand-6.6-balanced.15-pre16.jar`; pre15 sits beside it as `.disabled`. Not
committed in the fork, not yet tested in game. The look follows the "Omni Hand Menu Picks"
page.

- **Guide mode** is now in the Alt menu (violet), with four sub-modes. **New:** pick a shape
  (any but Single), its options and a colour, then set its points with an empty hand like a
  build. **Move:** nudge the selected guide by 1, 4 or 16, turn it 90°, flip it across X or
  Z, re-anchor it at the block you look at, lock it. **Guides:** every team guide in this
  dimension, nearest first, to select or hide (hiding is only on your screen); the selected
  one's colour, placement mode, "Build it with held block" and Delete; then the look
  settings. **Presets:** save the selected guide's shape, drop a preset where you look, or
  delete one.
- **Saved on the server** in the overworld's `data/omnihand_guides.dat`, per ServerUtilities
  team (or per player without one). Anyone on the team can change any guide; a locked one
  can't be moved, turned, flipped, re-anchored or deleted. At most 64 per team (server
  setting Guide Max Per Team); each one within the Building caps and your reach when set.
  The whole list goes to every member online after each change, and on login.
- **Look** (client settings in the Guides panel): outer edges with a faint tint on the
  faces, lines behind blocks dimmed, the layer being built bright and the rest faint, a
  cell's outline gone once a block is in it, each guide in its own colour (violet, aqua,
  gold, green, white). Alternatives: edges only or a box per cell; x-ray or hidden behind
  blocks; up to the current layer or all layers; placed cells green or not tracked; render
  distance 16 to 512 (default 128).
- **Extras:** an anchor box and short beam on each guide's first point (white when
  selected); red outlines where a block differs from the one most of the guide is built
  from; the HUD shows the selected (or nearest) guide's layer, placed of total and wrong
  blocks, then up to three more guides near you with their distance.
- **Placement mode** (per guide, off by default): with a block in hand in Guide mode near
  such a guide, right-click places into the open cell you aim at on the layer being built
  (vanilla placing is off there), and Shift+right-click fills the guide's open cells with
  the build animation. "Build it with held block" does the same fill from the menu.
- Not in this build: renaming guides (no text box in the menu; new guides take their
  shape's name). Guides carry no Mirror/Array/Radial copies.
- Two packets added at the end, so client and server need the same jar.

**2026-11-26, later: test build `6.6-balanced.15-pre17`, client only, Guide buttons.** The jar
is `mods/omnihand-6.6-balanced.15-pre17.jar`; pre16 sits beside it as `.disabled`. Not
committed in the fork, not yet tested in game. Picks from the "Omni Hand Guide Buttons" page
(https://claude.ai/artifact/TjrUBcNfxj4HQHitgMSztS): `where=actions, arrows=world,
select=both, step=chips, extras=[placeBtns,turn,lock,anchor]`.

- With Guide focused, the action column on the right (now wider for every mode) holds:
  Undo and Redo; Prev and Next (through the guides here, nearest first) and Pick aimed (the
  guide under the crosshair); Placing (the selected guide's placement mode, lit when on)
  and Fill; step 1, 4 or 16; an arrow pad in world directions (N, S, E, W) with up and
  down; Turn, Flip X, Flip Z; Anchor here; Lock; then block modes and Settings. Buttons for
  the selected guide dim while none is selected.
- The Move panel keeps only the selected guide's name and colour; the Guides panel keeps
  select and show/hide per guide, the colour, Delete and the look settings.

pre16 and pre17 worked in game; they're committed together in the fork as `a464936`. That
finishes Building's phases 3 and 4.

**2026-11-27: test build `6.6-balanced.15-pre18`, client only, menu redesign.** The jar is
`mods/omnihand-6.6-balanced.15-pre18.jar` in the 2.9.2 instance; pre17 sits beside it as
`.disabled`. Not committed in the fork, not yet tested in game. Picks from the "Omni Hand
Menu Redesign" page (https://claude.ai/artifact/5Az4Dt8Lt72uHU2p3WAdUw): `layout=rail
density=thumb mods=cards prevKind=anim modeClick=browse hover=peek open=hold size=85
theme=wf accent=mode opacity=80 prevExtras=[thumbs,live,clicks,tooltip]
scrollExtras=[bar,gridScroll,drag,fade]`.

- The ring and fan are gone. The Alt menu is one window: mode tabs down the left, a card
  per sub-mode with a small isometric preview of what it does, and the settings of the one
  in use on the right. Building's cards end with Mirror, Array and Radial toggle cards.
  Building's previews come from the mod's own shape code, so they follow Filling,
  Thickness, Start point and the modifiers.
- Only clicks change anything: a tab opens its cards, a card switches to it, and letting
  go of Alt closes without applying. Hovering a card shows its name and description in the
  settings ("Previewing") and an animated preview with numbered click points beside the
  cursor. 1 to 7 open tabs.
- Undo, Redo, Block modes and Settings are keys in the title bar. Guide's buttons sit at
  the top of Move's and Guides' settings.
- The settings and the card grid scroll smoothly (about 140 ms), with a draggable
  scrollbar and faded edges.
- Size: the new client setting `menuScale` (50 to 150%, default 85; 100% is a 574×300
  GUI-pixel window), a slider in Settings, and Ctrl + scroll in the menu.
- Every Omni Hand screen uses Wayfarer's Map's Graphite colours (from its `Theme` class,
  0.0.26) drawn flat like Craft Chain's Flat theme, with 80% panels. The Settings screen's
  list scrolls smoothly too.

**2026-11-27, later: test build `6.6-balanced.15-pre19`, client only, Look panel.** The jar
is `mods/omnihand-6.6-balanced.15-pre19.jar` in the 2.9.2 instance; pre18 sits beside it as
`.disabled`. Built on the untested pre18 tree; neither is committed in the fork. Round-two
picks from the same page: `layout=rail density=thumb cols=3 mods=cards prevKind=anim
open=hold size=85 opacity=80 paneBg=0 dim=60 theme=wf prevExtras=[live,thumbs,big,clicks]
menuExtras=[tickSound,activeBadge,numberKeys,openAnim,limitLine,hint,rememberTab]`.

- A Look key in the title bar opens a 158-pixel panel on the right edge, at the game's own
  GUI scale; the menu re-centres in the space left. It holds every option of the menu's
  look, saved in the client config's `menulook` category: layout, card style and columns,
  preview style and extras, opening (hold, tap, either), what clicking a tab and hovering a
  card do, close after picking, reopen on last tab, theme (Graphite or Craft Chain Flat),
  mode or theme colour, size, panel opacity, settings background, dim, scrolling (smooth,
  glide, steps) and the extras. Presets: Full, Compact and three Mine slots with Save;
  Reset to defaults at the bottom.
- Layouts: Tabs and cards (pre18's window), Ring and cards (the ring centred, cards panel
  on its left, settings on its right) and Ring and fan (the ring centred with the sub-modes
  fanned round it, settings on its right).
- The settings background defaults to 0%: only the outline, chips, sliders and shadowed
  text are drawn over the world.
- `menuScale` and `menuHoverSounds` moved from the `Client` category into `menulook`
  (`size`, `hoverTicks`); the old keys are read once and removed.

**2026-11-27, later: test build `6.6-balanced.15-pre20`, client only, new Settings.** The jar
is `mods/omnihand-6.6-balanced.15-pre20.jar` in the 2.9.2 instance; pre19 sits beside it as
`.disabled`. Built on the untested pre18 and pre19 tree; none of the three is committed in
the fork.

- EZMiner's old settings screen (`EZMinerConfigGui`) is gone. Settings is now a 260-pixel
  panel in the Look panel's style, opened from the menu's Settings key; the mod list's
  Config button shows the same panel on its own screen. Look and Settings are shown one at a
  time, and while either is open the menu stays up after Alt is let go, so values can be
  typed.
- Client tab: Move the HUD first (comes back to the menu), chain activation, and Mode keys,
  one key per mode (1 to 7 by default, any key, Backspace clears), saved in `menulook` as
  `modeKey0` to `modeKey6`. Client changes save at once.
- Server tab (operators): the same sections and rows as before; changed rows get a dot and
  a reset key, and an "Apply to server" bar counts the changes and sends them in one packet.
- Look has two tabs: Menu (pre19's Look) and World, which took the world previews, the HUD
  (on, scale, when shown) and the effects out of Settings.
- Mode keys in the menu: a mode's key switches to its first sub-mode, and each further press
  steps to the next, wrapping (Alt+1, 1 is Mining Fuzzy). The highlight slides from the old
  card (or fan segment) to the new one with a short arrow, and the title bar shows
  `Mining · Fuzzy 2/2`.

**2026-11-29, last: test build `6.6-balanced.15-pre34`, batch 5 phase 5, both sides for
multiplayer.** The jar is `mods/omnihand-6.6-balanced.15-pre34.jar` in the 2.9.2 instance;
pre33 sits beside it as `.disabled`. Committed in the fork (`afe55d7`, not pushed), tested in
game on the Mega Bricked Blast Furnace. The build and AE changes run on the server, so a
multiplayer server needs
`~/Projects/ezminer-balanced/build/server-jar/omnihand-6.6-balanced.15-pre34.jar`. Picks from
the "Omni Hand Performance Picks" page (https://claude.ai/artifact/3q9s6qfwuVXDs2AHfAH9Yq).

- The multiblock hologram no longer costs FPS: the Mega Bricked Blast Furnace (5626 blocks)
  dropped the game to about 40 FPS and now shows no drop (about 0.11 ms a frame).
- The editor turns smoothly; it used to move with the 20 Hz tick.
- Multiblock settings: Draw distance (16 to 160 blocks, replaces "near blocks only") and
  Draw time (a HUD line). A machine finished while selected shows a "complete" card and is
  let go after 5 s.
- Building no longer stalls the server when short of an item; hatch 5 no longer counts as
  hatch 15.

**2026-11-29, later: test build `6.6-balanced.15-pre33`, batch 5 phase 4, both sides for
multiplayer.** The jar is `mods/omnihand-6.6-balanced.15-pre33.jar` in the 2.9.2 instance;
pre32 sits beside it as `.disabled`. Committed in the fork (`30a71f1`, not pushed), tested in
game on Railcraft coke ovens and the Mega Bricked Blast Furnace. Taking apart runs on the
server, so a multiplayer server needs
`~/Projects/ezminer-balanced/build/server-jar/omnihand-6.6-balanced.15-pre33.jar`. Picks from
the "Omni Hand Disassemble Picks" page (https://claude.ai/artifact/MyrAqyASZZBWKNVQLx7Uuj).

- Disassemble sub-mode: right-click the controller previews what comes out (red), hatches
  that stay because they hold items or fluid (amber, with an icon), blocks with no room (red
  cross) and wrong blocks (grey); the label and the Checklist widget's Returns list give the
  counts.
- Shift + right-click opens a confirm card with item icons and a 5 s countdown; a second
  Shift + right-click takes it apart top down. Blocks go to AE first, then the inventory; an
  item that fits nowhere stays built. The controller and the plan stay, so Build puts it back.
- Result card with what came back as icons and what stayed; break dust is a setting.

**2026-11-29: test build `6.6-balanced.15-pre32`, batch 5 phase 3, both sides for
multiplayer.** The jar is `mods/omnihand-6.6-balanced.15-pre32.jar` in the 2.9.2 instance;
pre31 sits beside it as `.disabled`. Committed in the fork (`ca8d199`, not pushed), tested
in game on a GTNL Large Steam Extruder and the Mega Bricked Blast Furnace. Picks and builds
of picked hatches run on the server, so a multiplayer server needs
`~/Projects/ezminer-balanced/build/server-jar/omnihand-6.6-balanced.15-pre32.jar`. Picks
from the "Omni Hand Editor Picks" (https://claude.ai/artifact/Ws7w5Y5ezU1hkb2qbc2DMQ) and
"Omni Hand Editor Panels" (https://claude.ai/artifact/79posNuPrzhnBfhfgEGaSE) pages.

- A full-screen 3D editor in the machine's real place (world dimmed): turn, pan, zoom, a
  layer slider and All / Missing / Special views. Opens from the Checklist widget, the
  Alt menu or a middle-click on the controller.
- Tier list per channel (glass and casings too), named at once and filtered to what you
  have; templates as a chip bar per machine type, with delete.
- Hatch picks: click any spot a hatch may go, pick from a list grouped by kind and mod
  (GTNL, Twist Space, Programmable Hatches and the rest) with type-to-search; R turns it,
  even a hatch placed by hand. The build places picks facing their way and moves a hatch
  on Shift + build. Option to put hatches on any block.
- Settings › Multiblock › Editor; Ctrl / Shift + scroll sizes widgets and sets their
  background.

**2026-11-28, later: test build `6.6-balanced.15-pre31`, batch 5 phase 2, both sides for
multiplayer.** The jar is `mods/omnihand-6.6-balanced.15-pre31.jar` in the 2.9.2 instance;
pre24 to pre28 and pre30 sit beside it as `.disabled`. Committed in the fork (`992c720`, not pushed),
tested in game on a Mega Bricked Blast Furnace (5626 blocks). Building runs on the server,
so a multiplayer server needs
`~/Projects/ezminer-balanced/build/server-jar/omnihand-6.6-balanced.15-pre31.jar`.

- In Multiblock Build, right-clicking the selected controller places every missing block
  you carry, in any order; Shift also swaps wrong blocks and checks the machine formed.
- GT's own build only places the hatches a machine requires, so the rest go on by hand:
  hold a hatch or bus, the hatch spots light up, right-click one and it replaces the
  casing, facing out of the machine.
- A label over the controller shows planning and building; no undo for multiblock builds.
- Server › Multiblock settings page; Checklist and Hologram widgets show only in Multiblock.

**2026-11-28, later: test builds `6.6-balanced.15-pre27` to `15-pre30`, batch 5 phase 1,
both sides for multiplayer.** The jar is `mods/omnihand-6.6-balanced.15-pre30.jar` in the
2.9.2 instance; pre24 to pre28 sit beside it as `.disabled` (pre29 never went in).
Committed in the fork (`1dff80c`, not pushed), tested in game. Plans are kept on the server,
so a multiplayer server needs the jar too; the server still runs pre17 and its copy is
`~/Projects/ezminer-balanced/build/server-jar/omnihand-6.6-balanced.15-pre30.jar`. Picks
from the "Omni Hand Hologram Picks" (https://claude.ai/artifact/URztddFTKkZyKBtwGgqLDm) and
"Omni Hand Settings Picks" (https://claude.ai/artifact/YRiAyc4h5Wc5k3fEKVd2xp) pages.

- Multiblock, a Logistics mode (mint, key 9) with Build and Disassemble: right-click a
  controller to plan it from the machine's own StructureLib build, with the tier that best
  matches what's already built. No block limit; planning runs a few ms a tick.
- The plan is stored on the server per controller and shared with the next player.
- Hologram: ghosts with outer faces only, one outline round each part of the missing
  shape, mint for blocks you carry and amber dashes for ones you don't, a faint copy
  through walls, hatch icons, the next-block pulse, distance fade and a progress label;
  every option is a Multiblock setting. Ctrl + scroll shows one layer.
- HUD checklist (short first, have / need, inv · pack · AE) plus Checklist and Hologram
  widgets; any widget can be pinned to the HUD, and the HUD panel stays up in the block
  modes by default ("In use + block modes").
- Settings became a category tree (General, Explore, Build, Logistics, Server) with a page
  per mode: its settings and effects, which settings the HUD shows, hidden sub-modes,
  colour, key and a reset, under a live preview of what the settings change.
- Placing comes in phase 2 (15-pre31).

**2026-11-28, later: test build `6.6-balanced.15-pre26`, batch 5 phase 0.** The jar is
`mods/omnihand-6.6-balanced.15-pre26.jar` in the 2.9.2 instance; pre25 sits beside it as
`.disabled`. Committed in the fork (`199f9a5`), tested in game. Measure needs the jar on a
multiplayer server too: an older server ignores the switch to it. Picks from the "Omni
Hand View Picks" page, https://claude.ai/artifact/CXuMCKSjE5aQkbjwp1pY53.

- The World / Building / Extras sets became three views: Explore (Mining, Farming,
  Games), Build (Building, Swap, Guides, Measure) and Logistics (Logistics, Pipes). A pill
  over the menu switches them; Alt+X steps, scrolling over the pill changes view, and
  hovering another view lists its modes. Alt opens on the view of the mode in use.
- Each view has its own layout, zen wheel and compact settings: Explore on the zen wheel
  showing only the main range (More shows the rest), Build and Logistics on tabs.
  Settings > Modes & keys has a View column in place of the Set column.
- Widgets: floating panels per view with a title bar, drag with snapping, fold, opacity
  and order, set in Settings > Menu > Views. Preview, Undo · Redo · Blocks, Mode info and
  Tapes ship; the multiblock checklist and editor will be Logistics widgets.
- Pipes left Swap and is its own Logistics mode (copper, key 8).
- Measure, a client-only tape measure (lime, key M): Line with a tick per block and
  dashed X/Y/Z legs, Box with W × H × D and volume, Path ended with Shift + right-click.
  Tapes follow the aim before the next click, show faintly through blocks, take
  Ctrl+Z / Ctrl+Y and are saved per world in `config/omnihand/tapes/`.

**2026-11-28, later: test build `6.6-balanced.15-pre25`, batch 4, both sides for
multiplayer.** The jar is `mods/omnihand-6.6-balanced.15-pre25.jar` in the 2.9.2 instance;
pre24 sits beside it as `.disabled`. Committed in the fork (`49d261a`), tested in game.
Singleplayer needs only this jar; the swap runs on the server, so a multiplayer server needs
it too, as Block Swap already did. Picks from the "Omni Hand Pipe Swap Picks" page,
https://claude.ai/artifact/S9cpNR6FFgbsaRHaKiXu1N. Checked against the pack's own jars:
gregtech 5.09.54.277, appliedenergistics2 rv3-beta-1104-GTNH and EnderIO 2.10.55.

- Swap's new Pipes sub-mode, after Area: hold a GT pipe or cable, an AE2 cable or an EnderIO
  conduit and right-click a run. Every pipe of that type connected to it becomes the held
  one, following only the sides it really links on, never a gap or a pipe that only
  touches. Shift + right-click swaps one. Its own limit, 64 to 8192 (default 4096), is set
  with Ctrl + scroll or the mode's slider.
- GT fluid pipes, item pipes, cables and wires keep covers, paint, owner, wrenched sides and
  blocked inputs; items in transit go to the player. Fluid carries over when the new pipe
  has the channels, room, heat resistance and gas proofing. With the Fluid check on (the
  default) a pipe that can't take its fluid is skipped; off, it keeps what fits and voids
  the rest.
- AE2 glass, covered, smart, dense and dense covered cables: a coloured cable in hand sets
  type and colour, a Fluix one keeps each cable's colour. Buses and terminals stay, and
  dense is refused under buses. AE2 rv3-beta-1104 throws for its unimplemented lumen
  cables, which crashed the first build; they're skipped now. The server follows the grid's
  connections, since a cable's own side list is often stale there.
- EnderIO conduits swap tier for tier inside their bundle through EnderIO's own replace,
  keeping each side's settings and the bundle's other conduits; a tank conduit with fluid
  in it is refused while the check is on.
- The preview is the new pipe's ghost with a pulse running out along the run, strong where
  blocks hide it and light in view. Pipes past the limit or the inventory show in red
  dashes, refused ones red with a cross, with arrows for the order, a label over the
  clicked pipe and HUD lines. A wave and a card with both pipes, what was left and the
  fluid kept follow the swap.
- Pipe swaps aren't on Undo, and the 8192 cap is fixed, with no server setting yet.

**2026-11-28, later: test build `6.6-balanced.15-pre24`, client only, batch 3.** The jar is
`mods/omnihand-6.6-balanced.15-pre24.jar` in the 2.9.2 instance; pre23 sits beside it as
`.disabled`. Committed in the fork (`9d1bb71`), tested in game. Picks from the "Omni Hand
Layout Picks" page, https://claude.ai/artifact/L8Mu5h9BiHvQGHNfnWA1VU, and round 2 on the
"Omni Hand Hotbar Picks" page, https://claude.ai/artifact/KXkQHoCWS8SngdtDEPmn4o, drawn
from a friend's side-hotbar mockup.

- Modes come in two sets, World (Mining, Farming, Logistics) and Building (Building, Swap,
  Guides), with Games under Extras. The wheel shows one set full size and the other folded
  small; clicking its centre or Alt + X switches to the other set's last mode with a short
  turn. Mode keys jump across sets, an Extras button under the wheel opens Games, and
  right-clicking the centre opens Settings. Settings > Mode keys has a Set column, and the
  HUD's mode bar names the set.
- Zen view (a Look switch, or Alt + Z): the wheel alone with a slim bar of Undo, Redo, Look
  and Settings icons. Resting on a mode or card slides its settings panel out; Pin keeps it.
- The hotbar menu is the Alt menu's third layout: a Graphite bar left of the hotbar with a
  slot per mode of the set, Extras, a set slot and Settings. A click raises the mode's
  sub-modes as tiles showing their animated previews, names flying out beside them; mode
  keys work as on the wheel. Right-click (or middle-click, or an Alt + key, set in Modes &
  keys) and gear buttons open the mode's settings panel beside the bar.
- Ring + cards is gone; looks that used it get the wheel.
- Look and Settings are one window with colour-coded categories down the left (Menu, Modes
  & keys, HUD, Hotbar menu, World & effects, Server), a search box, dots that reset a
  setting to its default, and it reopens on the last category. The Hotbar menu category
  shows the bar live on screen to drag; the HUD category shows the HUD live.
- The HUD editor has its own settings panel (size, opacity, when it shows, parts, position
  reset), applied to the live HUD.

**2026-11-28, later: test build `6.6-balanced.15-pre23`, client only, batch 2 follow-up.**
The jar is `mods/omnihand-6.6-balanced.15-pre23.jar` in the 2.9.2 instance; pre22 sits
beside it as `.disabled`. Committed in the fork (`53b2b5e`), tested in game. Picks from the
"Omni Hand HUD Picks" page, https://claude.ai/artifact/JH1qn3Damc5m7NHuKKExa9.

- The HUD is three boxes a small gap apart: a fixed 48 px square with the mode's animated
  preview, a Graphite info panel with a coloured pip per line, and, while the chain key is
  held, a tab bar of the cycle's modes with the full sub-mode list unfolding under the
  current tab. The colour band on top is gone and the mouse-wheel tags are dimmer.
- Sizes, the tab highlight, the bar and the list ease instead of snapping; the info panel
  doesn't shrink while the key is held, so the bar stays put between modes.
- The Look panel's HUD section switches each part on or off (`hudParts`). The cycle now
  follows only the Cycle box, so a mode can be off the Alt menu and still in the cycle.

**2026-11-28: test build `6.6-balanced.15-pre22`, client only, batch 2.** The jar is
`mods/omnihand-6.6-balanced.15-pre22.jar` in the 2.9.2 instance; pre21 sits beside it as
`.disabled`. Committed in the fork (`61a066a`); items 5 and 8 of
`docs/todo/omni-hand-batches.md`, tested in game. Picks from the "Omni Hand Quick Cycle
Picks" page, https://claude.ai/artifact/QZtpU2HcykpRBXkW6YYADA.

- The menu's mode previews match the planned ones in the "Omni Hand Menu Redesign" page:
  Farming's ripe crops turn into replanted ones, Games' mines get flags, every block face is
  outlined back to front, and Mining Basic no longer pauses on an ore it never takes.
- Chain key + scroll cycles the modes ticked in Settings → Mode keys (`quickCycleModes`,
  Mining, Farming, Games and Logistics to start); Shift + scroll steps the sub-mode, Ctrl +
  scroll the main range, Ctrl + Shift + scroll the radius. Alt stays with the menu.
- While the chain key is held the HUD shows the cycle strip with mouse-wheel tags and the
  mode's animated preview; HUD size and opacity (`hudOpacity`) are sliders in the Look
  panel, and HUD move mode takes Ctrl + scroll (size) and Shift + scroll (opacity).

**2026-11-27, later: test build `6.6-balanced.15-pre21`, client only, batch 1 fixes.** The
jar is `mods/omnihand-6.6-balanced.15-pre21.jar` in the 2.9.2 instance; pre20 sits beside it
as `.disabled`. Committed in the fork with pre18 to pre20 (`1f92759`); items 3, 4, 6, 7, 9,
10 and 11 of `docs/todo/omni-hand-batches.md`, tested in game except the last addition.

- Two mode keys pressed together no longer crash the menu; a mode key now shows the new
  sub-mode in the big preview, and clicking a tab or pressing its key lands on the mode's
  last sub-mode (`tabClickSwitches`, on, replaces `tabSwitchesMode`).
- The wheel and tabs show each mode's bound key; the previews' click points are dots.
- Block Swap had no player-placed guard left; its refusal now names the reason (ore,
  hardness, tile entity, fluid, claim or spawn protection).
- Building reach is 16 without an upgrade and 24, 32 and 48 with one (was 8, 24, 48, 96); a
  red dotted box and an "Out of reach" HUD line mark a target past it.
- Settings → Mode keys reorders the modes (`modeOrder`) and hides or shows each one
  (`modeHidden`, untested in game); "Keys 1–7 down the list" rebinds in that order.

**2026-11-20: eleven updates, on the client and eclipse's debug server.** MIAOKATZE
Core 0.2.29 (faster NEI structure previews, inline tooltip pin and tier controls),
GT-Steam-Reborn 2.1.67 and GT-Simple-Wireless-Network 2.1.44 (both need Core 0.2.29),
GT-Miao-Blueprint 0.3.39, Programmable Hatches 0.2.1p9-beta (Crafting Dumper stall with
essentia patterns, GT-Never-Reset startup crash), AE2Things 1.3.7 (cell content display),
ThinkTech 0.3.4 (catalyst detection), YesSteveModel Unofficial 3.1 (settings fix), GTNH
Modernization Upgrade 0.3.8-alpha (Portal Projector, BuildCraft work ranges), MyCTMLib
1.4.7-290 and Dashboard 1.0.23 (elements avoid overlapping). The four Miao mods name 2.9.0
final in their releases and Modernization's jar names 2.9.0; the rest are proven only by a
launch. All but MyCTMLib and Dashboard are side B; legion got them the same day (entry below).
GT-Steam-Reborn's two new Cluster Performance page strings are in the translation table;
its and Wireless's other new strings are version and log lines. Old jars are in
`backups/replaced-mods/2026-11-20/`.

**2026-11-18: five more updates, on the client only.** MIAOKATZE Core 0.2.22 (tooltip
fix for unregistered items), GT-Miao-Blueprint 0.3.37 (immediate controller preview,
decoration vouchers, AE orders from the controller review, Escape and reopen fixes),
GT:NH Processing+ 0.2.6.1-alpha (Twist Space compat, textures on two machines, updated
block requirements on every multi), AE2Things 1.3.5 (config rewritten with a GUI,
universal baubles slots for the 2-in-1 and backpack terminals) and Better Foliage 2.0.1
(FalseTweaks crash fix, short grass no longer clips modded blocks). Core, Blueprint and
Processing+ name 2.9.0 in their releases; AE2Things and Better Foliage are proven only by
a launch. The first four are side B; legion got them later. Blueprint's 10 new
strings are in the translation table. Old jars are in `backups/replaced-mods/2026-11-18/`.

**2026-11-20: nine updates, on the legion server.** The same nine side B jars eclipse got
that day (entry above), so legion matches it: MIAOKATZE Core 0.2.29, GT-Miao-Blueprint 0.3.39,
GT-Steam-Reborn 2.1.67, GT-Simple-Wireless-Network 2.1.44, Programmable Hatches
0.2.1p9-beta, AE2Things 1.3.7, ThinkTech 0.3.4, YesSteveModel Unofficial 3.1 and GTNH
Modernization Upgrade 0.3.8-alpha. GTSWN 2.1.44 needs Core 0.2.29 or newer, and all four
Miao mods name 2.9.0 final. Programmable Hatches p8 fixes a server start crash with
GT-Never-Reset; p9 fixes Crafting Dumper orders stalling on mixed item and essentia
patterns. GTNH Modernization 0.3.7 and 0.3.8 are pre-releases (Portal Projector,
BuildCraft work ranges). The other five are proven only by a launch. Twist stays 0.8.0:
0.8.2's notes don't mention the Bottled Chaos null. Realistic World Gen 2 stays 2.1.2:
GTNewHorizons' 2.0.9 release is numbered below it. Old jars are in the server folder's
`backups/replaced-mods/2026-11-20/`. Not launched yet.

**2026-11-10: GTNL and GTNLLib were removed; Better Questing API went with them.** BQ API
was installed on 2026-11-01 for GTNL's quest lines, so it is unused now and its jar is gone
from `mods/`; the pack's BetterQuesting stays. GTNL's Steam Revolution machines (Cactus
Wonder, Steam Circuit Assembler, Steam Assembly Line) shortcut the steam age; the Cactus
Wonder alone outputs up to 32M L/s. The GTNL jars are in `backups/removed-mods/2026-11-10/`.
GTNL came back on 2026-11-18; see [GTNL, re-added](#gtnl-re-added-on-2026-11-18).

**ElytraMining, SharedProspecting and BetterLineBreak were removed on 2026-11-10;**
their jars are in `backups/removed-mods/2026-11-10/`. VisualProspecting 1.5.42 in 2.9.0
already shares within GTNHLib teams; SharedProspecting only bridged ServerUtilities teams.
BetterLineBreak only changes line breaks for non-alphabetic languages. GTIT was removed
with them, tried again on 2026-11-24, and removed the same day as too cheaty; see
[GT-Interesting-Thing, tried and removed](#gt-interesting-thing-tried-and-removed-on-2026-11-24).

**The 2026-11-06 update is on the client and the laptop server, and both sides must match to
join:** GTNLLib 1.1.4, 123Technology 2.2.1.1, EZMiner 6.3, Programmable Hatches 0.2.1p7-beta
and the five MIAOKATZE mods below. The server booted on them that evening and a client
joined it (server log); nothing's been tested past that.

**123Technology is back on its release.** Releases before 2.2.1 crash during init on 2.9.0
stable, so the set ran the build from
[PR #269](https://github.com/CallmeSHaobe/123Technology/pull/269), merged 2026-11-02, until
2.2.1.1. Use 2.2.1.1 rather than 2.2.1: with Twist loaded, 2.2.1 skips the recipes of two
multiblocks (fix for #277).

Twist's tracker had the matching startup-crash report (#1390, from 2026-11-01), and the
0.8.0 release caught up on 2026-11-02: its changelog lists PR #1386 and its tag sits 11
commits past that PR's head. `TwistSpaceTechnology-0.8.0.jar` replaced the PR build on
both sides and the server loads it. On a Twist update, reset `GregTech.lang` and `TwistSpaceTechnology.cfg` to avoid
config conflicts.

**0.8.1 (2026-11-08) crashes the server at world start on 2.9.0**, tried on the client on
2026-11-09. Its new Bottled Chaos recipes can't resolve thionyl chloride ("unresolved
intermediate input in route 150: thionylchloride"), since GT 5.09.54.265 makes it from
cells in the chemical reactor map, not as a fluid recipe.
`BottledChaosFakeRecipes.registerCredentialRecipes:203` then passes a null to `GTRecipeBuilder.itemInputs`, and
FML aborts the server-about-to-start event. A singleplayer client looks frozen on the
loading screen. Back on 0.8.0 with its own config and lang; the 0.8.1 jar and the files it
generated are in `backups/replaced-mods/2026-11-09/twist-0.8.1/`. Skip 0.8.1 until a
release fixes Bottled Chaos (PR #1361).

0.8.2 (2026-11-17) was tried on the client the same day and hit the same
`BottledChaosFakeRecipes.registerCredentialRecipes:203` null at world start, so it is
rolled back to 0.8.0. The 0.8.2 jar is in `backups/replaced-mods/2026-11-17/`. Do not
install 0.8.1 or 0.8.2 until Bottled Chaos is fixed.

## Installed on 2.9.0 only

These are not carried from 2.8.4; they went in on top of 2.9.0 on 2026-11-02, client and
server, and the server boots with all of them.

| Mod | Build | Side | Note |
| --- | --- | --- | --- |
| Waystones-X | 1.0.18 | B | [JackOfNoneTrades fork](https://github.com/JackOfNoneTrades/WaystonesFork) of BlayTheNinth's mod; 1.0.18 (2026-12-06) fixes a startup crash with Angelica shaders when Supernova is not installed, and 1.0.17 stops disconnects past 128 waystones and adds the `naming` config category; `config/waystones.cfg` sets `xpBaseCost=-1` |
| MIAOKATZE Core | 1.0.9 | B | required by the Miao mods below, on both sides; 1.0.9 (2026-12-16) names 2.9.0 to 2.9.3, pairs with GTMB 1.0.25, GTIT 2.1.50, GTSR 2.2.47 and GTSWN 2.2.10, adds tooltip controls and machine tooltip tables and charts, and resolves both getLastSubmittedId (Angelica 2.2.53+) and getLastSubmittedFrame; 1.0.3 (2026-12-06) added machine panel skins and seven instrument readout styles, and 1.0.4 shipped only as an asset of the GT-Miao-Blueprint release and was backwards compatible; GTSR 2.2.56 and GTSWN 2.2.12 still name 1.0.9 as their required Core |
| GT-Miao-Blueprint | 1.0.25 | B | Neko Blueprint Hologram Projector: blueprint, cut and demolition modes; 1.0.21 (2026-12-15) is a major update: older blueprint files still import, so keep the originals and back up the world before jumping several versions; construction and demolition and ME construction are reworked, public blueprints scrub owner and network details and block unsafe drops, and LHC previews and Traditional Chinese are added; 1.0.22 (2026-12-16) fixes LHC projection and construction on GT's machine update queue; 1.0.25 (2026-12-16) adds tooltip views and projector and move guides; names 2.9.0 to 2.9.3; needs Core 1.0.9 |
| GT-Steam-Reborn | 2.2.56 | B | steam industry, hubs and nodes, singularity tech, the Prosperity dimension, portable weapons, a BQ line; 2.2.40 (2026-12-15) is a major update that removes the old Steam-Powered Mineral Processing Logistics Engineering Cluster (empty its items and fluids first; back up the world and upgrade in stages), adds the Integrated Process Center, StructureLib previews and steam and dimension rebalancing; 2.2.42 (2026-12-16) adds 2.9.3 support and fixes pipeless steam vents and Withered Riverbed; 2.2.47 (2026-12-16) fixes steam tooltips, Mega Steam Turbine Array casings and bonuses, and hatch layouts; 2.2.56 (2026-12-18) adds NEI category groups, fuel fluid textures, a Crust Matter Aggregator rebalance and missing English tooltips, and fixes dedicated-server startup crashes, high memory use loading critical machines, a crash unloading linked singularities, structure checks on 24 machines, hatch and pipe layout conflicts, the boiler and entangler checks, shader singularity projections and a Mimetic Loom terminal crash; names 2.9.0 to 2.9.3; needs Core 1.0.9 |
| GT-Simple-Wireless-Network | 2.2.12 | B | wireless EU link nodes, monitors, ME quantum terminal; 2.2.2 (2026-12-15) stops auto-converting legacy standalone quantum nodes (load their chunks in an older version, check connections and save first; back up the world and upgrade in stages) and cuts idle-network cost; 2.2.3 (2026-12-16) adds 2.9.3 Matter Manipulator support; 2.2.10 (2026-12-16) adds tooltip views, matrix diagnostics and clears empty cached inputs that blocked assembly orders; 2.2.12 (2026-12-18) fixes idle Matrix Grouped Input Buses crashing on world reopen and truncation of the ×10/÷10 monitor labels; names 2.9.0 to 2.9.3; needs Core 1.0.9 |

All but Waystones come from [MIAOKATZE](https://github.com/MIAOKATZE) and are tagged
"for GTNH 2.9.0 stable". Their `en_US.lang` files are complete, so the in-game text is
English; the READMEs are Chinese. GT-Miao-Blueprint needs Applied Energistics and
StructureLib, GTSWN needs AE2, GTSR only GregTech. Since 2026-11-03
123Technology's overpowered recipes are off; the values are in
[config-tweaks.md](./config-tweaks.md#balance-edits-2026-11-03).

One more joined them later on 2026-11-02, client and server:

| Mod | Build | Side | Note |
| --- | --- | --- | --- |
| ThinkTech | 0.3.4 | B | chemistry and materials: briquettes, methane clathrate, catalysts, computing chips, explosives (PETN, HMX, HNIW), separation control cores; 0.3.4 fixes the general chemical factory missing catalysts; 0.3.3 fixes the implosion generator's power display and structure and the crucible recipes for Nichrome and Platinum |

TenkeiTech 1.1.0 was installed with it and removed the same day: it hands you an
"Useless Tools" staff on spawn with force kill, spawn eggs, area damage, bedrock mining
and time acceleration modes, and the AE automation it adds was not worth that. Its jar and
`config/tenkeitech.cfg` are gone from both sides and FML removed its items from the world.

Four client-side additions on 2026-11-02:

| Mod | Build | Side | Note |
| --- | --- | --- | --- |
| World Tooltips | 1.2.3-90 | C | floating tooltip over dropped items; shader-compatible continuation of GenuineSounds' mod; [source code](https://github.com/GTNotLeisure/WorldTooltipsContinuation) |
| MyCTMLib | 1.5.2-292 | C | connected-texture support for resource packs; 1.5.2-292 (2026-12-09) adds CTM face connection; 1.5.1-292 fixed the PBR inner seam, model and CTM PBR texture and Angelica CTM priority; 1.5.0-292 updated the license and redstone torch model and added Stellaris rocket models for tiers 1-4; 1.4.8 moved to GTNHLib 0.11.58 and NEI 2.8.175, the 2.9.1 pair. Unproven on 2.9.0's 0.11.54 and 2.8.171; client only |
| OmniOcular Unofficial | 1.7.2 | B | WAILA add-on showing machine internals; client full jar, server `-server.jar`; see the scripts note below |

World Tooltips moved from 1.2.3-87 to 1.2.3-90 on 2026-11-17. Builds 88 to 90 have no
Java changes: they move the mod to GTNHLib 0.11.52, NEI 2.8.155, FalsePatternLib 1.12.2
and the 2.9-era Gradle toolchain. The old jar is in `backups/replaced-mods/2026-11-17/`.
The source moved from kotmatross28729's repo to GTNotLeisure, and Modrinth still lists
1.2.3-87, so the update check reads GitHub now.

Fancy Block Particles 2.4.1 was removed again on 2026-11-17; see
[Dropped after testing](#dropped-after-testing).

Both PICO-8 GTNH 0.4.1 and Fission-Evolved 0.1.1 are parked. With either installed
alongside the other client mods the client fails before the main menu at GregTech's
post-init, and without them the same set boots. The report hides the real error behind
`Class bytes is null for net.minecraft.item.ItemBlock`, the same masked failure the pack
shows when a mod's init exception cannot be logged, so the mod names are the only signal.
The server's copies were removed too, so the two mod lists match. PICO-8 has no mixins and
finishes its own init; Fission's baseline is 2.9.0-beta-2, the oldest of the group. Both are
worth retrying after a report upstream and before the next pack update.

OmniOcular's labels come from XML scripts, and the Chinese pack the wiki links
([CCYF78/GTNH_OmniOcular](https://github.com/CCYF78/GTNH_OmniOcular)) is fully translated
into English in `config/OmniOcular/`, on both sides: all quoted Chinese strings, display
names and script output, 194 display names plus 111 single-quoted literals. The GT script
is named `GregTech5U.xml` so the mod does not drop its own older copy beside it. Two
Chinese leftovers are harmless: comments inside the XML, and `GregTech6.xml`, which only
fires for GregorianTech 6 blocks that GTNH does not have. A pack update will not refresh
these files, so new Chinese strings would need translating again. From 1.7.x the mod pulls
config from luomolhx/GTNH_OmniOcular on every launch (`gtnhConfigAutoUpdate`, on by
default): on 2026-11-10 it overwrote eight English scripts with Chinese ones, added
`GregTech5U-GTNH.xml` and blanked `GregTech5U.xml`, keeping the originals in
`config/OmniOcular/oo-backup/`. On 2026-11-15 the client got the English files back from
there, `gtnhConfigAutoUpdate=false`, and `forceUseClientXml=true` so a server's copy can't
override them; the upstream files are in `config/OmniOcular.upstream-zh-2026-11-10/`. The
server needs the same. 1.7.2 stalls on the config merge: its `TAG_BODY_REGEX` has an
unbounded lookbehind, so `escapeTagBodies` is quadratic, about 20 s at startup (35 s of the
client's 93 s load on 2026-12-05) and again on each server join. Upstream fixed it in
`fcecf96` (2026-10-17), not yet released. Until then `tools/ocularregex/build.sh` bounds the
lookbehind in the jar (same matches, 0.17 s); the client jar was patched on 2026-12-05, the
unpatched one is in `mods.bak-2026-12-05-omniocular-1.7.2-unpatched/`. Rerun it on a new
release that doesn't include `fcecf96`. The English scripts
came from the CCYF78 pack, which wrote line breaks as `"\\n"`; 1.7.x prints that
literally, so multi-line fields overlapped the next column. On 2026-11-20 every `"\\n"` in
`GregTech5U.xml`, `Avaritia.xml` and `AWWayofTime.xml` became `"\n"` (what the upstream
1.7.x scripts use) on both sides; the old files are in
`config/OmniOcular-before-newline-fix-2026-11-20.tar.gz`.

One mod written for this setup on 2026-11-04, client and server:

| Mod | Build | Side | Note |
| --- | --- | --- | --- |
| Omni Tweaks | 0.3.4 | B | Historical: merged into Omni Utilities by 16-pre8. Step height 1.0 (0.5 while sneaking), better ladder and vine climbing, and since 0.3.0 a trash slot with an auto-trash filter, recovery and a valuables check |

The merged Omni Utilities jar carries these features, so don't run a standalone Omni Tweaks
build beside it. The client's `omnitweaks-0.5.0-pre1.jar.disabled` is a leftover, and the
debug server's `omnitweaks-0.4.0-test.jar` was moved to
`backups/replaced-mods/2026-11-30/`.

It reimplements the wanted features of Keep Stepping and Better Climbing, neither of which
has a 1.7.10 build; no code comes from them. Its climbing mixin hooks
`EntityLivingBase.moveEntityWithHeading` and only acts on the client's own player. Holding
jump in a climbable climbs up, and looking down 45° or more descends instead of climbing
when walking into a ladder. Toggles and speeds are in `config/omnitweaks.cfg`. These
features passed in-game testing on 2026-11-04, under the mod's first name, Footwork. The
source is in `~/Projects/omni-tweaks`, a local git repo built with GTNH's ExampleMod
starter; the jar is `build/libs/omnitweaks-<version>.jar`. The features now live in
`~/Projects/ezminer-balanced`; the standalone fork is historical.

0.3.0 (2026-11-21, tag `0.3.0`) adds a trash slot that replaces Trash Slot 1.0.31,
reimplementing its behaviour with no code from it: drop a stack in, take the last one back,
Delete trashes the hovered stack and Shift+Delete every exact match in the main inventory.
The card under the slot has a funnel key for the auto-trash filter and an arrow key for
recovery, both panels left of the window. The filter holds exact matches (item, damage
and NBT) per player, each switched on or off without leaving the list, and deletes them on
pickup; since 0.3.2 it takes up to 504 items, growing a row at a time and scrolling once
it reaches the bottom of the screen. The server keeps the last 54 hand-trashed stacks and 27 merged auto-trashed ones in
the persisted player tag. Ops can restore from both; everyone else sees and restores only
their newest 5 hand-trashed stacks (`backup.playerRestoreCount`), so the backup can't be
used as extra storage. Enchanted, renamed, rare or NBT-carrying items, plus
`valuables.extra`, need a confirm popup and are never auto-trashed. Settings are in the
`trash`, `autotrash`, `backup` and `valuables` sections of `config/omnitweaks.cfg`.

0.3.1 (same day, tag `0.3.1`) fixes the first in-game test: dropping a stack on a full
trash slot handed the old one back, the side panels drew over items dragged from NEI, and
hovered keys showed almost no change. It also adds the 5-stack limit above. 0.3.2 adds the
growing filter, moves the panels left of any button beside the window (ServerUtilities'
sidebar sat on top of them) and centres the close key's x. 0.3.3 draws the card, panels
and popup in Craft Chain's dark see-through style and drops NEI drag onto the filter,
which never fired in the pack; items are dropped in from the inventory. 0.3.4 keeps the
trash panels closed while Craft Chain's overlay is open, since both sit left of the
inventory (looked up by reflection, so Craft Chain stays optional). 0.3.4 passed in-game
testing on the client on 2026-11-21. Every older jar,
Trash Slot's jar and `trashslot.cfg` are in the client's
`mods.bak-2026-11-21-omnitweaks-0.3.0/` and the server copy's
`backups/pre-omnitweaks-0.3.0-2026-11-21/`. Copy the server folder to the laptop to apply
it there.

## Added on 2026-11-05

Latest 1.7.10 Forge builds from Modrinth, hashes checked. None has an explicit 2.9
release; all of them passed in-game testing on 2026-11-05.

| Mod | Build | Side | Note |
| --- | --- | --- | --- |
| World Preview NH | 1.0.3 | C | biome and height preview on Create New World |
| Vintage Resourcify, with AngelLib 1.0.3 | 1.0.6 | C | in-game resource and shader pack browser; 1.0.2 marks server list pings with port 0 rather than a hostname suffix, so e4mc worlds stop showing as "Unknown server"; 1.0.3 decodes animated server icons in plain Java to avoid Java's Base64 intrinsics on AVX-512 VBMI (CVE-2026-114938), and Java itself still needs updating |
| Better Search | 1.6.4 | C | typo-tolerant search, with NEI and AE2 hooks; 1.6.4 fixes its AE2 mixin errors and works with Language Reload |
| Effortless Building Gadgets | 0.10.1 | B | shape building through a crafted gadget; `B:consumesEnergy=false` on both sides, so it needs no power |
| Shoulder Surfing Reloaded | 2.4.1 | C | over-the-shoulder camera; a 2023 build that patches vanilla code, so suspect it first after a pack update |

Vintage Pick Up Notifier 1.0.0 was removed on 2026-11-17; Dashboard's HUD editor covers
pickup notices. Its jar and config are in `backups/removed-mods/2026-11-17/`.

Vintage Resourcify lists `forgelin-legacy` as required. It has the same `forgelin` mod id
as the pack's `forgelin-2.0.3-GTNH.jar`, so it was left out and runs on the pack's copy.

Right Proper GUI Scale 2.1.1 was also on the client at the time and did not come into the
Omni instance; its source entry was dropped on 2026-12-13. It keeps the scale as a decimal
in `options.txt` (`guiScale:3.5`, between vanilla's 3 and 4) and applies a change when the
settings screen closes, so it can look like nothing happened. `/guiscale` sets it in game.

Neo ECO AE Extension 7.3.18 is on the client (2026-12-18; 7.3.13 was added on 2026-11-17),
on trial since 2026-11-05: three tiered AE2 multiblock systems for storage, crafting and
computation, an optional upgrade path rather than a replacement for normal AE2. Both
sides must match. Modrinth lags the official 1.7.10 repo
([Yang120231/GTNH-ECO-1.7.10](https://github.com/Yang120231/GTNH-ECO-1.7.10), 7.3.18 on
2026-12-16 against Modrinth's 7.3.7), so `mod-sources.json` checks GitHub. Its 7.3.11
notes name GTNH 2.9.0-RC1 and later, and so do 7.3.13's; 7.3.18 has no changelog body,
so a launch is the test. 7.3.13 adds pattern upload
filters, machine grouping and target statistics, voltage tier display and ranking, NEI
recipe source restore, unified status cards, workstation priority and scroll slots with
the old fifth slot refunded, a read-only NEI view of ECO storage cells, L4/L6/L9
computation cell disassembly recipes, and processing monitor improvements. 7.3.12 added
extended resource keys with exact inventory accounting, CraftTweaker recipes for the
single-block Integrated Workstation, processing status for TecTech multiblocks and the
Space Elevator, and batched structure validation for the computation subsystems; it fixed
a stuck 100% progress bar on completed materials, a stalled ME Fluid Auto-Filler, Assembly
Matrix batch
inputs and container returns, and keeps running crafting CPUs through structure changes.
7.3.11 batched processing patterns against remaining demand
and fixed a scan cursor that left later recipes unscanned.
Its recipes looked in line with GTNH in NEI. Still to check: autocrafting through GT
machines alongside WTCT, and what a world loses when it's removed. The world from before it
went on the server is `~/Documents/Minecraft_Servers/World-Backups/World3-before-neoecoae-2026-11-05.tar.gz`.

## Added on 2026-11-09

Nine jars went into the client instance that day; the laptop's `mods/` has not been checked
from this repo since, so treat the server side as unconfirmed. Every one is side **B** except
MouseSideButtonFix. Only the two arturia-Xayah mods name 2.9.0 in their release; for the rest
a launch is the proof.

| Mod | Build | Side | Note |
| --- | --- | --- | --- |
| GTNH Modernization Upgrade | 0.3.8-alpha | B | Structure terminal (project, build, replace and dismantle a GT multiblock from its StructureLib definition), ME packing tape, integrated 36-pattern item, AE order element, colour power budget for the Plasma Forge and fusion, and an ME storage vault. 0.3.8 adds the Portal Projector (paired gates between dimensions, optional destination view) and 0.3.7 BuildCraft work ranges and a main menu update button fix; 0.3.6 added order diagnostics and a storage vault lighting fix under Angelica. Alpha, one author, AI-written; the vault keeps inventory in `<world>/data/aestoragevault/`, and 0.3.0 changed that format without reading 0.2.x |
| AE2 Wireless Transceiver | 1.2.1 | B | [peco331](https://github.com/peco331/AE2WirelessTransceiver-GTNH) fork; each release ships a plain 2.9 asset and a separate `-gtnh2.8.4` one, and the plain one is installed |
| Benzene Fuels | 0.5.1-alpha | B | Eight staged benzene fluids from LuV to UIV and the Resonance Fuel Generator; needs GoodGenerator and GT++ ([arturia-Xayah](https://github.com/arturia-Xayah/gtnh-benzene-fuels)) |
| GT:NH Processing+ | 0.2.6.1-alpha | B | New processing chains built on materials chemistry, meant to fill progression gaps ([shusidefloof](https://github.com/shusidefloof/GTNH-ProcessingPlus)) |
| MouseSideButtonFix | 1.0 | C | Binds the mouse side buttons, which 1.7.10 ignores ([asdflj](https://github.com/asdflj/MouseSideButtonFix)) |
| Patchee | 1.7.3 | B | Cross-mod fixes: JABBA Dolly carries single-block bee housings, Tinkers' Mattock digs sand and snow at shovel speed, a filled Super Tank or Super Chest stops applying its effects to the carrier, VeinMiner stays server-controlled, ServerUtilities team chunk limits read the best member's rank instead of summing, F7 marks only pitch-dark blocks, and the Twilight Forest aurora and arctic fur blocks break faster once earned. No public page, so update checks report it as no-source |
| Thaumic Duality Interface | 1.0.2 | B | ME essentia dual interface as a block, item part and P2P tunnel ([CaelixOrbit](https://github.com/CaelixOrbit/ThaumicDualityInterface)) |
| Wildcard Pattern | 1.1.1 | B | AE2 processing pattern with configurable name and ore-dictionary matching that expands into real patterns ([clfpwp](https://github.com/clfpwp/WildcardPatternforGTNH-1.7.10)) |
| LagGoggles | 4.17.0 | B | Profiler; built against FalsePatternLib 1.10.7 while the pack ships 1.12.2, so loading is the proof. It moved here from the left-out list |

## EZStorage craft fix, written for this setup on 2026-11-10

`ezstoragecraftfix` 0.4.0 patches Simple Storage (`ezstorage`) crafting, on the client
and the laptop's server `mods/` (there since 2026-11-10). Source is `~/Projects/ezstorage-craftfix`, MIT like
EZStorage, built with GTNH's ExampleMod starter.

- The crafting box recomputes its result on every grid slot change, and setting a recipe
  fills nine slots, so one craft cost nine full scans of the recipe list. GTNH registers
  thousands and its GT recipe classes are heavier than vanilla's.
- The mixin caches results per grid, NBT included (128 entries, five seconds), and keeps
  a second key without NBT that maps to the matched `IRecipe`. A tool whose NBT changes
  with each use still hits, because only that one recipe's `matches()` runs and a failure
  falls back to the full scan.
- Measured with JFR on 2026-11-10: `findMatchingRecipe` 7.6/s to 1.4/s on the server and
  8.3/s to 1.6/s on the client. Repeated clay dust crafts became instant. GT tool recipes
  still pause, since that is GT's own per-recipe cost, but far less than before.
- Do not retry the first attempt, which deferred the recompute to the next tick to
  coalesce the nine calls. It broke shift-click (one item instead of a stack) and made
  the grid refill consume the grid instead of pulling from storage.

## Smooth Swapping, ported for this setup on 2026-11-17

`smoothswapping-1.0.1.jar` animates item stacks moving between slots, client only. It's a
port of [Schauweg's Smooth Swapping](https://github.com/Schauweg/Smooth-Swapping) (branch
`1.20.1/dev`), which is LGPL-3.0, so the port is LGPL-3.0 too and credits upstream in its
`NOTICE`. Source is `~/Projects/smoothswapping` (own git repo, tag `1.0.1`), built with
GTNH's ExampleMod starter. It replaces a 0.6.0 rewrite from 2026-11-10 that didn't work and
was deleted; that one's settings are in `config/smoothswapping.cfg.old-2026-11-10`. Tested
in game on 2026-11-17: every case below works, and all eight mixins apply with no warnings
in `logs/fml-client-latest.log`.

1.0.1 (2026-11-22) fixes a client crash in ModularUI 2 screens. MUI2's
`drawContainer` null-checks the real cursor stack, but a swap can hide the whole stack
while it flies, so `drawItemStack` received null and threw an NPE on a wood click into a
coke oven. The mixin now cancels `drawItemStack` for a null stack. The old jar is in
`backups/replaced-mods/2026-11-22/`; installed, in-game test pending. Crash report:
`crash-reports/crash-2026-11-22_04.26.35-client.txt`.

- Upstream's model: slots that lost items are paired with slots that gained the same item,
  and a copy moves in a straight line from one to the other while the destination shows its
  count minus what's still in flight. Pairs come from a diff around
  `PlayerControllerMP.windowClick`, where the client applies a click, and from a diff before
  each screen draw for moves the server makes (Bogosorter, hoppers). A gain left over after
  a click is credited to the clicked slot, which covers shift-clicking a crafting output.
- Covers vanilla `GuiContainer` screens, the cursor stack (picking up and putting down),
  ModularUI 1 and 2 screens (GT machines, AE2), and the hotbar with no GUI open, where a
  refill from the main inventory rises from below the bar. The ModularUI hooks are late
  mixins loaded only when `modularui` or `modularui2` is present. The AE2 ME grid uses
  virtual slots outside the container, so scrolling it doesn't animate. The creative
  inventory is skipped.
- Config screen behind the Mods list, saved to `config/smoothswapping.cfg`: on/off, speed
  10 to 1000 (default 350, about 143 ms a move whatever the distance, as upstream), ease-out
  0 to 1 (default 0), and toggles for server moves, the cursor, ModularUI and the hotbar.
  Upstream's curve editor wasn't ported.

## Craft Chain, written for this setup on 2026-11-20

Renamed Omni Crafter (mod id `omnicrafter`, `omnicrafter-*.jar`) on 2026-12-11; the
history below keeps the old jar names. Source is `~/Projects/omnicrafter`.

`craftchain` is a crafting overlay in the spirit of Magic Storage's crafting interface,
client only. Source was `~/Projects/craftchain` (own git repo, MIT), built with GTNH's
ExampleMod starter against NEI 2.8.171. The first build (`fae8311`) worked in game with
Simple Storage on 2026-11-20. The docked redesign (`f5d9f99`) was tested the same day: no
C button, clicks and the wheel went through to AE2 and Simple Storage, and GT tools on
hand were planned as crafts. `de4c074` fixed those (tested in game) but left surplus
intermediates, five extra iron plates after a helmet. `80be471` fixes that, and
`184bdbc` on top of it swaps the grey and white slots for dark ones. `bd59523` (2026-11-20,
after a code review) adds quick-craft sub-chains, tool wear, batch rounds, saved picks,
a missing-items bookmark group, NEI search in the recipe picker and a refresh button, and
fixes the planner crafting tools you don't hold. Testing it turned up a diamond planned
from a diamond and quick-craft picking a Bismutite saw from iron and wood; `924f0f8`
fixes both (can-make now counts tools you could craft first, and a chain never uses up
what it makes) and makes the scrollbars draggable. Counting craftable tools made the old
search time out before reaching GT tools ("search cut short", no hammers listed from iron
and logs); `ac7551d` replaces it with one round-by-round pass per stock change.
`9311454` adds a search depth control (− N +) to the top bar and raises the default
from 4 to 6, the depth a GT saw from logs and ingots needs; this instance's
`config/craftchain.cfg` was set to 6 by hand, since an existing config keeps its value.
The 9311454 log showed the recipe index taking 32 s for 62,340 recipes, started only on
the first crafting GUI, and a 2 to 5 s wait on each GUI switch. `6a71826` starts the
index at world join, converts NEI's shaped and shapeless recipes in parallel, and reuses
the craftable search when only counts change or a GUI is revisited; the log now gives
each handler's read and convert times (`Recipe index: ... read in ... ms, converted in
... ms`). On 2026-11-21 a batch from `5d3e2ba` to `5f679de` (eight commits) redesigned
the dock and added the features listed below. Tested in game the same day: all worked
except that the GUI underneath still showed its tooltips through the panels and some
recent targets (GT tools, after a restart) couldn't be right-clicked away; the machine
list and AE2 requests weren't tried. `8a622f8` fixes both, keeps recents per GUI kind,
groups the settings under labelled sections and gives the C button NEI's own background
with a centred gold C. `829b1e8` raises the search depth's ceiling from 8 to 16 (Shift-click
steps by 5; its tooltip warns in yellow that deeper results are less exact).
`e8fb9a2` (2026-11-21) opens it over the player's inventory too, through NEI's
`crafting2x2` overlay (`DefaultOverlayHandler(63, 20)` on `GuiInventory`, which NEI's
shaped and shapeless handlers fall back to for recipes passing `isRecipe2x2`): there it
plans, lists and crafts only recipes with every slot in the top-left 2x2, a step needing
3x3 shows as missing ("needs a crafting table"), and worn armour isn't counted as stock.
It's the *Open in the inventory (2x2)* setting under Opening, on by default.
Tried in game the same day: Craft made nothing once the inventory already held as many
of the target as asked for (planks crafted once, then never), at a table too. NEI's chain
maths counts the inventory as supply, the target included (`RecipeChainIterator`
`.refreshInitialItems`); `00a8fa4` adds what's held to the target step's multiplier.
That fixed the table, but the inventory still made nothing: GTNH's inventory grid sits at
(90, 22), vanilla's at (88, 26), and NEI registers its 2x2 overlay at the fixed offset
(63, 20), so it found no slot to fill (NEI's own 2x2 fill is broken in the pack too).
`3ea863f` logs NEI's view of each step when a Craft makes nothing, which showed it;
`24b6e8d` replaces the 2x2 handler with one that reads the grid's real slots.
`craftchain-24b6e8d.jar` is installed; tested in game on 2026-11-21, crafting works in
both the inventory and a crafting table. It is client only (GUI mixins, no packets); a
copy put on legion's server was moved to its `backups/removed-mods/2026-11-21/`. `00a8fa4`, `e8fb9a2`, `4fdceaf`
and `3ea863f` are kept as `.jar.disabled` (the older disabled jars were gone by then).

`craftchain-2534e5e.jar` replaced it on 2026-11-21 and looked right in game the same day:
the card layout, the Craftable category rail and grouped grid, tooltips through Chromatic
Tooltips (so the mod name shows), and the full-screen Tree/Stages diagram with the
inventory tray and craft log (Craft Chain's README has the details). `24b6e8d` stays as
`.jar.disabled`.

`craftchain-tooltracker.jar` (built on 2026-11-22 from the tree committed as `3406b64`)
replaced it. It adds the GT tool tracker and Craft Chain's own runner (below),
and recipe lookup now matches a GT tool's material, so an ardite hammer target no longer
takes another material's recipe. Tested in game on 2026-11-22: a screwdriver chain in the
Simple Storage box crafted exactly 2 rods and the screwdriver in one Craft, and the
material list no longer crashes the AE2 terminal. In AE2's terminal the output slot refuses
plain clicks, so the runner sends AE2's `CRAFT_ITEM` inventory action per craft. Tool
picks being remembered and quest counting through the runner are still to confirm.
`craftchain-gttoolfix.jar` and `craftchain-bookmarks-test.jar` are kept as `.jar.disabled`.

`craftchain-overhaul.jar` (built on 2026-11-22 from `473ac75`, three commits on
`3406b64`) replaced it; `craftchain-tooltracker.jar` is kept as `.jar.disabled`. It is the
visual overhaul picked on the Craft Chain Overhaul Options and Craft Chain Tree Options
pages: live STEPS rows, crafted items flying to the target, the GUI's grid outlined
while a step fills, a red row with Retry step / Skip / Stop on a failure, sounds, a
target card with a typeable amount and ±1/16/32/64 keys, have/need counts, roomier rows,
tooltip details behind Left Ctrl, a tab row (or rail) with sub-chain and bookmark-group
tabs, the Tree tab, and the diagram's tiles or slot cards, bus lines and side panel
(Craft Chain's README has the details). It looked right in game on 2026-11-22, with some
minor issues still to list. The same day it was rebuilt from `3b1a8eb` (effect toggles,
a compact Chain view, Max with its count, the Tree tab's tool tracker, Settings beside the
dock; `docs/todo/craftchain-overhaul-followups.md`), not yet tried in game.

`craftchain-96fa3ba.jar` replaced it on 2026-11-23, built from `96fa3ba`, the three merged
pull requests: bookmark tabs with an amount (right-click → *Set amount…*; Shift+wheel
steps 1, Ctrl 16), the amount field taking sums (`9*18`, `3x5`, `(2+1)*64`), a Tree tool
display setting (Target slots or the old Strip), the Tree tab's amount field on the
wheel, and TAKES/MISSING rows showing one number each, the plan's count and the
shortfall, with have/need left to the tooltip. The same merge adds the live-reload tools:
`tools/deploy.sh` builds and drops the jar into the instance's mods folder, and
`tools/hotswap.sh` redefines changed method bodies in the running game over JDWP
(`tools/CLAUDE.md`), not yet tried in game.

`craftchain-5fb9896.jar` replaced it on 2026-11-23, the repo after the Browse revert and the
logic review. The Browse tab rework (`e4e53a2`) is gone (PR #6, after the local revert
`2603e92`), so the tab is the old Craftable with All, Now and Sub-crafts. PR #7 fixes the
planner: steps now run after the steps making their ingredients (an item could run before
what its second use needed), recipes with a slot no item can fill are dropped from the
recipe index and its saved format is bumped, the grid runner clicks partial stacks and
says "Inventory full", a GUI closing mid-run clears the step like Stop, the most worn
tool that lasts the chain is picked, and a zero result count is guarded. Unit tests pass;
the jar is deployed, not yet tried in game.

On 2026-12-03 the expandable canvas overhaul was committed as `1964be1`, and `f13b919` on
top of it was tested in game the same day: expanding over the player inventory works (the
overlay's draw handler now runs after NEI's LayoutManager, which re-centres the inventory
every frame), the expanded Craft card has the amount row with Max, the docked tree has
Problems only, AE2's search box takes typing while expanded, and the minimap and craft log
no longer sit over other panels.

On 2026-12-03, `8739571` keeps crafted items and fetched tools in storage, and `c8c4661`
stops items being left on the cursor. `69bdf84` to `4efbd84` replace the bookmark tabs
and bookmark screen with Plans: each NEI bookmark group is a plan (the old pinned
favourites became a Favourites plan). A plan has a card canvas with "feeds into" links
that carry amounts down, notes, a Still needed strip and a plan rail on every tab. A
HUD card shows the active plan, the HUD has a layout editor (Ctrl+wheel size,
Shift+wheel transparency), and Omni Utilities 16-pre15's API adds HUD widgets and the
⊞ From multiblock import. Names, layout, links and notes are in
`config/craftchain-plans.json`; items and amounts stay in NEI. `4efbd84` adds Outline,
Tiles, Flow, Stages and Table views. `555b0ac` fixes link tags and the import layout and
drops Lanes. `6b303d0` makes the expanded view the docked view, wider, with no floating
panels. `5d53b28`, `bc416db` and `9d713bd` stop the planner picking a recipe whose
ingredient is only made from the target (a Solid Steel Machine Casing planned from
stripes blocks, Ztones rings). They also match stock by NBT as NEI's auto-craft does,
and want an undamaged item for a consumed damageable ingredient; the recipe index format
went to 3. Plans still felt choppy, and a JFR recording showed drags only moving on mouse
events, which reach a GUI on the 20 Hz game tick. `70239a2` moves them every frame, as
the Craft tree does. `craftchain-70239a2.jar` tested fine in game on 2026-12-03.

- Opens with `C` (rebindable) or the C button after GTNH Planner's P in NEI's
  bottom-left row, on any GUI where NEI has a `crafting` overlay: crafting tables, the AE2
  crafting terminal, the EZStorage crafting box. Shift opens it expanded.
- Docked, it takes the place of NEI's bookmark panel (hidden through an
  `INEIGuiHandler` while it's open) and takes input only over its own panels, so the GUI,
  the inventory and NEI's item list stay usable. Expanded, it reaches to NEI's item list.
- The Craftable tab lists what grid recipes make from the inventory plus the storage the
  GUI's NEI bookmark container handler reports, filtered All, Now or Sub-crafts (depth and
  time budget in `config/craftchain.cfg`).
- The Chain tab builds the grid-recipe chain for an item, stock first. An ore-dictionary
  slot (any planks) is one step offering every variant's recipes. Docked, the tab is the
  overview column: target, amount (with *Max*, the most that plans in full), TAKES,
  MISSING, LEFTOVERS and STEPS (a Steps | Tree pill shows the full tree), with the status
  line above Craft. A step's recipes pop out beside the dock, listed "Can make" (tools on hand, materials
  on hand or craftable) or "All", best yield first. Craft runs each step itself
  (`GridRunner`): the GUI's own NEI overlay handler fills the grid (vanilla grids,
  EZStorage's `NeiCraftingOverlay`, NotEnoughEnergistics' terminal handler), the picked
  tool is swapped in, and each craft is clicked out one at a time. It never shift-clicks,
  because EZStorage's box refills the grid from storage after every shift-clicked craft
  up to a full stack. Results leave through the output slot, so the questbook's crafting
  tasks count them (EZStorage's own NEI craft packet, which `AutoCraftingManager` uses in
  that box, crafts server-side without the crafted event BetterQuesting listens for).
  `ownRunner=false` (config `server` section) or a GUI without a known handler falls back to
  NEI's `BookmarkPanel.pullBookmarkItems` and `AutoCraftingManager`, the path a
  crafting-mode bookmark group takes. Machine-made ingredients show as missing; clicking
  one lists NEI's other handlers for it (`GuiCraftingRecipe.getCraftingHandlers`), with
  EU/t and time read from GT's `mRecipe` by reflection.
- It draws through NEI's container hooks rather than as its own screen, because
  `AutoCraftingManager` stops when the open screen changes. Two mixins: one on NEI's
  `LayoutManager.updateWidgetVisiblities` adds the C button (NEI rebuilds its widgets every
  frame, as GTNH Planner's P is added), and one on vanilla `GuiScreen.handleInput` stops
  mouse events over its panels, because AE2 and Simple Storage read clicks and the wheel
  before NEI's input hooks.
- Recipe slots match stock by item and damage, ignoring NBT, as crafting does: NEI's
  recipe permutations for GT tools are dummy stacks whose NBT never matches a real tool.
- On the NEI fallback, only the target's step goes to NEI with the amount as its
  multiplier; every other step gets 1. NEI's `RecipeChainMath` reads a multiplier above 1
  on any step as extra output asked for, which is what made the surplus plates. It also
  treats every GT tool of a kind as one item, any material, which is why the runner exists.
- The look is GTNH Planner's palette (MIT, credited in the mod's `NOTICE`); panel opacity,
  UI scale, default list and every on/off behaviour are in its settings popover, each
  with a tooltip.
- Tools are never crafted by the plan. The MAKING card has a tool tracker: a slot per
  tool kind (its `craftingTool…` ore-dictionary name, or the item for other mods' tools)
  with a durability bar and the uses the chain needs, green, amber (wears out first) or
  red (none held). Clicking a slot picks the tool from inventory or storage; picks are
  kept per GUI class in `config/craftchain-tools.json` by item and GT material, and with
  none the most worn tool that lasts the chain is used. A red slot lists the tool's
  recipes per material, and the chosen one is crafted as a sub-chain. The TOOLS card and
  *Tools ›* queue are gone. GT tool wear is read from GT's `MetaGeneratedTool` API by
  reflection, so there's no compile dependency on GT.
- On the server it stays client-only (the server needs no jar). Waits for pulled items and
  crafted results settle on the inventory; `pullSettleTicks` (8) and `pullTimeoutTicks`
  (100) are in the config's `server` section if the server lags. Picks are saved in
  `config/craftchain-picks.json` under registry-name item keys, so they carry across worlds.
- The open key over an item (NEI's list, the inventory, a recipe card, NEI's recipe
  screen) opens its chain. The Craftable tab has recent targets
  (`config/craftchain-targets.json`, per GUI kind; favourites became a plan), a sort key (NEI, amount, name, mod) and category
  icons (building, machines, parts, materials, tools, weapons, armour, food, rest). Each
  kind of crafting GUI keeps its own chain and list across switches.
- The recipe index is saved to `.minecraft/craftchain/recipe-index.bin` and reused at
  world join while a SHA-256 fingerprint (mods and versions, handlers, every crafting
  recipe, ore dictionary, NEI hidden items) matches; Shift+↻ re-reads NEI.
- AE2 requests (off by default, untested): an *ME* button on a missing item with a
  pattern opens AE2's crafting amount screen with the amount filled in, through
  reflection into `GuiMEMonitorable.sendAction`.

## Dashboard, added on 2026-11-15

`dashboard-1.0.33.jar` (1.0.33, 2026-12-17; 1.0.22 was added on 2026-11-15, 1.0.23 on
2026-11-20, 1.0.25 on 2026-11-23, 1.0.29 on 2026-12-03 and 1.0.31 on 2026-12-06) is on
the client only. 1.0.25 redoes the bar texture atlas and Customize screen and adds
themes; 1.0.29 adds a scoreboard section and armor display, 1.0.32 adds "Info Text phase
2: real tags", and 1.0.33 deletes an unnecessary mixin handler. It is GTNH's own HUD
editor: every HUD element, from Minecraft and from the mods it supports, gets a box you
drag, resize or hide, and bars, the crosshair, the hotbar and the screen overlays can be
restyled. Three layouts are kept, switched with a key.

- 2.9.0 does not ship it, and it names no pack version. 1.0.33's dependencies.gradle
  builds against GTNHLib 0.12.17, Angelica 2.2.53 and NEI 2.9.29, while the instance has
  GTNHLib 0.12.14 and NEI 2.8.176, so it may need a newer GTNHLib. 1.0.25 built against
  GTNHLib 0.11.52 and NEI 2.8.158; its `mcmod.info` requires `gtnhlib` alone. Not
  launched yet.
- Keybinds under **Controls**, **Dashboard**: Open Dashboard HUD Editor (none by
  default), Next HUD Layout and Show/Hide Pictures. Without a key, Mod Options,
  Dashboard, Config, then Open HUD Editor.
- Everything changed in the editor saves as you go, to `config/dashboard/editor.cfg`.
  PNGs put in `config/dashboard/images/` become movable elements after **F3 + T**.
- InGameInfoXML was removed on 2026-11-17, so Dashboard has no IGI text areas to move.
  Watch the shaders (Eclipse through ChromaPatch) and Xaero's maps on the first launch,
  since Dashboard draws over the same frame.
- The jar came from the 1.0.33 release and its sha256 matches the one GitHub lists. The
  server needs nothing; side C.

## AE2Things, added on 2026-11-17

`ae2thing-1.4.10.jar` (1.4.10, 2026-12-19; 1.3.4 was added on 2026-11-17) is on the
client, eclipse's debug server and legion. It is side B, so every side needs the same jar.

- Source: [GTNotLeisure/AE2Things](https://github.com/GTNotLeisure/AE2Things), the
  maintained repo its README names for 2.9.0. It continues asdflj's repo, which stops at
  v1.2.14, the build left out on 2.9.0. The jar's sha256 matches the digest GitHub
  lists.
- Built against the 2.9.2 libraries at 1.4.10: AE2 `rv3-beta-1104-GTNH`, AE2FluidCraft
  `1.6.0-gtnh`, GTNHLib 0.11.58 and NEI 2.8.175. 1.3.7 built against AE2
  `rv3-beta-1095-GTNH`, AE2FluidCraft `1.5.116-gtnh`, GTNHLib 0.11.54 and NEI 2.8.171;
  1.2.14 wanted 2.8.4's `rv3-beta-695` and `AE2FluidCraft 1.4.120`, which is why it was
  left out.
- What it adds: DISK cells with no type limit, the Infinity Cell (link mode shares one
  item pool across cells and networks), backpack, wireless and dual-interface terminals,
  Thaumcraft infusion and thaumatorium interfaces, crafting completion notifications and
  a fluid packet encoder.
- 1.3.0 adds the Applied Botanics submodule: a fluix mana pool, mana cells from 1k to
  256k, and mana input and output buses. It needs Botania and extends its internals; the
  pack has Botania 1.13.42. 1.3.1 adds NEI auto craft to its crafting terminal, and 1.3.3
  adds a config for modern container interaction in the terminal. 1.3.4 adds a Universal
  Infinity Cell, optimizes infinity storage and its safety checks, reworks the pattern
  modifier, and disables the 2-in-1 terminal when GT-Never-Reset is installed.
  1.4.5-hotfix2 carries the 2-in-1 terminal sidebar for byproduct patterns; 1.4.8 adds
  quick order from baubles slots and external GUIs for EnderIO, Forestry and Thaumcraft;
  1.4.9 fixes #34, Applied Botanics mana input bus extraction, modern-interaction bugs,
  quick-order for non-craftable stacks and the history panel, and enhanced-search
  indexing for renamed interfaces; 1.4.10 fixes infinity cell ore filters in the cell
  workbench, terminal output selection and pattern overwrite, 2-in-1 terminal clicking
  and process-mode craftable display, custom NC suffix search, and pattern modifier
  support for GT crafting pattern providers.
- The NEI usage handler in 1.3.4 and 1.3.5 is broken: `InfinityStorageCellUsageHandler` reads
  `this.cell` before assigning it (`InfinityStorageCellUsageHandler.java:80`), so any
  usage lookup can put "There was error during loading recipe" in chat. The handler is
  hidden in `config/NEI/hiddenhandlers.cfg` and showed nothing anyway. Remove that line
  once a release fixes it.
- Config: `config/ae2thing/ae2thing.cfg`, written on the first launch. Kept on 2026-11-17.

## DiskTerminal, added on 2026-11-17

`disk_terminal-1.0.2.jar` (1.0.2, 2026-11-16) is on the client and legion. It is side B, so both need the same jar.

- Source: [GTNotLeisure/DiskTerminal-Unofficial](https://github.com/GTNotLeisure/DiskTerminal-Unofficial),
  a 1.7.10 port of [Aedial's DiskTerminal](https://github.com/Aedial/DiskTerminal). The
  jar's sha256 matches the digest GitHub lists.
- A Cell Terminal part for an ME cable and a Wireless Cell Terminal, linked through the
  Security Terminal. It lists every ME Drive, ME Chest and storage bus with used and total
  bytes, ejects cells to the inventory, previews contents, edits partitions by drag and
  drop, sets priorities, and highlights a block in the world and prints its coordinates.
  It reads AE2FC fluid cells and buses, Thaumic Energistics essentia, NEI drag and drop,
  and GregTech ME buses and hatches.
- 1.0.2 only moves its dependencies to the pack's AE2 `rv3-beta-1095`, AE2FC `1.5.116`,
  GT `5.09.54.265` and NEI 2.8.171; 1.0.1 wanted AE2 `rv3-beta-1080` and AE2FC `1.5.113`.
  GTNHLib is 0.11.52 against the pack's 0.11.54.
- Config: `config/disk_terminal_server.cfg` gates the tabs and the cell operations and has
  to match on both sides; `config/disk_terminal_client.cfg` holds the client display
  options. Both are written on the first launch. Kept on 2026-11-17.

## NEI Guess, added on 2026-11-17

`neiguess-1.3.3.jar` (1.3.3, 2026-12-13) is on the client only. It is side C; the server
needs nothing. 1.2 changed the mixin priority to fix 1.1's `GuiSelectWorld` crash, 1.3.0
swapped the pinyin search backend, and 1.3.3 adds regex pinyin search, a screenshot and
Modrinth side metadata and fixes the release workflow that recovers missing artifacts.
The jar's sha256 matches the digest GitHub lists.

- A suggestion panel for the NEI search box, in the style of a browser address bar:
  favorites, recent searches merged with NEI's own history, items needed by recently
  viewed unfinished BetterQuesting quests, the most-used terms, recommendations, and the
  item picked last time for the same search. Tab accepts a completion.
- Clicking an item name in chat opens its recipe, Ctrl-click shows its uses and Alt-click
  copies its item id. A `/neiguess` command set handles quest items, favorites, history
  export and stats.
- Chinese search conversion (mod names, ore dictionary names, `@` and `$` prefixes),
  pinyin search through NotEnoughCharacters, and typo correction such as 钻石搞 to 钻石镐.
  The UI is English or Chinese, but the pack has no NotEnoughCharacters, so pinyin search
  does nothing, and the conversions only matter when searching Chinese names.
- 1.3.3 builds against NEI 2.8.175 and GTNHLib 0.11.58, the 2.9.1 pair, and
  BetterQuesting 3.8.94-GTNH; the instance runs NEI 2.8.176 and GTNHLib 0.12.14. It loads
  into a world on 2.9.2 and the search box works, tested on 2026-12-13. The release names
  no pack version. It shares the NEI search box with Better Search.
- Config: `config/neiguess/neiguess.cfg`, and history and favorites in
  `config/neiguess/history.json`. Extra word lists go in `config/neiguess/lexicon/`.

## Better Foliage, added on 2026-11-17, removed on 2026-11-18, re-added on 2026-11-24

`BetterFoliage-LegacyEdition-2.1.0.jar` (2.1.0, 2026-12-19, enabled; 2.0.1 was 2026-11-17
as a disabled jar, and 2.0.0 was added first) is on the client, side C. The jar's sha512
matches the one Modrinth lists.

2.1.0 adds wind for short grass, mycelium and reeds through Angelica or SwanSong shaders,
fixes a Round Logs crash with IC2 Classic loaded, and fixes short-grass obstruction with
Witching Gadgets. It still names no performance fix.

**Removed on 2026-11-18 for its FPS cost:** 190 FPS fell to 150-160 at the default
features and to 120-140 with more on. 2.0.0 also crashed chunk meshing once on an oak
leaf (`Only quads are supported, got: 66`, through its Angelica mixin). **Re-added on
2026-11-24** with both configs restored from `backups/removed-mods/2026-11-18/`; 2.0.1's
notes still name no performance fix, so the cost may return. `mod-sources.json` is an
added entry again.

- 2.0.0 is a rewrite from Kotlin to Java. It fixes the pitch-black rendering that older
  builds showed under shaders with Angelica 2.0.0-alpha9 or later, plus black leaves from
  extra-leaves ambient occlusion and several invisible-face bugs. That is the issue this
  install is testing.
- Features, each toggleable in its F8 menu: extra leaves, round logs, connected grass,
  short grass and mycelium, falling leaves, algae, coral, reeds, netherrack vines, rising
  souls, better cactus and better lilypads.
- Needs UniMixins, which 2.9.0 ships as `+unimixins-all-1.7.10-0.3.1.jar`; 2.0.0 no longer
  needs Forgelin.
- Config: `config/BetterFoliage_LegacyEdition.cfg`. The old `config/BetterFoliage.cfg`
  from the earlier install is still there and is not read. Its block and biome lists are
  the old format, so any custom entries need redoing as block and biome filters in the
  new file.
- Normal maps and specular textures for extra leaves and short grass are not
  reimplemented yet, so those parts will not react to the PBR packs under Eclipse.

## DEConfig Integration, added on 2026-11-17

`deconfigintegration-1.0.3.D424.jar` (1.0.3.D424, 2026-03-17) is on the client.
It is side C. The jar's sha256 matches the digest GitHub lists.

- Moves the settings of GTNH's gear into Draconic Evolution's config GUI, so one keybind
  replaces the mod-specific ones: IC2 night vision goggles, jetpacks, nano and quantum
  armor and the mining laser; GraviSuite's chestplate, jetpacks, lappack, chainsaw, drill
  and Vajra; GraviSuite Neo's chainsaw treecapitator; Thaumic Boots speed, jump and omni
  modulation; EMT's electric, nano and quantum goggles and travelling boots; Avaritia's
  infinity armor movement stats and node vision; and Witching Gadgets' primordial armor.
- Adds NBT toggles for IC2 quantum sprint and EMT magic vision, and night vision on the
  Avaritia helmet.
- **The build predates 2.9.0.** 1.0.3.D424 is labelled for the March 2026 nightlies, not
  2.9.0 stable, and was compiled against Avaritia 1.78, Draconic Evolution 1.5.19,
  GraviSuite Neo 1.3.8, Thaumic Boots 1.5.5 and Witching Gadgets 1.8.14; the pack has
  1.100, 1.5.35, 1.3.16, 1.5.13 and 1.8.53. It applies its mixins through GTNH Mixins'
  late loader, so a changed target shows as an error at launch instead of doing nothing.
- No config of its own. Kept on 2026-11-17.

## InfoHUD, added on 2026-11-17

`infohud-0.0.25.jar` (0.0.25, 2026-10-22) is on the client. It is side C; the server needs
nothing. The jar's sha256 matches the digest GitHub lists.

- Replaces InGameInfoXML, which is dropped: its jar, `config/InGameInfoXML.cfg` and
  `config/InGameInfoXML/` are in `backups/removed-mods/2026-11-17/`.
- A configurable HUD with a tag-based line editor on `J`: vanilla, item, target, server,
  system, condition, GregTech, Thaumcraft, BloodMagic, Forestry and Nutrition tags, plus a
  classic bar renderer and a light-level overlay toggled on `L`.
- It ships no pack version and was built against GTNHLib 0.9.53, where the pack has
  0.11.54. BloodMagic, Thaumcraft and Baubles Expanded are optional compile-time tags. The
  release is from 2026-10-22, before 2.9.0 stable, so it is unproven. 0.0.25 fixes a crash
  on the first multiplayer join and moves the CPU-load read off the client thread.
- Config: `config/InfoHUD/Layout.json`, `GeneralConfig.cfg`, `LightOverlayConfig.cfg` and
  `ClassicBarConfig.cfg`. Kept on 2026-11-17.

## GTNL, re-added on 2026-11-18

`sciencenotleisure-0.2.7.jar` (GT: Not Leisure 0.2.7, 2026-11-16), `gtnllib-1.1.8.jar`
and `bqapi-1.1.4.jar` are on the client and legion; all three are side B. The sha256 of
each matches the digest GitHub lists. 0.2.7 merged "适配 GTNH 2.9.0 正式版" (#666) and
builds against GT 5.09.54.265, the pack's own. It was removed on 2026-11-10 as too
strong; it's back because the world is solo. Its steam machines (Cactus Wonder and the
rest) have no config switch and stay as they are.

Config edits in `config/GTNotLeisure/` (the rc2.1 files were kept and reused):

- `recipe.cfg`: `enableChamberRecipesBuff=false` [true]; `enableSomethingRecipe=false`
  [true], set before. `enableDeleteRecipe` stays true: it removes the assembly line
  recipes GTNL replaces with its own.
- `machine.cfg`: `enableRecipeOutputChance=false` [true], the bonus output chance per
  voltage tier above the recipe's (2.5% a tier, like QFT).
- `item.cfg`: `elaina_brooch { enabled=false }` [true], which turns off every brooch
  effect (creative flight, death prevention, heals, potion effects). The section is new in
  0.2.7, written by hand ahead of the first launch. `vein_miner_pickaxe { maxRange=-1 }`
  [32]; `maxAmount=1` [327670] was set before.

**The Vein Mining Pickaxe is disabled by `scripts/gtnl_disable_vein_pickaxe.zs`.** It
chains up to 32767 blocks from an LV crafting or assembler recipe. The config caps only
clamp values its GUI has written into the item's NBT, and a fresh pickaxe falls back to a
3-block gap and 32767 blocks (`VeinMiningPickaxe.chainBreak` in 0.2.7), so the config
alone can't stop it. The script removes both recipes and hides it in NEI. The assembler
removal names GT item ids by hand; if `minetweaker.log` says "Could not find recipe to
remove!", check them with `/mt hand`.

The other items were reviewed on 2026-11-18 and left alone. The Portal Gun (LV, cheap
shimmer fuel, crosses dimensions) adds little over Waystones-X's free teleports, and
Elaina's Broom (unlimited flight) is gated behind void-metal Thaumcraft. The Steam Rocket
is tier 1 (Moon only), and the Time Stop Pocket Watch can't be crafted (its infusion asks
`Integer.MAX_VALUE` of each aspect).

GTNL hooks in the other added mods (none changed):

- GT-Steam-Reborn, `config/gtsr/gtsr.cfg`: `gtnlEnhancement` [false] gives GTNL steam
  machines 4x speed at 4x steam when fed real superheated steam, and enables GTSR's cooling
  hatch; `gtnlPipelessSteam` [false] lets GTSR's steam machines draw from GTNL's pipeless
  steam hatch tank. Both off; restart after a change.
- Twist Space Technology: `Debug_remove_sciencenotleisure_CompressedStargateTier7_ExtremeRecipe`
  [true] drops one Mega Crafting Center recipe that runs out of memory with GTNL loaded.
  Keep it on.
- Neo ECO AE Extension uploads patterns into GTNL's Super Crafting Input Hatch (ME) and
  Assembler Matrix; Wildcard Pattern hooks GTNL's pattern slots in the same hatch;
  AE2Things reads GTNL's Yog-Sothoth terminal and its Processing Pattern Terminal size
  (`OtherConfig`). No switches.
- GT:NH Processing+ reuses GTNL's BartWorks materials when GTNL defines the same one,
  instead of registering a duplicate; 123Technology checks whether GTNL is loaded. No
  switches.
- GT-Miao-Blueprint recognises GTNL's steam tree farm hatches; Chromatic Tooltips Compat
  has `scienceNotLeisureEnabled` [true]; NH-Utilities' lang manager lists
  `ScienceNotLeisure`; ChromaPatch gives GTNL's glowing blocks light colours.

## GT-Interesting-Thing, tried and removed on 2026-11-24

`gtit-v2.1.31.jar` was on the client and eclipse's debug server for part of 2026-11-24 and
removed the same day. The mod adds the Neko Vending Machine shop, Neko Coins, a BQ quest
line, rings, flight cores, the ore scanner, the Infinity Cell and the dimensional pocket.

The base shop was the problem: the rings (Windrider's free creative flight, stackable
Ironheart and Distant Grasp), the dimensional pocket and its 65,536-per-slot upgrades, the
Infinity Unit's infinite AE storage, the loot bags, the TConstruct smeltery and the EnderIO
travel anchor all skip real progression. Only the `ae-storage-only` shop preset, the AE
storage/network tabs with auto-crafting and the creative controller removed, was
reasonable, and that is not worth the rest.

The 2.1.31 jar and the `MiaoTrade/ae-storage-only.json` preset are in
`backups/removed-mods/2026-11-24/`; the old 2.1.6 jar is in `2026-11-10/`. The old
`config/gtit/` stays as it was before the trial.

## 2.9.2 test instance, built on 2026-11-26

`GT_New_Horizons_2.9.2_TEST` was a copy of this setup on the 2.9.2 pack, for singleplayer
testing with a new world. On 2026-11-27 it became the main instance,
`GT_New_Horizons_2.9.2_Java_17-26`, with the 2.9.0 worlds, screenshots and singleplayer
Wayfarer maps copied in; the 2.9.0 instance is `GT_New_Horizons_2.9.0_Java_17-26_old`, in
Prism's `old` group. The rest of this section describes the build as it was. The 2.9.0 instance, eclipse's debug server and legion are
unchanged, and the test instance can't join either server. It keeps the 2.9.0 JVM args,
`jdwp` port 5005 included, so only one of the two can run at a time.

How it was built:

- Unpacked from `GT_New_Horizons_2.9.2_Java_17-26.zip` (lwjgl3ify 3.1.0, GT 5.09.54.277).
- From 2.9.0: `options.txt`, `optionsnf.txt`, `localconfig.cfg`, `servers.dat`, the
  shader and resource packs, `scripts/`, the mod data folders (`angelica/`,
  `eclipse-tuning/`, `craftchain/`, `omniminer/`, `MiaoBlueprints/` and the like) and the
  Wayfarer multiplayer map. Not copied: `saves/`, `backups/`, the Xaero folders,
  `visualprospecting/` and `coretweaks/`.
- `config/` is a three-way merge against the modpack repo's `2.9.0` and `2.9.2` tags.
  Files you never changed took the 2.9.2 copy, and `lwjgl3ify.cfg` kept borderless and
  the desktop entry off while gaining 2.9.2's HRTF default. Your own `rwg2.cfg` beats the
  one 2.9.2 adds for RWG2 2.0.9. `vendingmachine/tradeDatabase.json` and `txloader/` are
  2.9.2's, since the only differences from 2.9.0 were runtime rewrites and the pack's
  generated lang and GuideNH files.
- `TwistSpaceTechnology.cfg` and `GregTech.lang` were left to regenerate. The old Twist
  config is in `backups/reset-configs/2026-11-26/`.
- `config/gtsr/industrial-material-ids.cfg` moved `native_acid_cut` from 705 to 420:
  GT 2.9.1 and later give 705 to `ic2distilledwater`, and dropping the entry instead
  crashes GT preinit with `Missing persistent industrial material ID`, since existing
  materials need a saved ID. It is now 420, the highest free ID after the file's other
  entries; reassign a collision the same way, never drop the key.
- mods: 2.9.2's jars, plus every added and local jar from 2.9.0. Angelica 2.2.47 and RWG2
  replace the pack's 2.2.46 and 2.0.9 (in `backups/replaced-mods/2026-11-26-pack/`).
  Personal Space stays at the pack's 1.0.42: its 1.0.42 backport and the 1.1.1 mainline
  carry the same sky-type change, and 1.0.42 is the later publication.
  JourneyMap and InGameInfoXML are `.jar.disabled`, as on 2.9.0. TaskNH 0.14.4 is new in
  2.9.2.
- Updated with the `gtnh-mod-updates` skill: MIAOKATZE Core 0.2.31, GT-Miao-Blueprint
  0.3.62, GT-Steam-Reborn 2.1.73, GT-Simple-Wireless-Network 2.1.54, Neo ECO 7.3.15,
  AE2Things 1.4.2, Thaumic Duality Interface 1.0.3, EZStorage 1.8.4, RWG2 2.1.3, ThinkTech
  0.3.5, Wayfarer's Map 0.0.26, Dashboard 1.0.26, AngelLib 1.0.4, Twist 0.8.5, gtnh-hn
  0.4.3, Programmable Hatches 0.2.1p11, GTNLLib 1.1.10, NEI Guess 1.1 and the YSMU
  pre-release `pre-3.2-rust`. Old jars are in `backups/replaced-mods/2026-11-26/`.
- Translation agent diff: GT-Miao-Blueprint 0.3.62 has 20 moved, 310 reworded and 1,038
  new strings, so most of its new text shows in Chinese until the table is redone. The
  other mods added two or fewer lines each, all log text.

`check.py` picks whichever GTNH instance and server folder changed last, which since
2026-11-27 are the 2.9.2 ones. If the `_old` instance or the 2.9.0 server folder was
touched more recently, pass `--instance` and `--server`.

The first launch, on 2026-11-26, crashed during initialization with
`NoClassDefFoundError: GuiSelectWorld`. NEI Guess 1.1's new `MixinWorldSearch` injects
at priority 900 into the world search, while Et Futurum 2.6.66's `MixinGuiSelectWorld`
rewrites the same method at priority 1000, so the class cannot be transformed (upstream
issue GTNotLeisure/NEI-Guess#7). The 1.1 jar is in `backups/removed-mods/2026-11-26/`;
`neiguess-1.0.jar` from `backups/replaced-mods/2026-11-26/` is installed instead, and
the next launch got past it to preInit.

That second launch then crashed on Neo ECO AE 7.3.15: `DriveChunkUnloadMixin` aliases
the non-private `ChunkProviderServer.field_73248_b`, which Mixin rejects (upstream
issue Yang120231/GTNH-ECO-1.7.10#30; the fix on `main` has no release yet). The 7.3.15
jar is in `backups/removed-mods/2026-11-26/`; `neoecoae-7.3.14.jar` from the 2.9.1
instance is installed instead. It has no storage mixins and supports 2.9.0-RC1 and
later, so 7.3.15's storage wiring change stays out of the test.

The 2026-11-27 launch got past GT preInit with ID 420, then crashed at init on GT:NH
Processing+ 0.2.6.1: `MTE_AAR`'s static block reads GT++'s Iodine frame box, which GT
5.09.54.277 removed (GT5U #8920), and gets null (upstream issue
shusidefloof/GTNH-ProcessingPlus#3, no fix yet). `tools/aarframefix/build.sh` makes
`gtnhpp-v0.2.6.1-alpha-aarfix.jar`: it adds `AARFrameFix`, which returns a PTFE frame
box when the Iodine one is null, and calls it from `MTE_AAR`'s static block. The AAR's
corner posts become PTFE frame boxes, though its tooltip still says Iodine. The original
jar is in `backups/replaced-mods/2026-11-27/`. Rebuild with the script after a
Processing+ update until upstream fixes it, and use the same jar on legion when it moves
to 2.9.2. The next launch reached a new world with no crash.

On 2026-11-27 the test instance also took GT-Simple-Wireless-Network 2.1.55, AE2Things
1.4.3 and Neo ECO 7.3.16, which drops 7.3.15's `DriveChunkUnloadMixin` (issue #30
closed as fixed). It also brings 7.3.15's single ME node wiring for storage subsystems.
Old jars are in `backups/replaced-mods/2026-11-27/`, and the translation diffs found only
log lines. The client then reached a world.

**2026-11-30: ten updates, on the 2.9.2 client and this machine's debug server copy.**
GTNLLib 1.1.11, Angelica 2.2.47, MIAOKATZE Core 0.2.32, GT-Miao-Blueprint 0.3.77,
GT-Steam-Reborn 2.2.1, GT-Simple-Wireless-Network 2.1.57, ThinkTech 0.3.6, NEI Guess
1.2.2, Dashboard 1.0.28 and ChromaPatch 1.1.0. Later the same day, the three Miao builds
went to Core 0.2.33, GT-Steam-Reborn 2.2.3 and GT-Simple-Wireless-Network 2.1.58: native
Assembly Line research registration through Core for the 17 Tier III Mineral Integration
Center modules and five TecTech Critical controllers on dedicated servers, the four Matrix
warehouse recipes, and the Critical ME output casing fix. The two mod releases require Core
0.2.33. Later again, GT-Miao-Blueprint went to 0.3.79: survival construction takes
materials in one batch, unused materials refund to AE storage, backpacks, then the
inventory, and refunds waiting at a server stop are collected on rejoin. Its 17 new strings
join the Miao translation backlog. The four Miao mods name 2.9.0 to 2.9.2; NEI Guess 1.2
changes the mixin priority and is the fix for 1.1's `GuiSelectWorld` crash
(issue #7, closed 2026-11-28); Angelica, GTNLLib, ThinkTech and Dashboard name no pack
version, so a launch is the test. GT-Steam-Reborn is a major update: the old ore-processing
controller and modules are marked `[OLD]` and get crafting conversions to the new Mineral
Processing Integration Center, with six-tier steam progression, six steam types, pressure
hatches and storage, and a steam settlement ledger that survives reloads. **Back up the
world before the 2.9.2 server loads it.** ChromaPatch 1.1.0 keeps the patch profile's
`base=Eclipse Unstable e89e6c6`, so the Eclipse pin stays; it adds the Color LUT, softer
night fog, stronger lamp glow and Sharp Bloom, gives Ultimate the 1.0.2 atmosphere back and
removes the Atmosphere preset. The first launch rebuilt KuraEdit, and Warpledge Edit was
rebuilt with `eclipse-warpledge-edit/build.py`; the 1.1.0 build drops the Atmosphere row,
so that menu edit now skips (see [shaders.md](./shaders.md#rebuilding-it)). Translation
diff: GT-Miao-Blueprint 0.3.62 to
0.3.77 added 347 strings and moved 9 (7 re-keyed); its 0.3.62 backlog of 1,038 is still
untranslated, so most new text stays Chinese until a full pass. GT-Steam-Reborn added 9,
of which the 7 old-module migration messages are translated and 2 are version and init log
lines; GT-Simple-Wireless-Network added 2 log lines; ThinkTech and Core added none. The
three later builds added 4 version and init log lines, no table change. GT-Miao-Blueprint
0.3.77 to 0.3.79 added 17 construction and refund strings, left in the backlog. Angelica
2.2.49 was
reverted to 2.2.47 the same day: MIAOKATZE Core 0.2.33's camera slice calls
`RenderSection.getLastSubmittedFrame()`, which 2.2.49 renamed to `getLastSubmittedId()`, and
the client crashed at world load. The 2.2.49 jar is in `backups/replaced-mods/2026-11-30/`.
Old jars are in `backups/replaced-mods/2026-11-30/` on the client and the debug server. The
debug server's old `omnihand-6.6-balanced.15-pre17.jar` (mod id `omniminer`) and standalone
`omnitweaks-0.4.0-test.jar` were replaced by the merged `omniutilities-16-pre8.jar`, with
the old jars in the server's `backups/replaced-mods/2026-11-30/`. Legion still needs the
six side B jars and the merged Omni Utilities jar: GTNLLib, Core, Blueprint, Steam-Reborn,
Wireless and ThinkTech.

**2026-12-01: Photonics NH 0.1.0 alpha on the client.** `photonicsgtnh-0.1.0.jar` went
into `mods/` and the official `Photonics-0.3.4.jar` into `photonics/` in the game folder,
never `mods/`. It is client only, so the server and the server folder do not need it.
ChromaPatch 1.1.0's Eclipse patch uses it through the Photonics screen: traced lamp light,
sky light and reflections past the screen, Basic by default and ReSTIR optional. The port
was tested on Angelica 2.2.43; this client runs 2.2.47. Alpha caveats: lower FPS in large
bases, and GregTech LEDs and the AE2 controller do not give light yet. Settings are in
`photonics/photonics.properties` and the shader's Photonics screen. `mod-sources.json`
tracks the mod as Photonics NH; the official jar is a manual dependency.

**2026-12-01, later: three side B updates, on the client and the debug server.**
GT-Steam-Reborn 2.2.4 and GT-Simple-Wireless-Network 2.1.59 rewrite the steam and wireless
questbooks; existing quest progress and rewards carry over, and both name 2.9.0 to 2.9.2
and need Core 0.2.33. Thaumic Duality Interface 1.1.0 stores crafting essentia in the
crafting CPU and returns it when a job is cancelled. It ignores old crafting buffers:
finish or cancel active essentia jobs and extract old buffers before upgrading. It is built
against AE2 rv3-beta-830, while the pack runs 1104, so watch for issues. Angelica 2.2.50
stays out: it still exposes `getLastSubmittedId` and not the `getLastSubmittedFrame` that
Core 0.2.33 calls, so the camera slice would crash. Old jars are in
`backups/replaced-mods/2026-12-01/`. Legion needs the three side B jars.

**2026-12-03: seven updates, on the client and this machine's debug server, after the
Distant Horizons 3.4.0 switch.** Programmable Hatches 0.2.1p12, GT-Miao-Blueprint 0.3.94,
GT-Steam-Reborn 2.2.5, GT:NH Processing+ 0.2.7.3-alpha, Dashboard 1.0.29, Dynamic
Surroundings 1.0.10.0 and Wayfarer's Map 0.0.27. Blueprint adds machine resizing and
dismantling with a block preview; Steam-Reborn makes the Tier III module controllers
craftable; both name 2.9.0 to 2.9.2 and need Core 0.2.33. Processing+ names 2.9.2 and
fixes its AAR init crash (upstream #3 closed): the local `-aarfix` jar is retired, and
existing AARs need their Iodine frames swapped to Black Steel. Dynamic Surroundings adds
Dashboard HUD support; neither it nor Wayfarer's names a pack version. Wayfarer's adds
waypoint import/export, server-wide map sharing and a GregTech pollution layer, and
moves its settings to `config/Wayfarmap/{client,server}.cfg`; the debug server has 0.0.27
for the team map, and legion still needs it. Programmable Hatches, Blueprint,
Steam-Reborn and Processing+ are side B, so legion needs those four too. Dashboard 1.0.29
needs GTNHLib 0.12.13; 0.12.14 now overrides the pack's 0.11.58 on the client and debug
server. Its class diff against 0.11.58 is additive (3 new classes, none removed), but
0.12.14 is the 2.10 nightly line, so the launch is the test; legion needs the same jar.
Translation diff: Blueprint has 28 reworded and 185 new strings for the backlog,
Steam-Reborn has 2 version lines, and the rest have none. Old jars are in
`backups/replaced-mods/2026-12-03/` on the client and the debug server.

**2026-12-06: eleven updates, on the client and this machine's debug server.**
MIAOKATZE Core 1.0.3, GT-Miao-Blueprint 1.0.8, GT-Steam-Reborn 2.2.13,
GT-Simple-Wireless-Network 2.1.90, Waystones-X 1.0.18, 123Technology 2.2.1.4, AE2Things
1.4.5-hotfix2, Programmable Hatches 0.2.1p13-beta, Neo ECO AE Extension 7.3.17-beta,
Dashboard 1.0.31 and MyCTMLib 1.5.0-292. Core went in first: 1.0.3 names 2.9.0 to 2.9.2,
and its notes pair it with Blueprint 1.0.7, Steam-Reborn 2.2.16 and Wireless 2.1.88, so
the three Miao mods followed it. Blueprint adds hatch presets with per-casing placement,
Steam-Reborn fixes the dedicated-server startup crash from the Machine Terminal and the
TCDS terminal crashes, and Wireless adds the Wireless Link Anchors, Dynamo Hatch, energy
cells and capacitor banks plus native AE2 cable buses on Quantum Nodes. All three name
2.9.0 to 2.9.2. Programmable Hatches 0.3.0p0-beta was skipped: it is the 2.10 daily line,
needs AE2-NH and says it does not run on 2.9.x. Waystones-X 1.0.18 fixes a startup crash
with Angelica shaders when Supernova is absent. 123Technology 2.2.1.4 is tagged WIP and
adds machines and a circuit rework; AE2Things 1.4.5-hotfix2 carries the 2-in-1 terminal
sidebar for byproduct patterns; Dashboard 1.0.31 adds a scoreboard section and armor
display; MyCTMLib 1.5.0 swaps in Stellaris rocket models; Neo ECO 7.3.17-beta stays on
trial. Angelica stays at 2.2.47: 2.2.49 and 2.2.50 call `getLastSubmittedId` where
Core's camera slice expects `RenderSection.getLastSubmittedFrame`, and Core 1.0.3's notes
do not say that changed, so a launch with it is the test. EZStorage is parked at 1.8.4
because 1.8.5 shipped without a changelog, and Euphoria Patcher stays pinned for the
NeonTech fallback. Old jars are in `backups/replaced-mods/2026-12-06/` on the client and
the debug server. Translation diff: Blueprint has 80 new strings, 5 moved (4 re-keyed)
and 215 reworded or removed; Core has 24 new; 123Technology 37 new and 35 reworded;
Wireless 9; Steam-Reborn 2 version lines; the rest none. Nine side B jars, so legion
needs Core, Blueprint, Steam-Reborn, Wireless, Waystones-X, 123Technology, AE2Things,
Programmable Hatches and Neo ECO. Back up the world before the server loads them.

**2026-12-08: Omni Utilities 16-pre47 local build, client only.** Two multiblock
editor fixes. `MbDummyWorld` now registers with `GregTechAPI.addDummyWorld`, so the
planner's `setExtendedFacing` no longer sends an alignment packet from the plan world
and the `MbPlanner` NPE stops. The editor also shows the trigger stack-size tier row
alongside StructureLib channels, so the Mineral Processing Integration Center's
Bronze-to-Tungstensteel tower can be selected instead of staying Bronze. The jar is
`mods/omniutilities-16-pre47.jar`; the previous build is in
`backups/replaced-mods/2026-12-08/`. The server jar is unchanged; both fixes are
client-side.

**2026-12-08, later: three client-only updates.** MyCTMLib 1.5.0-292 → 1.5.1-292,
NEI Guess 1.2.2 → 1.2.3 and Euphoria Patcher 1.9.3 → 1.11.6. MyCTMLib fixes the PBR
inner seam, model and CTM PBR texture and Angelica CTM priority; the POM/CTM casing
seam is the test. NEI Guess adds a candidate-panel API for external search boxes.
Euphoria was updated on request; the NeonTech fallback values still need copying by
hand, and the active Eclipse setup does not use it. None of the three names 2.9, but
1.5.0-292 and 1.2.2 already run on 2.9.2, so a launch is the test. Old jars are in
`backups/replaced-mods/2026-12-08/` on the client. The side B updates followed on
2026-12-08; see below.

**2026-12-08, later: every stable update, Angelica included.** The side B set is now
Twist 0.8.6, GT-Miao-Blueprint 1.0.16 with MIAOKATZE Core 1.0.4, GT-Simple-Wireless-
Network 2.1.93, AE2Things 1.4.6 and Distant Horizons 3.4.1, on the client and the
debug server. Core 1.0.4 exists only as an asset of the Blueprint release, so the
update check reports it as baseline-unknown. Twist's `TwistSpaceTechnology.cfg` was
moved to `backups/reset-configs/2026-12-08/` on both sides and will regenerate; it
held only defaults. Client only: MyCTMLib 1.5.2-292, whose one commit adds CTM face
connection, and Angelica 2.2.47 → 2.2.52, taken to test the camera crash that 2.2.49
and 2.2.50 hit against MIAOKATZE Core. Translation diff: Blueprint has 14 new strings,
Wireless 2 (version lines in its log), nothing moved, so `tsvtool.py rekey` has
nothing to do. Old jars are in `backups/replaced-mods/2026-12-08/` on both sides.

Angelica 2.2.52 still fails: a white screen while loading the world, then
`NoSuchMethodError: 'int org.embeddedt.embeddium.impl.render.chunk.RenderSection.getLastSubmittedFrame()'`
from `miaokatzecore.client.camera.slice.SliceMeshes.uploaded`, called from Angelica's
`AngelicaRenderSectionManager.uploadChunks` during the shader shadow pass. It is the
camera slice again, so Angelica is back on 2.2.47 and 2.2.52 is in
`backups/replaced-mods/2026-12-08/` on the client. Angelica 2.2.49 and later will not
work until Core's camera slice calls the new method. Fluid culling, the video-settings
API and multi-draw Auto stay unavailable until then.

Running 2.2.52 once poisons `config/angelica-options.json` for 2.2.47: 2.2.52 writes
`"multi_draw_mode": "AUTO"`, 2.2.47's `MultiDrawMode` has no AUTO, Gson turns the unknown
name into a null field, and opening video settings then dies in `OptionImpl.hasChanged`.
2.2.47 rewrites the file without the key when it exits, so the null persists. Put
`"multi_draw_mode": "DIRECT"` back under `advanced` and the screen opens again; the
pre-fix file is in `backups/reset-configs/2026-12-08/`.

**2026-12-08, hand-added: two client-only mods.** Reflex AntiLag 1.1.6 is frame pacing
in the style of NVIDIA Reflex that works on any GPU and needs MixinBootstrap. Its jar
carries CurseForge's file name, `reflex-forge-1.1.6-1.7.10.jar`, but is byte-identical
to the Modrinth 1.1.6 build, so the check matches it by hash. Living Horizons
1.14.3+1.7.10 adds depth haze, sun glare, swaying grass, water ripples and ambient
wildlife without shaders, and needs UniMixins; CurseForge is its only page. Neither is
in the 2.9 pack, and both are now in `mod-sources.json` as side C. Living Horizons is a
no-shader mod: its `sunShadows` and `contactShadows` hook the entity draw to capture
shadow casters, which makes mobs flicker under Eclipse. Keep those off with a shader;
its fog, sky, grading and water effects also duplicate one. The split is in
[shaders.md](./shaders.md#extra-mods).

**2026-12-11: four updates in the Omni instance.** Side B, on the client and the debug
server: GT-Miao-Blueprint 1.0.16 → 1.0.17 (dedicated-server crash fix when inspecting or
placing multiblocks; still bundles Core 1.0.4), Neo ECO AE Extension 7.3.17-beta → 7.3.17
(crafting planner rework, Assembly Matrix batch loss fix #33, essentia I/O fix #32) and
AE2Things 1.4.6 → 1.4.8 (quick order from baubles slots, external GUIs for EnderIO,
Forestry and Thaumcraft). Client only: NEI Guess 1.2.3 → 1.2.4 (async init). Only
Blueprint names 2.9.0 to 2.9.2; the rest follow builds already running on 2.9.2, so a
launch is the test. Translation diff: no changes in any of the four. Old jars are in
`backups/replaced-mods/2026-12-11/` on both sides. Legion still needs Blueprint, Neo ECO
and AE2Things; back up the world before the server loads them.

### The server, upgraded to 2.9.2 on 2026-11-27

The laptop's played server, copied to the desktop, became
`GT_New_Horizons_2.9.2_Server_Modified`, built from the 2.9.2 server pack. The 2.9.0
folder is unchanged, and the world before the upgrade is also in
`GTNH-Backup/11-27-26-pre-2.9.2/World.tar.zst`.

- Kept from 2.9.0: `server.properties` (only the motd changed), ops, the whitelist, bans,
  `serverutilities/`, `start.sh` (its dead Java and agent paths fixed), the blueprint
  folders and the `visualprospecting/` ore cache. Without that cache, the first start
  rebuilds it for all 58 dimensions.
- `config/` got the same three-way merge as the client: 92 files took 2.9.2's copy and
  none of your server edits conflicted. `native_acid_cut` is moved to 420, so the GTSR ID
  file matches the client's. `TwistSpaceTechnology.cfg` was reset.
- mods: 2.9.2's server jars, every side B jar from the test client (patched
  Processing+ included), BetterSprinting, JourneyMapServer and Wayfarer's Map 0.0.26.
  The pack's RWG2 2.0.9 is in `backups/replaced-mods/2026-11-27-pack/`.
- The first start asks about 20 missing ids, all GT++ Iodine items and blocks that GT
  5.09.54.277 removed. `fml confirm` drops them, and then FML zips the whole world (about
  4 minutes, 9.7 GB, with nothing in the log) before it loads. Iodine frame boxes in a
  built Processing+ AAR become air; the patched AAR wants PTFE frame boxes there instead.
  Once a start reaches Done, the prompt and the zip don't come back.
- It reached Done on 2026-11-27. The WTCT mixin errors also appear on 2.9.0. TecTech's
  four quantum-bus assembly-line errors come from the pack. The 2.9.2 test client joined
  the same day, and the base looked fine.

legion's `gtnh` command and the `mcservers` picker point at the 2.9.2 folder, which needs
copying to the laptop before its next rebuild.

**2026-12-12: two updates in the Omni instance.** Side B, on the client and the debug
server: Programmable Hatches 0.2.1p13-beta → 0.2.1p14-beta. Its release page says 2.9.x
takes p14, while v0.3.0p1-beta is for 2.10 dailies. It fixes the StackOverflowError
disconnect from cover settings buttons, saves P2P cover settings with the machine (older
changes may be lost) and lists furnace and microwave smelting recipes in the pattern
generator. Client only: Reflex AntiLag 1.1.6 → 1.2.0, with software-scheduler fixes for
spin-wait tuning, cold-start GPU estimates and manual alignment oscillation; the Vulkan
work in its changelog is for Minecraft 26.x. Reflex names no pack version, so a launch is
the test. Translation diff: Programmable Hatches has none; Reflex has 9 new Chinese F3
overlay strings, and the agent has never covered its 15 older ones. Old jars are in
`backups/replaced-mods/2026-12-12/` on the client and the debug server. Legion still needs
Programmable Hatches; back up the world before the server loads it.

**2026-12-12: NEI Guess 1.2.4 → 1.3.0, client only.** The release swaps the pinyin search
backend and has no other notes; it names no pack version, so a launch is the test. The old
jar is in `backups/replaced-mods/2026-12-12/`.

**2026-12-13: NEI Guess 1.3.0 → 1.3.3, client only.** Adds regex pinyin search, a
screenshot and Modrinth side metadata, and fixes the release workflow so missing artifacts
can be recovered. It names no pack version and passed in-game testing on the same day. The
old jar is in `backups/replaced-mods/2026-12-13/`.

**2026-12-18: nine updates in the Omni instance.** Side B, on the client and the debug
server: MIAOKATZE Core 1.0.4 → 1.0.9 with GT-Miao-Blueprint 1.0.17 → 1.0.25,
GT-Steam-Reborn 2.2.13 → 2.2.47 and GT-Simple-Wireless-Network 2.1.93 → 2.2.10, plus
AE2Things 1.4.8 → 1.4.9 and Neo ECO AE Extension 7.3.17 → 7.3.18. Client only: Angelica
2.2.47 → 2.2.56, Wayfarer's Map 0.0.27 → 0.0.28 and Dashboard 1.0.31 → 1.0.33. Core went
in first: 1.0.9 names 2.9.0 to 2.9.3 and pairs with the Miao builds above. Core 1.0.9's
camera slice resolves both getLastSubmittedId (Angelica 2.2.53+) and
getLastSubmittedFrame, so Angelica 2.2.56 can follow; 2.9.3 ships Angelica 2.2.53.
GT-Steam-Reborn 2.2.40 removes the old Steam-Powered Mineral Processing Logistics
Engineering Cluster: empty its items and fluids before upgrading, and back up the world.
GT-Simple-Wireless-Network 2.2.2 stops auto-converting legacy standalone quantum nodes:
load their chunks in an older version, check connections and save first, and back up the
world. GT-Steam-Reborn and GT-Simple-Wireless-Network name 2.9.0 to 2.9.3 at 2.2.47 and
2.2.10, and the three Miao mods name 2.9.0 to 2.9.3. AE2Things 1.4.9 builds against AE2
rv3-beta-1104, AE2FluidCraft 1.6.0, GTNHLib 0.11.58 and NEI 2.8.175. Neo ECO 7.3.18 has
no changelog body and stays on trial. Wayfarer's Map 0.0.28's release body says only
"Setup"; the debug server copy is 0.0.28. Dashboard 1.0.33 builds against GTNHLib
0.12.17, Angelica 2.2.53 and NEI 2.9.29 while this instance has GTNHLib 0.12.14 and NEI
2.8.176, so it may need a newer GTNHLib at launch. Programmable Hatches 0.3.0p2-beta was
left out as the 2.10 line, and Realistic World Gen 2 2.0.10 as a 2.0.x backport of the
map-colour change in 2.1.3; 2.9.3 ships RWG2 2.0.10, so moving pack is its own
job. Translation diff: GT-Miao-Blueprint added 33 cut and rollback error strings and
reworded or removed 4; GT-Steam-Reborn reworded or removed 153 and added 3 version and
init lines; GT-Simple-Wireless-Network reworded or removed 4 and added 4 error, version
and init lines; the other six added none. Nothing moved class, and the new strings are
left in the backlog. Old jars are in `backups/replaced-mods/2026-12-18/` on the client
and the debug server. Legion still needs Core, Blueprint, Steam-Reborn, Wireless,
AE2Things and Neo ECO; back up the world before the server loads them.

**2026-12-18, later: Photonics NH 0.1.0 removed after the first launch.** Angelica 2.2.56
crashed loading a fresh world: `JcppProcessorMixin from mod photonicsgtnh` failed to
inject into `JcppProcessor.glslPreprocessSource([B, Supplier, Iterable])`, which Angelica
2.2.54 changed to take a fourth `RealtimeSettings` parameter, so `JcppProcessor` threw
`NoClassDefFoundError` as the shader pipeline started. BetterCrashes blamed NotFine,
Angelica's bundled HUD tweak inside `angelica-2.2.56.jar`, not the cause. Photonics NH
has no release past 0.1.0, so the jar is in `backups/removed-mods/2026-12-18/`; Eclipse
loses its Photonics screen until a Photonics release supports Angelica 2.2.54+ or
Angelica returns to 2.2.53 or older. The official `photonics/Photonics-0.3.4.jar` stays.

**2026-12-18, later: moved the client to GTNH 2.9.3 Omni.** Built
`GT_New_Horizons_2.9.3_Omni` from `GT_New_Horizons_2.9.3_Java_17-26.zip`; the 2.9.2 Omni
instance, its saves and the 12 GB world zip stay untouched. Pack 2.9.3 updates 73 mods
and adds sparkNH, with GT 5.09.54.279, coremod 2.9.108, AE2FC 1.6.3, BetterQuesting
3.8.96, GTNHLib 0.11.60 and NEI 2.8.178. Carried the Omni cuts, hand-added mods,
`scripts/`, resource and shader packs, `eclipse-tuning/`, `photonics/`, options, config,
server utilities, mod data and the World, fresh world and NEI saves. Kept Angelica 2.2.56
and RWG2 2.1.3 over the pack's 2.2.53 and 2.0.10, GTNHLib 0.12.14 over 0.11.60 for
Dashboard 1.0.33, and BetterSprinting 1.1.3; replaced pack jars are in
`backups/replaced-mods/2026-12-18-pack/`. Removed the pack's JourneyMap and InGameInfoXML
into `backups/removed-mods/2026-12-18/`; Photonics NH stays out. Three-way merged the
2.9.2/2.9.3 config: `AppliedEnergistics2/Facades.cfg`, `DreamCoreMod.properties`,
`GTNewHorizons/dreamcraft.cfg`, `OpenBlocks.cfg` and `modpack-update` took the 2.9.3
values, while `rwg2.cfg` and `angelica-options.json` keep their edits. BetterQuesting
3.8.96's single `DefaultQuests.json.gz` was rebuilt with the custom Twist, Benzene Fuels
and Processing Plus lines: 49 lines, 4,202 quests and 4,337 placements; the old editable
`DefaultQuests/` folder was not copied. The 2.9.2 debug server and legion stay on 2.9.2
until a separate server move. Launched into the fresh world on 2026-12-18 and flew
around in creative without issues; the copied `World` save is not yet tested on 2.9.3.

**2026-12-18, later: Angelica back to 2.2.47 and Photonics NH restored.** Patched
Photonics NH 0.1.0's `JcppProcessorMixin` for Angelica 2.2.54+'s `RealtimeSettings`
parameter and launched it on 2.2.56: world load passed and Photonics built its passes,
but world reflections stayed empty while SSR worked with it off. Rolled the 2.9.3 Omni
client back to Angelica 2.2.47 from the old 2.9.2 instance with its matching configs
(`multi_draw_mode=DIRECT`) and the original `photonicsgtnh-0.1.0.jar`; reflections then
worked. Angelica 2.2.56 and its configs are in
`backups/replaced-mods/2026-12-18-angelica-2.2.56/`.

**2026-12-19: eight updates in the Omni instance.** Side B, on the client and the debug
server: GT-Steam-Reborn 2.2.47 → 2.2.56, GT-Simple-Wireless-Network 2.2.10 → 2.2.12 and
AE2Things 1.4.9 → 1.4.10. Side C, client only: ChromaPatch 1.1.0 → 1.2.0, Angelica 2.2.47
→ 2.2.56, Photonics NH 0.1.0 → 0.2.1 (pre-release), Reflex AntiLag 1.2.0 → 1.2.1 and
Better Foliage 2.0.1 → 2.1.0 (re-enabled; it was a `.jar.disabled`). GT-Steam-Reborn and
GT-Simple-Wireless-Network name 2.9.0 to 2.9.3 at their new builds; AE2Things 1.4.10
builds against the same 2.9.2 libraries as 1.4.9. Photonics NH 0.2.1 fixes the Angelica
2.2.54+ start crash and restores reflections, so Angelica 2.2.56 and Photonics NH 0.2.1
went in together; Core 1.0.9 is already installed. ChromaPatch 1.2.0 keeps `base=e89e6c6`,
adds Performance Mode, AgX Punchy as the default tone map and Unbound GTNH support; its
new defaults (AgX Punchy, Translucents in Reflections on, Handheld Light Strength 0.4)
were checked against Warpledge Edit's settings and both packs worked in game on
2026-12-19. Reflex names no pack
version, and Better Foliage still names no performance fix; launches are their tests.
Translation diff: GT-Steam-Reborn and GT-Simple-Wireless-Network added two version and
init lines each; the other six added none. Old jars are in
`backups/replaced-mods/2026-12-19/` on the client and the debug server. Legion still needs
GT-Steam-Reborn, GT-Simple-Wireless-Network and AE2Things; back up the world before the
server loads them.

**2026-12-19, later: Euphoria Patcher 1.11.7 and Complementary Unbound 5.10.1 installed.**
`EuphoriaPatcher-1.11.7-r5.10.1-forge1.7.10.jar` went into `mods/` and
`ComplementaryUnbound_r5.10.1.zip` into `shaderpacks/` for ChromaPatch 1.2.0's Unbound
GTNH patch. ChromaPatch generated `Unbound GTNH [OBS07-Chroma Patch].zip` and selected
it on 2026-12-19; it worked in game.

**2026-12-20: CropsNH Analyzer 1.1.4 and SlotLock 1.1.0, client only.** Both JARs went
into the 2.9.3 Omni instance's `mods/`, sha256 checked. CropsNH Analyzer adds crop totals,
upgrade comparison, maturity time, weed warnings and breeding prediction to Waila on top
of CropsNH's own Stats and Soil lines; OmniOcular has no CropsNH provider in its scripts
or jar. Built for 2.9.2 and needs a launch here. SlotLock locks the hotbar and offhand
slots against drops, clicks, swaps and InventoryBogoSorter moves; its README says tested
on 2.9.3.

**2026-12-20: GTNH Surface Rocks 0.1.0, local side B mod.** warpledge's standalone Forge
1.7.10 addon at `~/Projects/gtnh-surface-rocks` adds GTO-style surface rock piles over
the centre chunk of every big GT ore vein in newly generated chunks only. Small ores are
left unchanged. Breaking a pile drops the vein material's exact GT small-ore loot table,
fortune and stone dust roll included, and the first break marks the vein in Visual
Prospector; later breaks do not repeat the notification. Three piles per vein
(`pilesPerVein=3`) and a prospect radius of 24 (`prospectRadius=24`) in
`config/gtnhsurfacerocks.cfg`. Piles render as tinted grey stone pebble scatters with
yaw, scale, mirror, shadows and speckles; the texture was brightened and a LabPBR `_s`
smoothness map added, not yet checked in game. The block has a
non-placeable `ItemSurfaceRock` hidden from NEI so WAILA shows "Surface Rock" and does
not demand a tool (`Material.ground`). Vein materials resolve against `OreMixes` objects
first, with class and id stored in the tile entity NBT for new piles, because
`IOreMaterial.findMaterial` returned colliding BartWorks/GT++ materials for names like
Chalcopyrite and Salt/RockSalt; tile entities sync their material to the client through
`getDescriptionPacket` and `onDataPacket`. In game: piles render, break and
mark work, Chalcopyrite and Salt mark, and WAILA shows the name. The 2.9.2 instance, the
debug server and legion do not have it, so a server needs the same jar on side B.

**2026-12-20: three updates in the Omni instance.** Side B, on the client and the debug
server: AE2Things 1.4.10 → 1.4.10-hotfix. Side C, client only: Angelica 2.2.56 → 2.2.57
and Reflex AntiLag 1.2.1 → 2.0.0. AE2Things 1.4.10-hotfix (2026-12-20) fixes the Applied
Botanics `TileFluixPool` exposing a client-only method on close (#35); it names no 2.9
version and is the installed 1.4.10 plus that fix. Angelica 2.2.57 (2026-12-20) fixes HUD
items losing the world lightmap, brings shader pack uniforms in line with modern Iris,
honors shader pack culling and shadow blend settings, supports `particle.properties` and
replaces SDL GPU checks with per-feature backend capabilities. It names no 2.9 version,
is the same 2.2.x line as working 2.2.56, and needs Core 1.0.9, already installed; test
Eclipse shaders, ChromaPatch, Distant Horizons and Wayfarer's Map after the update.
Reflex AntiLag 2.0.0 (2026-12-20) is a major bump: the async frame-warp feature is MC
26.4 Vulkan only, while 1.7.10 gets cross-version GPU timestamp sanity limits, primary
and secondary vblank detection (Windows DWM/DirectFlip), strict config hot-reload parsing
and a swapchain deadlock fix on exit or alt-tab. The Modrinth jar is the `+forge-1.7.10`
build, needs MixinBootstrap (installed) and names no pack version. Not launched yet; a
launch is the test. Translation diff: AE2Things and Angelica added none; Reflex added 8
F3 and log strings, left untranslated. Old jars are in `backups/replaced-mods/2026-12-20/`
on the client and the debug server. Legion still needs AE2Things; back up the world
before the server loads it.

## Left out until their author ships a 2.9 build

- **BoxPlusPlus 2.1.2**: last release 2025-12-10, built against Galaxy Space 1.1.121.
  It sits on GT multiblock internals, which 2.9 rewrote across more than fifty machines.

Check it again after its next release; it has no 2.9 build.

## Installed, still unproven on 2.9

These are in the 2.9 instance but have no explicit 2.9 release, so a launch is the proof.

- **GTNHLib 0.12.14** (2026-12-03, client and this machine's debug server; carried to
  2.9.3 Omni): overrides the pack's 0.11.58 on 2.9.2 and 0.11.60 on 2.9.3 so Dashboard
  1.0.33 can load. The jar adds 3 classes and removes none, but it is the 2.10 nightly
  line; the launch is the test. Legion needs the same jar.
- **Wayfarer's Map 0.0.28** (2026-12-18; 0.0.27 was added on 2026-12-03, client only;
  optional on the server): replaces Xaero's Minimap 21.10.44 and World Map 1.14.1.33,
  whose jars are in `backups/removed-mods/2026-11-25/`. 0.0.27 adds waypoint
  import/export, server-wide map sharing and a GregTech pollution layer, and moves its
  settings to `config/Wayfarmap/{client,server}.cfg`. 0.0.28's release body says only
  "Setup". The README says built for GTNH on 1.7.10 Forge;
  it has no 2.9 version pin, so the client launch is the test. The 3D view is the world
  map's **Modes → 3D map** (`M`, then the modes button; `Q`/`E` rotate, quality 8 to
  64 px per block). **Settings → 3D map → Record blocks** must be on; chunks explored
  before it was on show as flat-colour pillars until revisited. With the same jar on the
  server and OP, `/wf chunkload 3d <radius>` records a radius; otherwise walk the area.
  It is surface only; caves and biomes stay on the 2D map (`K`). The server install is
  optional and unlocks the shared team map with ServerUtilities, live teammate positions
  and `/wf chunkload`; the friend needs the client jar. The server's update check
  skips it (side C), so copy the client jar to the server on a bump. Navigator 1.1.10 is
  left in place but is now unused;
  it has no hard dependency on Xaero's.
- **Angelica#2092** (open, checked 2026-11-07): the Xaero's World Map crash with an
  `OpenGLException` when Witching Gadgets' Thaumic Stone Extruder is on screen and a
  resource pack retextures lava. Xaero's is removed now, replaced by Wayfarer's Map, so this
  no longer applies; the notes below are for re-enabling it. The Extruder's model uses the
  active lava texture. Both
  Modernity packs ship `assets/minecraft/textures/blocks/lava_still.png` and
  `lava_flow.png`, each with a `.png.mcmeta`. Rather than editing the Modernity zips,
  which an update replaces, the folder pack `resourcepacks/VanillaLava/` (2026-11-07)
  holds a `pack.mcmeta` and the four vanilla lava files from
  `~/.local/share/PrismLauncher/libraries/com/mojang/minecraft/1.7.10/minecraft-1.7.10-client.jar`.
  It sits right after both Modernity packs in `options.txt`'s `resourcePacks`, where
  later entries override earlier ones, so it shows above them in game. Keep it above
  any new pack that retextures lava. Untested against the crash itself; Xaero's is removed
  now, so this only matters if you re-enable it.

- **Angelica 2.2.45** (2026-11-08, client only): replaces the pack's 2.2.43 for the shader
  fix for flat item icons on drawers and barrels, and 2.2.44's fix for black patches over
  the world. Angelica#2092 (the Xaero crash) is still open; it only affects Xaero's, which is
  removed. Mods that patch Angelica can break on a bump: check ChromaPatch and the shaders,
  Distant Horizons and Wayfarer's Map at launch.

- **Angelica 2.2.46** (2026-11-13, client only): restores FluidLogged and LiquidLogged
  fluid rendering, fixes LOTR compatibility and a world client leak, adds a weather API
  for mods, and tags profiler captures with its version. Angelica#2092 is still open; the
  Xaero workaround above only matters if Xaero's is re-enabled. Check ChromaPatch and the
  shaders, Distant Horizons and Wayfarer's Map at launch.

- **Angelica 2.2.47** (2026-11-23, client only): translucency sorting improvements, early
  TESR draws, layer and terrain split, glow depth and depth peeling, and flowing water
  through LiquidLogged blocks. Angelica#2092 is still open; it only affects Xaero's, which
  is removed. Check ChromaPatch and the shaders, Distant Horizons and Wayfarer's Map at
  launch.

- **Angelica 2.2.56** (2026-12-19, client only; first tried 2026-12-18 and rolled back):
  adds blur and dark mode, shader and Iris backports, fluid culling, shadow-pass skipping
  of hidden blocks and entities, structure-rendering APIs, a noclip occlusion-culling fix,
  third-person face-culling and remap fixes. 2.9.3 ships 2.2.53; 2.2.56 needs Core 1.0.9
  and runs with Photonics NH 0.2.1. Check ChromaPatch and the shaders, Distant Horizons
  and Wayfarer's Map at launch.

- **Realistic World Gen 2 2.1.2** (2026-11-14, client and legion): keeps one landmark per
  river junction, improves `runPreview`, and renames `rwg_data.dat` so it stops clashing
  with the RWG 1.5.3 jar in the same `mods/`. `rwg2.cfg` is unchanged, so `Biome Size
  Multiplier` stays at 1.7.

- **Realistic World Gen 2 2.1.1** (2026-11-08, client and server): replaces the
  pack's `rwg2-2.0.6.jar`. Builds against GTNHLib 0.11.54 and NEI 2.8.171, the versions 2.9
  ships. Adds climate bands, per-continent Tainted Land and the `Biome Size Multiplier`,
  set to 1.7 in `config/rwg2.cfg` under `continental rwg` (default 1.0, range 0.25 to 10).
  Only `RWG2_CONTINENTS` worlds read it, and changing it on an existing world leaves borders
  between old and new chunks, so it's for a new world. The server's `rwg2.cfg` has it at 1.7 too.

- **Distant Horizons 3.4.0-1.7.10** (2026-12-03): the official build replaced the GTNH
  fork's `upstream-preview8-rple-biomes` (2026-10-18), which was 169 commits behind.
  This is the first official 1.7.10 release, with the backport upstreamed. It adds block
  model rendering (not block entities), sloped water, grass-side rendering and 150+
  languages, plus Hodgepodge and Angelica fixes; the launch is the 2.9.2 test. Enable
  Aggressive Chunk Loading under Video Settings, Performance, to stop transparent
  chunks. `config/DistantHorizons.toml` keeps (checked 2026-11-07; 3.4.0 adds block
  model settings and bumps the config on first launch, and the old file is
  `DistantHorizons.toml.bak-2026-12-03` beside it)
  `lodChunkRenderDistanceRadius=256`, HIGH horizontal and vertical quality,
  `numberOfThreads=6` (16 took every CPU thread from the game; it's raised to 16 only to
  build LODs fast in a test world, then set back), `threadRunTimeRatio="1.0"`,
  `enableCaveCulling=false` with a height of 60 and `enableCloudRendering=false`; the
  client generator is
  `PRE_EXISTING_ONLY` because the server now builds the LODs. The server runs the same
  jar with `chunkGeneratorMode="INTERNAL_SERVER"`, `generatorPlan="CHUNKS_ONLY"` (the only plan
  the GTNH build's settings offer),
  `pauseIfMovingQuickly=false`, four threads at a 0.5 ratio, a 128 chunk generation
  distance and no bandwidth limit on the LAN. The 2.8.4 setup also picked Quality Preset
  High and CPU Load Balanced in the mod's settings. The fork's known issues (memory
  creep, server-side instability and LODs that need a render-distance toggle) are not
  proven fixed yet; watch them at launch.
- **Dynamic Surroundings 1.0.10.0** (2026-12-01): mist475's 1.7.10 fork, newer than the
  2.8.4 jar's 1.0.7.7; 1.0.10.0 adds Dashboard HUD support, and 1.0.9.0 added Seasonal
  Horizons compatibility.
- **Sound-Physics 1.1.1** (2026-06-27): the 1.7.10 mixin edition.
- **ChromaPatch 1.2.0** (2026-12-19; 1.0.3 was added on 2026-11-15): builds the patched
  Eclipse shader pack at launch. The asset names 1.7.10, not 2.9, so the launch is the
  test. 1.2.0 adds Eclipse GTNH patch 1.2.0 (Performance Mode, AgX Punchy tone mapping by
  default, held light matching torches with Photonics, Carpenter's partial shapes letting
  light through, see-through Malisis forcefields, coloured Nether portals, Manglass
  covers no longer lighting themselves white, Translucents in Reflections on in every
  preset), plus Photon patch
  1.2.0 and Unbound GTNH support. The Eclipse base stays `e89e6c6`; see
  [shaders.md](./shaders.md#eclipse-with-chromapatch).
- **Photonics NH 0.2.1** (2026-12-19, pre-release; 0.1.0 was added 2026-12-01): client
  only, with the official `Photonics-0.3.4.jar` in `photonics/`. 0.2.1 fixes the startup
  crash on Angelica 2.2.54+; 0.2.0 restores support for Angelica 2.2.48+ with vertex
  pulling on, stabilizes lamp light across loads, adds microblock lamps to reflections,
  fixes dark glass blocking light and reflections and wall-edge lines, speeds loading
  (cold load 129s to 56s, reload 35s to 12s), and makes the tested defaults the defaults
  (`preset=photonics` restores the old values). First load rebuilds the look cache once;
  turns itself off below OpenGL 4.3. Works with Angelica 2.2.54+ and older versions, so
  it no longer pins Angelica; still alpha, lower FPS in large bases, and GT LEDs and the
  AE2 controller give no light yet.
- **Euphoria Patcher 1.11.7** (2026-12-19; 1.11.6 was updated from 1.9.3 on 2026-12-08):
  installed for ChromaPatch 1.2.0's Unbound GTNH patch, with Complementary Unbound
  5.10.1's zip in `shaderpacks/`; it generated the pack and worked in game on 2026-12-19.
  The NeonTech config still has 1.11.6's values and renamed file to copy by hand.
- **BetterSprinting 1.1.3**: 2.3.0's coremod fails on 2.9 at the
  `EntityPlayerSP.onLivingUpdate` insertion point. 1.1.3 hooks through PlayerAPI 1.5.0
  instead, which the pack ships, and was installed on both sides on 2026-11-03 to test.
  It gives sprint toggle, sneak toggle and fly boost, not step assist. Newer versions break
  it, so the `gtnh-mod-updates` skill leaves it out of its checks.
- **Advanced Memory Card 1.2.0-1.7.10-GTNH** (2026-11-02): AE2 memory card with bulk
  configuration copy and P2P tunnel management. Declares no dependencies beyond AE2, and
  the copy volume defaults to 2048 blocks.
- **[WTCT](https://github.com/233max258/Wtcts-1.7.10) 1.0.63-rc1** (2026-10-11; the jar's
  hash matches that release, checked 2026-11-06): ME combined work terminal, 63-slot extended buses,
  pattern auto-upload, wireless transceiver and upgrade cards. Built against 2.9.0-RC-1
  and AE2 `rv3-beta-1073`; the pack runs `rv3-beta-1095`, so the launch is the test. It
  ships `en_US.lang`. None of its 26 late mixins (NEI, GT, wireless terminal, network)
  load: `WtctCore`'s `@TransformerExclusions("com.asdflj.wtct.coremod")` also covers
  `coremod.mixin`, so each fails with `PACKAGE_TRANSFORMER_EXCLUSION` (found
  2026-12-05). `tools/wtctexclusion/build.sh` narrows the exclusion to the coremod's
  other classes; on the client since 2026-12-05, where all 26 apply and it works in game,
  the laptop server still needs it (`docs/todo/gtnh-laptop-server.md`). Its `mcmod.info`
  has no homepage URL.
- **[GTNH Planner](https://github.com/jackwrichards/gtnh-planner-mod) 0.2.0-beta.3**
  (2026-11-09, client only; hash matches the release): in-game factory flowchart
  planner built on PlanNH. Add recipes from NEI with `+`, set a target rate or machine
  count, and it works out tiers, overclocks and machine counts. The planner button is at
  the bottom left of the inventory. The release says "Works on every GTNH 2.9 build
  from beta-1 to RC-2" and builds against RC-2's NEI 2.8.155, GTNHLib 0.11.52 and
  ModularUI2 2.3.92; it doesn't name 2.9.0 stable, so the launch is the test. Every
  release so far is a beta or alpha, though GitHub marks them stable. Plans save to
  `gtnhplanner/plans.dat` with backups beside it. Signing in to gtnhplanner.com (for
  cloud saves, shared plans and live co-editing) is optional, but the mod checks for
  updates and its bug key sends crash reports there.

## Dropped after testing

- **Smooth Third-Person Camera 2.0.0 and Cinematic Respawn 1.5.0** (added 2026-11-19,
  removed by 2026-11-20): both had issues in game and were taken out by hand. They are
  parked in `mod-sources.json`; on a retry, test Smooth Third-Person Camera together with
  Shoulder Surfing Reloaded, which drives the same camera. Their configs are still in
  `config/` (`smooththirdpersoncamera.json`, `cinematic_respawn.properties`).

- **BetterSprinting 2.3.0**: its coremod cannot find its `EntityPlayerSP.onLivingUpdate`
  insertion point under 2.9 and aborts the launch with "Could not find insertion point".
  The 1.1.3 jar is installed instead (see above).

- **deconfigintegration 1.0.2**: its late mixins still declare Draconic Evolution's
  `IConfigurableItem` interface on IC2 and Avaritia classes. 2.9's Draconic Evolution no
  longer has that class, the failed transform poisons the class cache, and Avaritia then
  aborts pre-init with `NoClassDefFoundError`. Removed; each mod's own config file is
  enough.

- **Fancy Block Particles 2.4.1** (removed 2026-11-17): it needed Angelica's Particle
  Batching disabled to stop particles rendering at the hand (Angelica#2237), which cost
  particle batching for the whole pack, so it was not worth keeping. Its jar is in
  `backups/removed-mods/2026-11-17/`; `enable_deferred_batching` is back to `true` and
  `config/FBP/Particle.properties` is back to `fancyRain=true` and `fancySnow=true`.

- **Functional Storage 1.2.3** (removed 2026-11-17): Storage Drawers already covers the
  drawer and controller role, and its fluid and essentia drawers and generator upgrades
  were not needed. Its jar and `config/functionalstorage/` are in
  `backups/removed-mods/2026-11-17/`.

- **Spark 1.10.19** (removed 2026-11-18): its async profiler crashes the JVM on Java 25
  (`SIGSEGV` in `VMThread::nativeThreadId`, 2026-11-10), and LagGoggles, Opis and JFR
  cover profiling. The jar is in `backups/removed-mods/2026-11-18/`.

- **Touhou Little Maid** (`touhou_little_maid-bc127db.jar`, a 1.7.10 port; tried and
  dropped 2026-11-18): it crashed five times that day, on a creeper spawn
  (`ClassCastException` in `CreeperJoinWorldEvent`), in two render handlers with an empty
  hand and on using a model coupon. `config/touhou_little_maid/` and
  `touhou-little-maid-server-pack/` are in `backups/removed-mods/2026-11-18/touhou_little_maid/`.

## Runtime notes from the first successful launch

- **Programmable Hatches**: three optional compat mixins have no target in 2.9
  (`GuiInterfaceTerminalX`, `GregtechWailaDataProvider`,
  `FluidPatternTerminalRecipeTransferHandler`). Its own hatches load; only those
  cross-mod hooks are inactive.
- **NH-Utilities** logs `lang files not found` at startup; that is its own translation
  file, harmless.

- **ModernKeyBinding 2.1.0**: 2.9's Controlling 2.1.10 ships built-in key combo support
  and throws `IllegalStateException: Controlling now ships built-in key combo support and
  is incompatible with ModernKeybinding (mkb)` from `Controlling.init`. Removed; use
  Controlling's own combo support.

## Overlap with 2.9 changes

- **Dropped because the pack ships them**: Extreme Sound Muffler Legacy and
  FalsePatternLib. A second copy of either is a duplicate mod id; the old
  FalsePatternLib 1.10.7 would also shadow the 1.12.2 that LagGoggles and other
  FalsePattern mods load against.
- **Functionally overlapped, not in conflict**: Waystones against the ServerUtilities
  `/warp` commands this setup enables. Keep or drop by preference; neither fights the
  other.
- **Retargeted, not broken**: GTNHRates' `ic2CropsYield` key now multiplies CropsNH
  drops through `mixins/late/CropsNH.java`. The setting name is stale; the value still
  does its job.
- **Partly redundant**: Programmable Hatches' large buffer hatches overlap with 2.9's
  bus rework, which deprecated Super Buses and let regular input buses carry more than
  16 slots. Its 0.2.1 build targets 2.9, so it stays a choice rather than a conflict.

## Scripts

- **`scripts/simplestorage_gregified.zs`**: carried from 2.8.4. It removes EZStorage's
  default recipes and rebuilds them from GT materials. Every block and item id it uses
  (`storage_core`, `storage_box`, `condensed_storage_box`, `hyper_storage_box`,
  `crafting_box`, `input_port`, `portable_storage_terminal`) still exists in EZStorage
  1.8.3 (rechecked on the 2026-11-15 bump).
- **`scripts/gtnl_disable_vein_pickaxe.zs`**: written 2026-11-18. It removes GTNL's Vein
  Mining Pickaxe recipes and hides it in NEI; see
  [GTNL, re-added](#gtnl-re-added-on-2026-11-18). The server needs it too. **On a
  dedicated server the assembler removal misses at startup** ("Could not find recipe to
  remove!", tested 2026-11-19): GTNL adds that recipe after MineTweaker's first script
  pass. `minetweaker reload` in the console once the server is up removes it. In Omni
  Server, a quick command "MineTweaker reload" (`minetweaker reload`) with **Run when the
  server has started** on sends it at each start; the laptop's `gtnh` launcher
  (`machines/legion/minecraft-servers/gtnh-server.nix`) does the same. `start.sh`
  doesn't. Single player isn't affected, and the crafting-table recipe
  and NEI hiding work either way.

## Quest data

- **Twist-Stuff**: installed from the 2.9 set in
  [AdityaVG13/Twist-Stuff](https://github.com/AdityaVG13/Twist-Stuff) (last commit
  2026-08-27). The `TwistSpaceTechnology` folders sit in the server and client
  `config/betterquesting/DefaultQuests/{QuestLines,Quests}`, and its line is inserted
  after "Mass Processing" in `QuestLinesOrder.txt`. The repo's order file omits the
  123Technology line, so only the Twist line was added. New worlds pick it up from
  `DefaultQuests`; existing worlds need `bq_admin default load`. It is a community
  questbook: Twist 0.8.0 ships no BetterQuesting data of its own.

## Mod configs

The per-mod settings for GTNHRates, EZNuclear and NH-Utilities are in
[config-tweaks.md](./config-tweaks.md#added-mod-configs).
