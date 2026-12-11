# Omni Crafter for modern Minecraft

**Goal:** a modern version of Omni Crafter (the 1.7.10 GTNH crafting overlay, called
Craft Chain until 2026-12-11), so its chain planning and crafting from inventory work in
GregTech packs on current Minecraft. NeoForge 1.21.1 comes first; a 1.20.1 Forge build
for GregTech Odyssey comes later from the same codebase. The port is also a UX overhaul:
the 1.7.10 version works, but it fights the inventory, it has to be closed to reach
things, and a new player needs it explained.

Added 2026-12-11.

## What's already in the repo

- 1.7.10 source: `~/Projects/omnicrafter` (renamed in `51182e6` on 2026-12-11). Its
  `chain/` package (2.7k lines, 10 test files) has no Minecraft imports and copies over
  as is. `nei/` (5.4k) is NEI-specific and gets rewritten. `ui/` (13.5k) keeps its layout
  and click logic, but every draw call changes.
- Test pack: Prism instance `Cosmic Frontiers`. It's 1.21.1 on NeoForge 21.1.233, with
  EMI 1.1.24, AE2 19.2.17 plus ae2wtlib, Create, and GTCEu 8.0.0. GTCEu ships as
  jar-in-jar inside `cosmiccore-1.21.1-0.22.5.jar`, so no `gtceu` jar sits in `mods/`.
  It also has no JEI (checked 2026-12-11).
- Engine: `~/Projects/omnicrafter-modern` (`930d5d9` scaffold, `9b22253` engine). It
  has the NeoForge 21.1.233 MDK with EMI 1.1.24 and the `chain/` planner (91 tests
  passing). `emi/` turns EMI's crafting-table recipes into grids and reads the
  inventory; `run/CraftRunner` fills each batch through EMI and shift-clicks the
  result. Machine categories aren't grid steps yet. The test key **O** plans and
  crafts the hovered item. It worked in Cosmic Frontiers on 2026-12-11: wood recipes
  crafted, and items with no way to make them listed what was missing.
  `tools/run-client.sh` runs the dev client on NixOS.
- Omni Utilities already finds the mod under either name
  (`compat/OmniCrafterCompat.java` in `~/Projects/ezminer-balanced`).

## Steps left

1. **UI redesign through picks pages before any UI code.** Rounds:
   1. Layout beside EMI, and living with the inventory so nothing needs closing.
   2. Getting started, so a new player needs no explanation.
   3. Fold the six tree views into fewer.
   4. Tabs, plans and the HUD.
   5. Theme presets. The clean dark look is the default; no pixel-MC style.
2. **Later:**
   - AE2 terminal crafting and requests.
   - GT-specific parts (`GtSaver`, multiblock counts).
   - The 1.20.1 Forge build for GregTech Odyssey.
   - A modern Omni Utilities port. Its source in `~/Projects/ezminer-balanced` was about
     96k lines on 2026-12-11, with 30 files tied to GregTech. The user wants it
     eventually because they like how it works better than the alternatives.

## Research

- **EMI API** (DeepWiki on `emilyploszaj/emi`, 2026-12-11):
  - `EmiApi.getRecipeManager().getRecipesByOutput(stack)` lists every recipe that makes
    an item.
  - `EmiRecipeFiller.performFill(recipe, screen, type, destination, amount)` fills a grid
    from a `StandardRecipeHandler`.
  - Without EMI on the server, filling falls back to client slot clicks. The fallback
    for our own runner is `MultiPlayerGameMode.handleInventoryMouseClick`, the same
    route as 1.7.10's `windowClick`.
- **JEI transfer** (DeepWiki on `mezz/JustEnoughItems`, 2026-12-11): JEI's default
  transfer handler refuses to fill a grid unless JEI is on the server. So JEI would only
  ever be a second adapter.
- **1.21.6 GUI rewrite** ([NeoForge primer](https://docs.neoforged.net/primer/docs/1.21.6)):
  drawing is split into a prepare phase and a render phase, and text colours must
  include alpha (ARGB). 1.21.1 code will need a pass to move past it, so keep drawing
  behind a thin `Theme`/`Fx` layer of our own.
