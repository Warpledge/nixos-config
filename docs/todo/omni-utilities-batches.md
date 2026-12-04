# Omni Utilities quick-todos, in batches

**Goal:** work through the Omni Utilities items in `quick-todos.md` from easiest to
hardest, a batch per session, so each session stays small. The numbers below are the
item numbers in `quick-todos.md`; tick an item off there and here when it ships.

Added 2026-12-03.

## What's already in the repo

- Omni Utilities source: `~/Projects/ezminer-balanced` (16-pre15 on 2026-12-03). Its
  `AGENTS.md` has the build and lookup steps; build with `./gradlew spotlessApply build`.
- CraftChain source: `~/Projects/craftchain`. Its plans (`ui/PlansView.java`) and the
  plan widget it hands Omni Utilities (`ui/OmniBridge.java`, through the HUD widget API
  added in 16-pre15) are where items 7 and 8 live, so those two are CraftChain changes.
- Each built jar goes into the 2.9.2 client's `mods/` folder (the old one moved to a
  dated `mods.bak-*` folder first).

## Batch 1: small and contained (this session)

- **7.** Edit the amount of a saved custom plan or a multiblock import (CraftChain
  `PlansView`).
- **8.** Plan widget shows the nested sub-crafts, not only the end result (CraftChain
  `ui/PlanHud.java`, registered with Omni Utilities through `OmniBridge`).

**Status (2026-12-03):** decided: item 7 gets an import count prompt, editing of
linked cards (changing the link's ×n) and a visible amount control on hover; item 8
gets a tree of plan cards, each expandable into its sub-crafts, with a depth setting.
Layout picks are on the "Craft Chain Plan Picks" artifact.

**Status (2026-12-03):** built in craftchain `d499d2c` and installed as
`mods/craftchain-d499d2c.jar`; not yet tested in game. The amount field opens over the
card's count; a card fed by several links says to set each link's ×n instead.

## Batch 2: one feature each, medium

- **5.** HUD settings panel: section dividers and headings, and a clear mark on which
  settings are shared by every view and which belong to one view
  (`client/gui/settings/EditPanel.java`, `LookRows.java`). Layout choice goes through a
  picks page. Moved from batch 1: the rows span about 1,000 lines.
- **9.** Large Solar Overpressure Array (GT Steam Reborn) offers only nickel blocks in
  the multiblock editor; iron and silver are valid. Find why its material channel
  stops at one tier (`client/multiblock/MbTiers.java` probes tiers from the
  structure's hints), fix it, then check other multiblocks for the same miss.
- **3.** Ctrl+number mode switching (Ctrl+1 mining basic, Ctrl+1+1 fuzzy), with a popup
  where the double-Alt block mode notice shows; move the switch popup there from the
  top-left info panel. Key chords and the popup look need a picks page.
- **4.** Low, choppy FPS while dragging widgets in layout mode
  (`client/menu/widget/WidgetLayout.java`). Profile first; CraftChain's plans had the
  same issue, fixed by reading the pointer each frame (craftchain `70239a2`).

## Batch 3: broad passes

- **6.** Harvest animations: textureless grass icon and white particle spam with
  shaders, then a quality pass on every animation (`client/effects/`). Needs the
  shader pack in use to reproduce.
- **1.** Highlight the items a planned multiblock needs inside the player's inventory
  and open containers.

## Batch 4: inspection mode (several sessions, plan first)

- **2.** Inspection mode with sub-modes per network (GT cables, pipes, AE2, Ender IO),
  x-ray routing with connection, input and output points, a boxed base view that
  rotates like the multiblock editor, and later live widgets. Build Grid Scope first
  (GT energy net load, EU/t, amps, losses, warnings, a panel and a Grid Monitor
  block; server-side scan synced to the client), then the Contents sub-mode (the
  Locator). Needs its own plan approved before any code.

## Not in these batches

The CraftChain AE2 pattern item and the Performance item in `quick-todos.md` stay
there.
