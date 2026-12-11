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

1. **UI redesign through picks pages before any UI code.** Each page's source is in
   the repo's `design/`.
   - **Round 1, layout and flow (done 2026-12-11):** "Omni Crafter Layout Picks"
     artifact. Picked `Q1B Q2A Q3B | extras: keys, pause, slotbar, hotkey`:
     - The panel is a drawer attached to the crafting window's left edge, and it
       moves with the window.
     - When closed, it folds to a 30 px rail showing the target and run progress.
     - A search field and clicks in EMI's list set the target; the O hover key stays.
     - Key hints run along the bottom, clicking the inventory pauses a run, and a
       progress line sits on the result slot.
   - **Round 2, trees, browsing and plans (done 2026-12-11):** "Omni Crafter Tree
     Picks" artifact. Picked `Q1A Q2A Q3A Q4A Q5A | extras: branch, tools, lanes,
     mini, hud`:
     - The drawer shows the chain as a foldable outline tree with a status chip per
       row: have, N× craft, ⚙ machine, or short.
     - ⤢ widens the drawer across the screen, the crafting window slides to the
       right edge, and EMI's list hides until it folds (⤡ or Esc). The tree opens
       in the Tree view. Flow and Outline are the other two tabs; the 1.7.10 Cards,
       Stages and Lanes views are dropped.
     - EMI's Favorites and Craftables sidebars get a corner count of how many could
       be made through the whole chain, and a click targets the item. There's no
       Browse tab of our own.
     - Plans get their own planner screen, opened from the drawer's Plans button or
       a key anywhere. The drawer shows the active plan's next craft.
     - Extras: hovering lights the branch, a tools strip sits above the tree, Flow
       can group by maker into bands (the old Lanes), big trees get a minimap, and a
       plan HUD shows while playing.
   - **Round 3, getting started (done 2026-12-11):** "Omni Crafter Start Picks"
     artifact. Picked `Q1A Q2C Q3A Q4A Q5A | extras: replay, legend, crumb, hud`:
     - The empty drawer offers ways to start: the search, a line saying an EMI click
       works too, and tiles for what the inventory can make now.
     - Hints are a four-step tour on first open (drawer, search, EMI's list, the
       fold button) with Skip, and nothing after it. A ? button replays it.
     - A short row (red) opens in place on a click: have and need, then buttons for
       its recipes in EMI and for making it the target. Targeting it leaves a ←
       link back to the old target.
     - At a machine step, Craft makes the machine's inputs, then a card says what
       to put in which machine. Continue lights up once the output is in the
       inventory; it doesn't continue on its own. The plan HUD shows the same step.
     - An EMI click targets at once. Until the first craft, a note under the
       target says EMI's recipes are on R while the drawer is open.
     - A chip legend (have, craft, machine, short) sits above the tree until the
       first craft.
     - Open issue: under the target row, note and legend, the drawer only has room
       for about four tree rows.
   - **Round 4, theme presets (done 2026-12-11):** "Omni Crafter Theme Picks"
     artifact. Picked `Q1A Q2A Q3A Q4A Q5A | presets: slate, midnight, mocha |
     extras: cb, motionset, scale, pack`:
     - Three presets ship: Slate (the rounds 1 to 3 look, default), Midnight (navy,
       cornflower accent) and Mocha (Catppuccin Mocha base and mauve, peach for
       machine steps). Ember, Moss, Steel, Paper and High contrast were turned down.
     - Players pick a preset and can swap its accent from a row of swatches; no
       full colour editor or share code.
     - Panels are frosted: mostly opaque with a soft blur.
     - Rounded shape as mocked: 10 px panels, pill chips.
     - Text uses a clean font bundled with the mod (IBM Plex Sans and Mono, open
       licence), drawn through Minecraft's TrueType font support. Not Minecraft's
       pixel font.
     - Full motion by default, as 1.7.10: the drawer wipes open, rows slide in, the
       current step glows, made chips pop and the tree grows its branches.
     - Extras: a colour-blind status set (blue for have, orange for short, symbols
       kept), motion as a player setting (full, calm, off), the mod's own UI scale
       apart from Minecraft's GUI scale, and a modpack-set starting preset.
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
