# Omni Utilities for modern Minecraft

**Goal:** Omni Utilities' Alt-menu tools on Forge 1.20.1 for GregTech Odyssey, as a
trimmed rewrite of the 1.7.10 GTNH mod rather than a line-for-line port, the way Omni
Crafter was ported. Each tool keeps its core behaviour; settings, menu looks and view modes
are cut down, and the code uses what 1.20.1 offers (capabilities, AE2's public grid API,
`RenderLevelStageEvent`, `ForgeConfigSpec`) instead of 1.7.10 workarounds.

Added 2026-12-20.

## What's already in the repo

- 1.7.10 source: `~/Projects/ezminer-balanced`, about 96k lines.
- 1.20.1 mod: `~/Projects/omniutilities-modern`. It has the trash slot (`ce05dcb`,
  2026-12-13), from Phase 0 the mode registry, per-tool server switches and the GTO
  compile-only dependencies, from Phase 1 the Alt menu wheel, from Phase 2
  Inspect and from Phase 3 Block Swap and Farming. Its `CLAUDE.md` has the build and layout.
- Test pack: Prism instance `GregTech.Odyssey-0.6.0-dev37` (Forge 47.4.29, Java 25). It
  ships its own GTCEu fork with no `BlockPattern`, AE2 15.2612.8, Curios, EMI only (no
  JEI), FTB Ultimine and Effortless Building Expanded (checked 2026-12-20).

## Scope

**Kept:** the Alt menu as the hub, Inspect + Find, Block Swap, Farming (harvest and
replant), Building (to replace Effortless Building in the pack), Logistics
(Insert/Extract), Select (copy/paste, GT covers), Pipes (swap and lay GT and AE2 runs) and
Measure.

**Cut:** chain mining and its settings (GTO tunes FTB Ultimine itself), tree felling,
Minesweeper and Sudoku, Guide, Prospecting, the Rail, Strip and Carousel switchers, the
second menu theme, the Look panel's other options, the settings previews, ModeCustom,
the whitelist editor, and the Belt (the pack's ToolBelt mod stays; warpledge, 2026-12-22).

**The wheel is ported as it is, not redesigned** (warpledge, 2026-12-20). It's the 1.7.10
Ring exactly as the GTNH 2.9.3 Omni client has it set in `config/omniutilities/
omniutilities.cfg`'s `menulook` block, with those values as the only look (no Look panel):
Graphite theme, `ringSize=100`, `ringOpacity=88`, `ringAnchor=0` (screen centre),
`ringGroups=1` (inner ring of views, modes per view from `modeViews`), `ringLabels=1`
(text), `ringShade=1`, `ringPanel=2` (pills either side), `dim=60`, opening animation,
double-tap Alt, number keys, scroll cycles sub-modes, mode colours and gear, animated
sub-mode tiles, and the settings, undo, redo, blocks and widgets quick buttons. Only parts
tied to cut tools (Mining, Games, Guide) go; a quick button or outer-ring action stays
hidden until its tool or feature is ported. The round 1 and 2 picks pages (Rail, then a
trimmed wheel) were dropped for this.

**Dropped:** Multiblock (warpledge, 2026-12-22). GTO's GTCEu terminal already previews and
builds multiblocks from the inventory or ME with mirror, replace and demolish modes. Going by
GTO 26.12.9's jars (not tried in game), it also has replays of a machine's last plan, tier and
hatch picks, structure diagnosis with in-world highlights, a missing-materials list, and a
placement planner with templates of several machines, presets and live projection. Not
covered: plans a team shares live, pulsing marks on needed items in inventories, and an
always-on checklist.

## Phases

Each phase is built, installed in GTO, tested by warpledge and committed before the next,
one session each. UI goes through a design-picks page first.

- [x] **0. Groundwork** (2026-12-20): JDK 21 build, GTO jars compile-only, `Mode`
  registry and synced choice, `[tools]` server switches, `Compat` guard.
- [x] **1. Alt menu** (2026-12-20, `5d90ae2`): the Ring as above, checked in GTO by
  warpledge. Undo, redo, Settings, widgets and Building's modifier and tile settings are
  hidden until their features land; each tool adds its settings in `MenuRow.of`. The
  client config's `showUnported` lists unported tools for testing (on in Dev 36).
- [x] **2. Inspect + Find** (2026-12-20, `a74dbf5`): GTCEu cables, laser and optical
  pipes, fluid and item pipes, AE2 grids, Open Parties and Claims; panel cut to Overview,
  Warnings and Find, Find over EMI's index. Checked in GTO by warpledge. GTO's pipes hold
  nothing, so flow comes from the end blocks; Find doesn't darken the world round its hits.
- [x] **3. Block Swap + Farming** (2026-12-21, `69d75c9`): Area, Surface, Paint, Line and
  Shape, plus harvest, replant and planting. Checked in GTO by warpledge. Natural blocks
  swap as in GTNH (`[swap] placedOnly` limits it to placed ones); GT pipes wait for Phase 5.
- [x] **4. Building + Logistics** (2026-12-21, `0a37513`, 0.2.1): all 14 shapes, with hollow, skeleton, thickness and start
  options, mirror/radial/array, break shapes and Replace; the slope's raised edge and the
  hotbar palette are cut (picks, 2026-12-21). In-world
  placing uses the player's normal reach, and three Reach Upgrades add 2 blocks each, +6 in
  all (warpledge, 2026-12-21), in place of GTNH's 16 to 48. Every point has to be in reach
  when it's set, and the player walks between points to stretch a shape, as in Effortless
  Building: GTNH's far placing felt like god mode.
  Shapes are capped at 256/512/1024/2048 blocks and 16/32/48/64 a side by upgrade. The
  upgrades are crafting-table recipes, since GTO drops other mods' GregTech ones. Checked in
  GTO by warpledge. 0.2.1 is on the laptop's server. Left: take Effortless Building out of
  the pack once warpledge says so.
- [x] **5. Select, Pipes, Measure** (2026-12-22, `a68ab94`, 0.3.0): Select follows Building's reach
  rule and caps, and copies GregTech settings and covers. The server keeps the copy, so
  settings never pass through the client. Contents are never copied, and a cover's filter
  costs a filter. One click swaps a whole pipe run (server limit 4096) if the clicked pipe is
  in reach; Lay takes every point in reach. Select, Pipes and Building pay from the inventory,
  then AE2 through a linked wireless terminal. The Selection editor waits for Phase 8. Tested
  by script in a Dev 37 copy, with every mod's keys and shaders; warpledge hasn't played it
  yet. It's on the Dev 37 client and the laptop's server.
- [x] **6. Belt on Curios:** dropped (warpledge, 2026-12-22). The pack's ToolBelt mod does it.
- [x] **7. Multiblock:** dropped, see above. The unported `MULTIBLOCK` mode is still in the
  mod's code, hidden; take it out with Phase 8.
- [ ] **8. 3D editor** (warpledge's idea, 2026-12-21; after every tool is back): one in-world
  editor for Building and Select, simpler than GTNH's and doing more. Middle-click
  in Building opens it at the cursor to add, move and resize shapes before placing them;
  placing by clicks stays. It works in a box round the player whose radius grows with
  upgrades. GTNH's `SelEditor` and `MbEditor` already share a panel framework
  (`client/editor`) to start from. Round 1 of its picks page, "Omni Utilities 3D Editor
  Picks" (2026-12-22, private: <https://claude.ai/artifact/Fgsivg8F13E27DmJCGy5uv>), waits
  for warpledge's picks.
- [ ] **9. Progression:** ground the tools in survival so the full editing power isn't there
  from the start. One idea is a powered machine or block that the editor needs; until then
  the player opens it directly. Not designed yet.
