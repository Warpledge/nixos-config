# Omni Crafter for modern Minecraft

**Goal:** a modern version of Omni Crafter (the 1.7.10 GTNH crafting overlay, called
Craft Chain until 2026-12-11), so its chain planning and crafting from inventory work in
GregTech packs on current Minecraft. NeoForge 1.21.1 came first; the 1.20.1 Forge port
now runs in TerraFirmaGreg and serves GregTech Odyssey too. The port is also a UX overhaul:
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
  result. Machine categories aren't grid steps yet. It worked in Cosmic Frontiers on
  2026-12-11: wood recipes crafted, and items with no way to make them listed what was
  missing. `tools/run-client.sh` runs the dev client on NixOS.
- UI slice 1, the drawer (2026-12-11): rounds 1, 3 and 5's drawer on crafting tables
  and the inventory, with search, EMI-click (until 0.1.1, below) and O targeting, the
  outline tree, Craft, Stop (Esc) and pause on a slot click, and the rail. Checked in the dev client only,
  not yet in Cosmic Frontiers.
- UI slice 2, crafting feedback (2026-12-11): round 6's picks. Paced runs (a beat per
  fill, Shift skips it), flights that fill their rows, the progress strip, "✓ Made",
  the red failed row with Retry, grid outlines and sounds (a `sounds` setting). Checked
  in the dev client; the jar is in Cosmic Frontiers' `mods/`.
- UI slice 3, the tree in the drawer (`ca2df46`, 2026-12-11): rounds 7 and 8's picks.
  The slot tree top down with stepped zoom, drag pan and recentre, the part card on
  click, Tree and Overview icon buttons, and the height tab under the drawer. Checked
  by warpledge in Cosmic Frontiers.
- UI slice 4, cards around the drawer (`d1af580`, 2026-12-11): rounds 9 and 10's picks.
  Header and tag cards above the window line, raw materials, history and progress
  cards below it (the height tab is gone), Craft as an icon, Browse with whole-chain
  counts and one-short items, EMI sidebar counts, the side tab with auto-expand and a
  folded target card, and a recipe picker in the part card with saved picks. Also
  fixed: the planner now prefers recipes the inventory can make, as the 1.7.10
  Overlay did (sticks planned through bamboo without it; a test guards it), and
  "Made 1 Air" on first open. Checked by warpledge in Cosmic Frontiers.
- Omni Utilities already finds the mod under either name
  (`compat/OmniCrafterCompat.java` in `~/Projects/ezminer-balanced`).
- 1.20.1 Forge port (2026-12-13): worktree `~/Projects/omnicrafter-1201`, branch
  `1.20.1-forge`, commit `6043bfb`. `./gradlew build` passes and 101 tests pass;
  `omnicrafter-1.20.1-0.1.0.jar` is in TerraFirmaGreg's `mods/`. In-game untested: the
  drawer, mixins, keybind and EMI integration all need a session.
- Browse round 11 (2026-12-13): picks `Q1A Q2A Q3C | extras: none`. AE dark wells
  replace the green borders, a 16–32 px stepper sits in the header, counts show only
  above 1, and the panel shadow is centred. Picks page `design/round11-browse-picks.html`.
- Amount round 12 (2026-12-13): picks `Q1A Q2A Q3C Q4C`, with the max number in
  MAX's tooltip. The header runs name and Browse, the amount, then the state line;
  the Shift 16 and Ctrl 64 hints sit in the − and + tooltips; MAX sets the chain's
  limit; clicking the number types an amount (Enter sets it, Esc cancels); a ready plan
  shows a check on the icon instead of a state line; Craft is a progress pill in the
  view pane's corner; Browse counts draw over the icons.
  Picks page `design/round12-amount-picks.html`.
- Browse round 13 (2026-12-13): picks `Q1A Q2A Q3A`. Browse turns the drawer top
  into a search field with an icon-size glyph, GTNH's ten category buttons and a
  sort arrow (NEI order, amount, name, mod); the mod order puts sticky headers over
  each mod's section. Search takes `@mod`, `$tag`, `#tooltip` and `-term`. SHORT
  ITEMS and its scan are gone; the craftable count sits on the bottom line.
  Picks page `design/round13-browse-picks.html`.
- Browse round 14 (2026-12-13): picks `Q1B Q2A Q3A`. Browse owns the whole panel
  (no target/amount cards, no raw materials or history). Search and categories are
  pill cards, each with its control at the right; sections get a colour per mod,
  a chevron, collapse on click and pin in their own strip above the grid; the sort
  pill is labelled NEI / AMT / NAME / MOD. Picks page
  `design/round14-browse-fill-picks.html`.
- Tree round 15 (2026-12-15): picks `Q1B Q2A | extras: keys, remember, follow`. The
  part card stays the floating card beside the slot; a corner minimap appears in the
  tree only when the chain does not fit at the current zoom (status-coloured
  silhouette, accent viewport, click or drag to move); arrow keys walk a focus ring
  between slots, Enter opens the part card, F fits the tree and Tab switches
  Tree/Overview; zoom and pan come back per target in a session; a run keeps the
  step being crafted in view. Picks page `design/round15-tree-picks.html`.
- Browse scroll fix (2026-12-15): the scrollbar stays inside the panel, scrolling
  stops with the last row in view, and the thumb is drawn only when the rows
  overflow.
- UI polish (2026-12-15): item hovers show the full item tooltip plus the drawer's
  status lines; Browse header contrast, category selection, slot hover and tooltips
  are clearer; the view switch icons and active state, Overview root row and craft
  tint are refined and tooltips name the F and Tab keys.
- Interface pass 2 (2026-12-15): remove panel shadows; keep the Browse hover ring
  inside the slot; anchor the view icons while status lines come and go; History's
  +N opens a popup with every entry; auto-expand keeps the whole drawer frame open,
  gaps included; find TFC advanced shaped/shapeless crafting recipes from the
  planner's fallback index and show "✓ in inventory" for an in-stock target.
- GT tool recipe matching (2026-12-15): ignore the top-level `Damage` tag and
  accept recipe result NBT as a subset of the selected stack's NBT, so saved GT
  tools carrying `Damage:0` and derived `GT.Tool` stats (Harvest Level, Tool Speed,
  Default Enchantments) plan from recipe outputs holding only `MaxDamage`.
- Controls (2026-12-15): change the default "Plan the hovered item" keybind from O
  to C; drop Tab view switching and never consume Tab in the drawer, so Tab closes
  the screen when it is the inventory key. View icons still switch Tree/Overview.
- Phase 3 storage (2026-12-16): AE2 crafting terminal and Crafting Station side-container menu adapters (semantic result/grid slots, network stock), pulling tools/ingredients, stashing outputs/leftovers/fetched tools and making room with `stashInStorage` default true. Artisan Table investigated and deferred (custom 2 material + 2 tool slots, 6x6 pattern screen, display-only EMI recipe). Minimal world Crafting Station test passed; TFG AE2 terminal test passed with native `CRAFT_ITEM` packet (vanilla result click does nothing), crafting Bronze Rod ×1 and ×3 from ME network stock/tool and returning grid placeholders/tool to the network.
- 1.20.1 Forge drawer controls (2026-12-15, round 16): picks
  `Q1A Q2A Q3A Q4A | extras: tray, craftspare, tieroffer, savedtag`. A strip above the
  tools row holds the Save materials leaf and tier chips (Steam to IV), the saved-summary
  tag and a live depth stepper (plan and can-make search together, Shift steps 5); tools
  chips open the inventory/storage picker with wear bars, uses left, Auto and
  `Craft a spare…` recipes; the part card footer has quick-craft sub-chains (Back or a
  finished craft returns) and Stock only/Craft it; the recipe picker's label opens the
  full recipe tray; a failed run shows a red strip with Retry step, Skip and Stop and
  turns its slot red; holding a higher-tier GT machine offers Switch/Not yet. Picks page
  `design/round16-drawer-controls-picks.html`.
- TFG Artisan Table (2026-12-17): its `tfg:artisan_table` EMI recipes
  (`emi/ArtisanTable`, guarded reflection, no TFG compile dependency) plan on the Artisan
  Table screen only: 1-2 material stack slots, two kept tool slots and a 6x6 pattern. The
  drawer gates recipes per screen (2x2 in the inventory, grid recipes elsewhere, Artisan
  only on its screen; `NEEDS_TABLE` names both), wraps tool chips onto more lines, fills
  slots and clicks pattern cells through TFC's `ScreenButtonPacket` (resetting a stale
  pattern), then shift-clicks the result and cleans up; verified in TFG for ×1/×2 prints, a
  casting mold and the ×4 recipe (tools kept/worn, stop cleanup, no errors). Jar
  `e16bcc693af1c0aa3da256e6ac116efbd99ac00fa5398d51fe446cff825b35c5`.
- TFC/TFG knapping (2026-12-17): `tfc:knapping` recipes from the client recipe manager
  (including TFG KubeJS additions and custom `tfg:*` types) are read through guarded
  reflection (`emi/Knapping`, `emi/ScreenButtons`) as one-slot grids with a 5x5 pattern
  bitmask. The drawer hooks `KnappingScreen`; planner gating allows only recipes matching
  the screen's knapping type and held stack (`mode=knapping`); `CraftRunner` sends TFC
  `ScreenButtonPacket` presses for the off cells, takes one craft per opening and counts
  clay/fire-clay results when TFC closes the screen after consuming the held stack. TFG
  verified a stone axe head (loose granite ×2), unfired ingot mold ×2 (clay ×5) and flint
  axe head (flint ×2); no errors. Jar
  `a7c7525da7ab6bedb549998e90274a3124a10f97232edc50c4bcdec946a6c7ab`.
- 1.20.1 Forge drawer look (2026-12-22, round 17): picks
  `Q1C Q2C Q3A shade=70% Q4A Q5C Q6B Q7A Q8B Q9A Q10A Q11A Q12A speed=200ms | motion off:
  none | helps: match, less, eta`. Notes: the tier stays left of the settings button; R and
  U open EMI from the panel; the part's figures name its mod at the bottom; raw materials
  get history's "+N"; a line divides Browse's categories from its grid. Asked with them:
  errors, finished crafts and other messages must not push or warp the UI, so they share one
  fixed row at the panel's foot. Picks page `design/round17-drawer-look-picks.html`.

## Steps left

1. **UI redesign through picks pages before any UI code.** Each page's source is in
   the repo's `design/`.
   - **Round 1, layout and flow (done 2026-12-11):** "Omni Crafter Layout Picks"
     artifact. Picked `Q1B Q2A Q3B | extras: keys, pause, slotbar, hotkey`:
     - The panel is a drawer attached to the crafting window's left edge, and it
       moves with the window.
     - When closed, it folds to a 30 px rail showing the target and run progress.
     - A search field and clicks in EMI's list set the target; the O hover key stays.
       Dropped in 0.1.1 (2026-12-23): EMI keeps its own click, and C over an item in
       EMI or a slot sets the target.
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
     - An EMI click targets at once (C since 0.1.1). Until the first craft, a note under the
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
   - **Round 5, the compact drawer (done 2026-12-11):** "Omni Crafter Compact Picks"
     artifact, after the first drawer build felt cramped at the window's height.
     Picked `Q1B Q2A Q3F Q4A Q5A | extras: oneline`:
     - The text is Inter (not Plex), cut static from the variable font by the mod's
       `tools/make-fonts.py` and drawn 1:1 at the screen's pixel size.
     - The drawer matches the crafting window's height; the whole bottom bar (a thin
       grip, key hints in its tooltip) toggles full height, where all four corners
       round. The full-tree button goes in that bar's left corner later.
     - The target's icon, name and amount are the header, beside a search button
       whose bar grows over the header while searching.
     - What the target takes is one line of tinted tags (ready or short, machine
       steps; no craft count) with a small Craft button.
     - Tree rows are 20-unit pills starting at their indent, filled with the status
       colour as far as stock covers them; numbers only where they add one (have/need
       when short, N× past one craft). Clicking a row with children folds it.
     - The first-run notes (status colours, EMI's R key) share one dismissable line.
     - Later, as a setting: the row style as D3 (the default), D (a flat status tint)
       or D2 (a tint fading left to right, without the edge stripe).
   - **Round 6, crafting feedback (done 2026-12-11):** "Omni Crafter Feedback Picks"
     artifact, after a two-Bookshelf run took about 0.6 s and showed nothing. Picked
     `Q1C Q2D Q3B Q4A Q5A | extras: grid, sound`:
     - Each step waits a beat (about 0.9 s) for its effect; a batch is still one fill.
       Holding Shift runs at full speed, and the motion setting (calm, off) drops the beat.
     - Each craft: up to three copies of the item arc from the result slot to its row
       (the header for the target), and as the first lands the row's green fill sweeps
       across while its count ticks down; the row pops when the last is in. D is
       warpledge's mix of A (icons fly) and B (the row fills).
     - While running, the tag line is a strip filling left to right with the current
       item, amount and step ("Paper ×18 · 2/4") and Stop (Esc); the active row glows.
     - At the end the target's icon pops and the tag line reads "✓ Made 2 Bookshelf"
       for three seconds, then what you have. No summary card.
     - On a stop the failed row shakes and turns red, and the tag line gives the reason
       in red with Retry, which carries on from that step. No toast.
     - Extras: the grid's slots outline while EMI fills them, and sounds (a tick per
       craft rising in pitch, a chime at the end, a low note on a stop) at Minecraft's
       UI volume with their own off switch. Finished branches don't fold.
     - Slice 2's Craft button turned out cyan and off-centre; it's now a deep green
       (the ok green darkened) with white text, centred, like Retry's red.
   - **Round 7, the full tree (done 2026-12-11):** "Omni Crafter Full Tree Picks"
     artifact (`design/round7-tree-picks.html`). Picked
     `Q1A Q2A Q3A Q4A Q5A | extras: grow, keys, remember, runtree`:
     - Each part is a slot: the icon, the amount in its corner and a border in the
       status colour; the name shows on hover. Cards (the recommendation) and pills turned down.
     - Links are right angles, org-chart style, with no amounts on them.
     - A chain opens fitted to the view; drag pans, scroll zooms, double-click fits,
       with a zoom chip in a corner and the minimap once zoomed past the edges.
     - Flow's columns follow depth (raw left, target right), not crafting order.
     - Clicking a part opens a card beside it: recipe grid or machine, have and need,
       Show in EMI and Make target. Right-click opens EMI's recipe.
     - Extras: the widen animates, the tab, zoom and position come back per target,
       keys (arrows move, Enter opens, F fits, Tab cycles views), and Craft runs
       while widened with round 6's flights landing on the tree's parts.
   - **Round 8, the tree in the drawer (done 2026-12-11):** "Omni Crafter Drawer Tree
     Picks" artifact (`design/round8-drawer-tree-picks.html`), after the first full
     tree build. The full-screen widen hid EMI and its bookmarks, the same trouble the
     1.7.10 mod had, and broke the drawer's flow; the tree needs little room anyway.
     Picked `Q1A Q2A Q3A Q4A`:
     - Two icon buttons on the tag line switch the drawer's body: Tree (the default,
       round 7's slots) and Overview (the list). warpledge's idea; remembered.
     - No expand at all: round 2's widen and round 7's Flow and Outline tabs are dropped.
       Nothing moves the crafting window or hides EMI.
     - The tree runs top down, target on top.
     - Zoom steps ×1 to ×3 with drag to pan, opening at the biggest step that fits.
   - **Round 9, cards around the drawer (done 2026-12-11):** "Omni Crafter Drawer
     Cards Picks" artifact (`design/round9-drawer-cards-picks.html`), all warpledge's
     ideas. Picked `Q1A Q2B Q3A Q4A Q5A | extras: raw, info, progress, history`:
     - The header and tags hang above the window line as cards: the target's icon big
       on its own card, the name beside it, search on its own card, the tags under the
       name. On a screen too short for them they fall back into the drawer's top.
     - No height tab: the drawer stays the window's height, and below the window line
       hang cards for raw materials (have/need) and history (past crafts, click to
       target again). While a run goes, a progress card (part, bar, count) takes
       their place. "36 crafts · 8 steps" sits on the tags card.
     - Craft is a deep green play icon (stop while running) at the end of the view
       icons, which move to the top right of the view.
     - The magnifier opens Browse: an AE2-terminal style icon grid of everything
       makeable through the whole chain, the count in each corner, short ones faded
       at the end, typing filters, the hovered name under it. EMI's sidebar counts
       (round 2) stay. A "Craftable only" switch on EMI's list was turned down: EMI
       has no runtime filter API (only `EmiApi.setSearchText`), so it needs a mixin.
     - Fold becomes a side tab on the drawer's left edge (like the height tab, but
       horizontal): collapsed, it's a rail holding the target's icon and a run's
       progress. Under the arrows, an auto-expand toggle (hover the arrows to open, it
       closes 300 ms after the mouse leaves everything the drawer owns) and, while
       that's on, a lock that keeps it open. Both remembered.
   - **Round 10, folded drawer and recipe picks (done 2026-12-11):** "Omni Crafter
     Folded Picks" artifact (`design/round10-folded-picks.html`), after warpledge
     checked round 9. Picked `Q1A Q2A Q3A | extras: why, mark`:
     - Folded, the empty rail goes: the side tab stays on the window's edge and the
       target sits on its own small card above it, with a run's progress under it.
     - The lock is dropped; auto-expand's icon is an "A" in a circular arrow.
     - The part card steps through a part's recipes with arrows ("Recipe 2 of 4"),
       with an Auto chip to hand back to the planner. Picks are kept per item.
     - Extras: a line saying why the recipe was chosen, and a dot on parts picked by
       hand. The "only from inventory" switch was turned down.
   - `DrawerTree.howText` explains a CYCLE step ("iron block ↔ iron ingot"); `TreeView` tooltips
     include it for non-machine short parts, and `ChainPlannerTest.cycleStops` guards the reason.
2. **Later:**
   - AE2 terminal crafting and requests (autocrafting UI/actions).
   - GT-specific parts (`GtSaver`, multiblock counts).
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
