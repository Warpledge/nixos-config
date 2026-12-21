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
  2026-12-13) and, from Phase 0, the mode registry, per-tool server switches and the GTO
  compile-only dependencies. Its `CLAUDE.md` has the build and layout.
- Test pack: Prism instance `GregTech.Odyssey-0.6.0-dev36` (Forge 47.4.29, Java 25). It
  ships its own GTCEu fork with no `BlockPattern`, AE2 15.2612.8, Curios, EMI only (no
  JEI), FTB Ultimine and Effortless Building Expanded (checked 2026-12-20).

## Scope

**Kept:** the Alt menu as the hub, Inspect + Find, Block Swap, Farming (harvest and
replant), Building (to replace Effortless Building in the pack), Logistics
(Insert/Extract), Select (copy/paste, GT covers), Pipes (swap and lay GT and AE2 runs),
Measure, and the Belt on Curios.

**Cut:** chain mining and its settings (GTO tunes FTB Ultimine itself), tree felling,
Minesweeper and Sudoku, Guide, Prospecting, the Ring, Strip and Carousel switchers, the
second menu theme, view modes, animated mode previews, the settings previews, quick rows,
ModeCustom and the whitelist editor.

**Deferred:** Multiblock. GTO's GTCEu terminal already previews and builds multiblocks
from the inventory or ME with mirror, replace and demolish modes. Try it first, then pick
between dropping Omni's builder, a thin Omni UI over GTO's `multiblockpro` builder, or the
full planner port.

## Phases

Each phase is built, installed in GTO, tested by warpledge and committed before the next,
one session each. UI goes through a design-picks page first.

- [x] **0. Groundwork** (2026-12-20): JDK 21 build, GTO jars compile-only, `Mode`
  registry and synced choice, `[tools]` server switches, `Compat` guard.
- [ ] **1. Alt menu:** picks page for a streamlined Rail-based layout, then one switcher
  and one theme.
- [ ] **2. Inspect + Find:** GTCEu pipe nets, AE2 grids, capabilities for the rest;
  panel cut to Overview, Warnings and Find.
- [ ] **3. Block Swap + Farming.**
- [ ] **4. Building + Logistics:** trimmed shape list chosen on a picks page.
- [ ] **5. Select, Pipes, Measure:** GT covers copied with Select.
- [ ] **6. Belt on Curios.**
- [ ] **7. Multiblock:** the decision above.
