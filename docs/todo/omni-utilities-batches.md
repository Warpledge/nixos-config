# Omni Utilities quick-todos, in batches

**Goal:** work through the Omni Utilities items in `quick-todos.md` from easiest to
hardest, a batch per session, so each session stays small. The numbers below are the
item numbers in `quick-todos.md`; tick an item off there and here when it ships.

Added 2026-12-03.

## What's already in the repo

- Omni Utilities source: `~/Projects/ezminer-balanced` (16-pre15 on 2026-12-03). Its
  `AGENTS.md` has the build and lookup steps; build with `./gradlew spotlessApply build`.
- Omni Crafter source (Craft Chain until 2026-12-11): `~/Projects/omnicrafter`. Its
  plans (`ui/PlansView.java`) and the plan widget it hands Omni Utilities
  (`ui/OmniBridge.java`, through the HUD widget API added in 16-pre15) are where items 7
  and 8 live, so those two are Omni Crafter changes.
- Each built jar goes into the 2.9.2 client's `mods/` folder (the old one moved to a
  dated `mods.bak-*` folder first).
- The server played on runs on the laptop (legion). The desktop's server folder is an
  older test copy, so "the server needs X" below means the laptop's.
- Quick-todo 5's Lay pipe run mode (2026-12-09) never worked; it's left on the mod repo's
  `feature/logistics-lay` branch and is being redone from scratch (see Quick-todo 5 below).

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

**Status (2026-12-04):** built in ezminer-balanced and installed as
`mods/omniutilities-16-pre20.jar`; not yet tested in game. Layout picks are on the
"Omni Utilities Batch 2 Picks" artifact.

- **5** (`9e7109e`, 16-pre16): Edit HUD sections under folding bands with a hidden-row
  count; rows for one view, switcher or mode carry a coloured tag.
- **3** (`4f5f038`, 16-pre17): Ctrl + mode key goes to the first sub-mode, each repeat
  steps on, Shift starts from the last; a toggle sits in Edit HUD › Menu. The mode bar
  left the top-left panel for a popup over the hotbar.
- **4** (`6b853d7`, 16-pre18): drags follow the pointer every frame in the Alt menu,
  Edit HUD and Settings. The cause is read from the code; no flight recording caught a
  layout-mode drag.
- **9** (`730b3fe`, 16-pre20): the tier scan stopped a tier early when a tier swaps
  one block for another (Nickel to Silver; coils too), and tiers were named against
  tier 1, so two read "Solid Steel Machine Casing". Gold, not iron, is the array's
  tier-1 metal. The Tiers panel became a track with "have" and "highest" toggles, and
  the checklist got tier and choice tags, click to swap and a done count. The "show 3
  tiers around the current one" pick wasn't built: the track fits every tier.

## Batch 3: broad passes

- **6.** Harvest animations: textureless grass icon and white particle spam with
  shaders, then a quality pass on every animation (`client/effects/`). Needs the
  shader pack in use to reproduce.
- **1.** Highlight the items a planned multiblock needs inside the player's inventory
  and open containers.
- **Saved multiblocks** (added 2026-12-04): Templates replaced by a team-shared list of
  saved multiblocks (ServerUtilities team, live for teammates), several shown at once,
  ghosts placed before the controller and moved like build guides, the list as a
  widget, and a folding material tracker. Item 1 builds on this list.

**Status (2026-12-04):** item 6 done in ezminer-balanced `8e44e83` (16-pre26) and
installed as `mods/omniutilities-16-pre26.jar`; not yet tested in game. Flying drops
are tinted quarter-size blocks that write depth, the camera-side firework sparks became
a glint on the "+N" counter, and waves drop two falling tinted crumbs per block. Saved
multiblocks and item 1 are planned in the mod repo's `docs/saved-multiblocks-plan.md`
(`3bece4c`): 16-pre27 list, 16-pre28 ghosts, 16-pre29 planning together, 16-pre30
item 1. Picks are on the "Omni Utilities Batch 3 Picks" artifact.

**Status (2026-12-04):** 16-pre27 built in `ff2ba1a` and installed as
`mods/omniutilities-16-pre27.jar`; not yet tested in game. It has Save, the team list,
show/hide/lock/delete, a hologram per shown entry, the Saved bar in the editor and the
folding checklist. The server needs the same jar for the list to work there. Ghosts
(16-pre28), planning together (16-pre29) and item 1 (16-pre30) aren't built yet.

**Status (2026-12-04):** batch 3 built, not yet tested in game. 16-pre28 (`17e885d`):
flying pickups show the real drops. 16-pre29 (`4bb9a11`): ghosts from a held controller
(Shift + right-click) or the machine picker (middle-click a block, or "+ Machine"),
moved and turned in the editor's Move mode, bound when their controller is placed.
16-pre30 (`e367920`): teammate tag, overlap red, footprint box, shared layer. 16-pre31
(`a6fe758`): item 1's slot marks and tooltip line. Installed as
`mods/omniutilities-16-pre31.jar`; the server still needs the same jar.

**Status (2026-12-04):** batch 3 done; warpledge checked it in game. Fixes after that
review: 16-pre32 (`c64c1da`) the editor's Saved list as card rows, 16-pre33 (`b852138`)
other saved holograms and clash red inside the editor, 16-pre34 (`7b7ed29`) huge ghosts
move up to 512 blocks out with zoom-sized handles and a 512 draw distance, 16-pre35
(`4ce440b`) no text overlap in Saved rows. The client runs 16-pre35; the server's mods
folder still has 16-pre31, so ghost moves past 64 blocks need 16-pre35 there too.

**Status (2026-12-04):** 16-pre36 (`d422674`) adds a preview look for saved multiblocks,
from the "Omni Utilities Preview Look Picks" artifact: a sun-shaded solid shell in one
colour, the whole-shape outline, name tags at the controller (gone past 32 blocks), a box
past the draw distance, and a settings row per choice. Saved rows gained a look toggle
and a team-shared colour swatch. Installed as `mods/omniutilities-16-pre36.jar`; not yet
tested in game. The server needs the same jar for swatches.
16-pre37 (`38da599`) stops the solid shell's static; 16-pre38 (`c2a820f`) makes the
widget and editor share one condensed Saved list ("Omni Saved List Picks": 340 px, 8
rows then scrolling, colour chip, right-click menu, double-click to edit). Installed as
`mods/omniutilities-16-pre38.jar`; not yet tested in game.

## Quick-todo 6: pickups fill the main inventory first

**16-pre80 (built and tested OK 2026-12-11):** mod repo `b2017e7`. A mixin on the same
targets as PickupIntoInventory; Settings › Belt › Pickups, "Keep the Hotbar Clean" (off).
Hotbar stacks still top up; new items go to main slots, the hotbar only when main is full.
New packet, so the laptop server needs this jar. Installed as
`mods/omniutilities-16-pre80.jar` in the Omni instance (16-pre79 in
`mods.bak-2026-12-11-omniutilities-16-pre79/`).

Added 2026-12-11. A settings toggle, off by default, that sends picked-up items into the
main inventory before empty hotbar slots, so the hotbar keeps its layout. warpledge wants it
in Omni Utilities instead of installing
[PickupIntoInventory](https://github.com/mikkerlo/PickupIntoInventory) (a 1.7.10
Forge/Mixin mod built for GTNH with a per-player toggle). Read that mod's mixin target before
writing one. It decides on the server, so the toggle has to reach the server. Install new
builds into the current Omni instance (`GT_New_Horizons_2.9.3_Omni`), not the old 2.9.2 one.

## Quick-todo 5: pipe and cable drag

Redone from scratch on 2026-12-11, following Matter Manipulator's cable mode (read from its
installed jar with javap: `MMState.getCablePath`, `getGTCables`, `getAECables`). Decided: GT
pipes, cables and wires plus AE2 cables (EnderIO later if wanted); A, then corners snapped to
an axis from the last point, as MM does. Plan in
`~/.claude/plans/tender-cooking-valley.md`. Look and controls on the "Omni Pipe Drag Picks"
page (https://claude.ai/artifact/AeAYnZdsgvHnaQPaMvgU1G): `lay1: ghost=pipe corner=pin
blocked=red confirm=again cancel=both hud=items menu=pipes ends=on wave=on count=off`, with
"join what the ends touch" as a menu toggle (on) since always joining can be wrong.

**16-pre81 (built and tested OK 2026-12-11):** mod repo `a36c013`, notes in the mod's
`docs/pipe-lay.md`. Pipes › Lay: right-click A, corners, the same point again lays. Cells
holding anything else are skipped; GT pipes join only the run (and the ends' neighbours with
the toggle on); one undo entry. New packet, so the laptop server needs this jar. Installed as
`mods/omniutilities-16-pre81.jar` (16-pre80 in `mods.bak-2026-12-11-omniutilities-16-pre80/`).
The Find builds move up two (16-pre82 on).

## Quick-todo 4: Craft Chain plans follow saved multiblocks

**Status (2026-12-04):** built, not yet tested in game. Omni Utilities 16-pre39
(`e8f92f9`) adds `savedMultiblocks()`/`savedMultiblock(id)` to its API with placed
counts per item (`client/multiblock/MbApi`). Craft Chain `7f2bc6a`: ⊞ From multiblock
picks from the saved list and links the plan; placed blocks count as have on cards, the
rail, the strip and the plan widget; last counts stay ("last seen") while the multiblock
isn't checked; a finished one shows Built; the plan menu links or unlinks any plan.
Installed as `mods/omniutilities-16-pre39.jar` and `mods/craftchain-7f2bc6a.jar` (old
ones in `mods.bak-2026-12-04-omniutilities-16-pre38`). Client-only: the server can stay
on 16-pre38.

## Quick-todo 1: move and resize widgets anywhere

**Status (2026-12-04):** done; warpledge checked it in game. Omni Utilities 16-pre40
(`f47ccef`) drops layout mode: the title drags a widget, Ctrl/Shift + scroll zoom or
fade it, and a bottom-right grip sets its box anywhere in the Alt menu (right-click on
the grip goes back to its own size). Lists reflow to the box (Saved fits its rows,
Checklist and Tapes list more); anything taller is clipped and scrolls. Reset and lock
show on title hover. The multiblock editor's panels get the same grip in all three panel
layouts. `OmniHudWidget.box()` is a default hook Craft Chain's plan widget can adopt
later; until then it only clips. Installed as `mods/omniutilities-16-pre40.jar` (old one
in `mods.bak-2026-12-04-omniutilities-16-pre39`). Client-only.

## Quick-todo 2: Select mode (copy, paste, schematics)

**Status (2026-12-04):** step 1 of 3 built, not yet tested in game. Picks from the "Omni
Select Mode Picks" page: sky, Select and Paste sub-modes, box with faint faces, preview-look
ghost, missing items red and counted, ghost follows the aim, right-click pastes, R/M turn
and mirror, Shift + scroll repeats, full HUD, Saved-style rows, auto names, an outline per
repeat, ghost kept after a paste. Freeze is F, not Alt (Alt opens the menu). Machines paste
blank with facing and pipe connections; air only, with a Replace toggle for plain blocks.

- **16-pre41** (`75725bf`): box, copy, ghost, turn, mirror, repeat, paste from inventory,
  backpacks and AE, undo. Installed as `mods/omniutilities-16-pre41.jar` (old one in
  `mods.bak-2026-12-04-omniutilities-16-pre40`). **The server needs 16-pre41 too.** Doors,
  beds, redstone and signs aren't copied yet (no `ItemBlock`).
- **16-pre42** (`a2b4247`): the HUD panel stays up in Select, not only with the chain key.
  Installed (16-pre41 in `mods.bak-2026-12-04-omniutilities-16-pre41`).
- **Selection editor (planned 2026-12-04):** fine tuning like Matter Manipulator's, built
  like the multiblock editor's ghost moving (axis handles, arrows, PgUp/PgDn, panels), with
  copy, cut, paste, save and schematics inside it. Picks so far: a shared editor framework
  pulled out of the multiblock editor first (16-pre43, no visible change, so Guide can reuse
  it later); turns and flips on all three axes and repeats per axis; handles move the whole
  box, each corner, each face and the paste ghost; it opens by middle-click, E or an Alt
  menu row. Look and layout on the "Omni Selection Editor Picks" page, picked 2026-12-04:
  `sel-editor: target=tabs handles=arrows big=shift4 nums=both turn=rows repeat=gap
  actions=bar layout=sides show=all coords=abs x=[readout,faceClick,history,sizeLabels]`
  (target tabs on top, Tab steps them; arrows with cube tips; Shift 4 and Ctrl 16; − value +
  rows that also drag and type; a turn/flip row per axis; repeat count and gap per axis;
  Copy/Cut/Paste/Save/Replace bar at the bottom; Box and Transform left, Repeat and
  Clipboard right; world coordinates; Up/Forward readout, click a face to pick it, an edit
  history panel, size on the box edges with a setting to turn it off).
- **16-pre44** (`2b13bea`): turns and flips on all three axes (48 orientations), repeats with
  a count and gap per axis, and the Selection editor with the picks above. Installed as
  `mods/omniutilities-16-pre44.jar` (16-pre43 in `mods.bak-2026-12-04-omniutilities-16-pre43`).
  **The server needs 16-pre44 too** (new KEEP bit in the paste plan). Not yet tested in game;
  Cut and Save show disabled until 16-pre50 and 16-pre49.
- **16-pre45** (`d1eafec`): fixes from the first test (creative paste of LV machines, cables
  and coke-oven pipes): a basic machine's screen facing is copied and set before its output
  side, pipes and cables connect through GT's `connect`/`disconnect` as Matter Manipulator
  does, and box and hologram faces no longer flicker near block faces (polygon offset).
  Installed (16-pre44 in `mods.bak-2026-12-04-omniutilities-16-pre44`); **server needs it
  too**. Multiblock controllers' rotation and flip aren't copied yet. **Tested 2026-12-04:**
  flicker fixed; LV machines not placed at all (their cables connect as if they were); pipes
  still unconnected.
- **16-pre46** (`f68a0ab`): both causes confirmed and fixed in the client copy. A machine
  facing south, west or east set bit 31, and the copy dropped every negative `info`; pipes
  read `MetaPipeEntity.mConnections`, which GT never syncs to the client (always 0), so now
  the base tile's byte. Installed as `mods/omniutilities-16-pre46.jar` (16-pre45 in
  `mods.bak-2026-12-04-omniutilities-16-pre45`). Client-only change; the server can stay on
  16-pre45 or take 16-pre46 to match. **Tested 2026-12-04:** LV machines placed with the
  right facing; pipes connect except the tiny bronze fluid pipes into the coke ovens. A debug
  build (16-pre46-dbg, not committed) showed why: a pasted GT coke oven hatch starts in Input
  mode, which has no tank, so GT's fluid pipe refuses it. Select copied no GT settings.
- **16-pre47** (`a238bae`): GT settings, picked 2026-12-04 as "everything Matter Manipulator
  copies". The copy asks the server to read them (most aren't synced to the client), they
  turn with the paste, and the server applies them to the machines it placed before the
  pipes connect. MM's list minus covers, plus multiblock rotation and flip and the coke oven
  hatch mode (MM doesn't copy that one). Installed as `mods/omniutilities-16-pre47.jar`
  (16-pre46-dbg in `mods.bak-2026-12-05-omniutilities-16-pre46-dbg`); **the server needs it
  too** (new packet). **Tested 2026-12-05** (single-player): the coke-oven row pastes
  exactly like the original, fluid pipes and hatch modes included.
- **Then:** 16-pre48 covers (items from inventory, backpacks or AE, the missing count, undo
  gives them back), 16-pre49 saved schematics as a team list with file export and import,
  16-pre50 cut and move, fill and replace.

Design and safety rules: `docs/selection.md` in the mod repo.

## Batch 4: inspection mode (several sessions, plan first)

- **2.** Inspection mode with sub-modes per network (GT cables, pipes, AE2, Ender IO),
  x-ray routing with connection, input and output points, a boxed base view that
  rotates like the multiblock editor, and later live widgets. Build Grid Scope first
  (GT energy net load, EU/t, amps, losses, warnings, a panel and a Grid Monitor
  block; server-side scan synced to the client), then the Contents sub-mode (the
  Locator). Needs its own plan approved before any code.

**Status (2026-12-09):** plan approved (`~/.claude/plans/rosy-watching-hinton.md`).
Power uses GT 5.09.54's own Network Analyzer maths (`PowerNetworkBuilder`) on the server.
All four sub-modes and the base view are in this batch, as 16-pre48 framework + Power,
16-pre49 base view, 16-pre50 GT pipes, 16-pre51 AE2 + EnderIO, 16-pre52 Locator. Scans
read only the player's team claims and unclaimed chunks (ops bypass). No placed block;
live monitoring comes later as HUD widgets. Select's covers, schematics and cut move to
16-pre53 onward. Look picks are on the "Omni Inspection Picks" artifact.

**Picks (2026-12-09):** `inspect: colour=pale farm=wheat look=omni subs=split box=reuse
refresh=live scale=heat route=flow xray=faded marks=[src,sink,trans,buf,warn,loss]
tip=shift tipPos=world panel=right tabs=[overview,parts,buffers,warnings,find]
tabStyle=top pfilter=[text,cats,group,sort] locator=tab warnClick=beam pipeLook=both
io=arrows ae=usage search=panel results=dist found=outline outside=dim layers=bar
top=button hud=[net,totals,warns]`. Inspect is pale phosphor green and Farming's default
turns wheat. Sub-modes are Power, Pipes, AE2 and EnderIO; the Locator is a Find tab in
every panel instead of a sub-mode. The panel has tabs (Overview, Parts, Buffers,
Warnings, Find) and the Parts list scrolls, with a filter, category chips, sort and
grouping.

**16-pre48 (built and tested OK 2026-12-09):** mod repo `07e6866` (Inspect group,
key I; right-click a cable or GT machine to follow its power net, two blocks for a box,
Enter takes Select's box; server scan on GT's analyzer with claim filter; x-ray routes,
role outlines, warnings, look tag, HUD) and `03d6ba2` (side panel: Overview, Parts,
Buffers, Warnings; E frees the mouse; a click raises a 10 s beam). The Find tab waits for
16-pre52. Installed as `mods/omniutilities-16-pre48.jar` (16-pre47 in
`mods.bak-2026-12-09-omniutilities-16-pre47`); **the laptop server needs it too** (new
packet). Design and status: `docs/inspection.md` in the mod repo.

**16-pre49 (built and tested OK 2026-12-09):** mod repo `91d604c`, the base view.
Middle-click the scanned area, or the Base view button in E's panel, to orbit it with the
editor camera; the world outside is dimmed, the layer bar has Power (the rest greyed until
their builds) and Top. Hovering a part shows its tag, clicking raises the beam. Installed
as `mods/omniutilities-16-pre49.jar` (16-pre48 in
`mods.bak-2026-12-09-omniutilities-16-pre48`); the laptop server still needs 16-pre48 or
later.

**16-pre50 (built and tested OK 2026-12-09):** mod repo `b94cdac`. The HUD card now
shows Inspect's live lines (network, totals, warnings, look readout), and the side panel is
only as tall as its rows, scrolling at the bottom of the screen. Installed as
`mods/omniutilities-16-pre50.jar` (16-pre49 in `mods.bak-2026-12-09-omniutilities-16-pre49`).
The later builds move up one: GT pipes 16-pre51, AE2 + EnderIO 16-pre52, Find tab 16-pre53.

**16-pre51 (built 2026-12-09, untested in game):** mod repo `3a7326f`, saved areas (picks
on the "Omni Saved Areas Picks" page). A team list of bases (the whole base's box, its master
view) and sections inside them, 128 per team, in an Alt menu widget and a Saved panel tab;
selecting one scans it, middle-click or View opens the base view, Select's editor edits a box,
and a section outside its base grows the base. Installed as `mods/omniutilities-16-pre51.jar`
(16-pre50 in `mods.bak-2026-12-09-omniutilities-16-pre50`). **New packet: the laptop server
needs this jar.** Tested OK 2026-12-09.

**16-pre52 (built 2026-12-09, untested in game):** mod repo `ad52f31`. Inspect outlines sit off
block faces (no flicker), a saved area's scan draws one outline, and editor panning keeps a speed
floor when zoomed in (all editors). Installed as `mods/omniutilities-16-pre52.jar` (16-pre51 in
`mods.bak-2026-12-09-omniutilities-16-pre51`). Tested 2026-12-09: the box still flickered at
grazing angles.

**16-pre53 (built and tested OK 2026-12-09):** mod repo `66b2d0f`. Box edges pull toward the
camera by an amount that grows with range, and the base view counts the floor under the box
as inside, so neither flickers. Later builds: GT pipes 16-pre54, AE2 + EnderIO 16-pre55, Find
tab 16-pre56.

**16-pre54 (built 2026-12-09, untested in game):** mod repo `d5b3303`, the Pipes sub-mode
(picks `pipeLook=both io=arrows`). GT fluid and item pipes draw in their fluid's colour,
brighter when fuller, with chevrons along the flow; green arrows where a block feeds a pipe,
blue where a pipe hands on; restrictive item pipes marked; pipe-full and gas-leak warnings;
look tag, panel and HUD rows; the base view's Pipes layer works. Installed as
`mods/omniutilities-16-pre54.jar` (16-pre53 in `mods.bak-2026-12-09-omniutilities-16-pre53`).
**The scan ask changed: the laptop server needs this jar**, or it turns Pipes scans down.
Tested 2026-12-09: works, but hard to read; led to the "Omni Inspect Clarity Picks" page.

**16-pre55 (built 2026-12-09, untested in game):** mod repo `e460b8c`, the clarity overhaul
(picks `group=content rf=tint size=min solid=s85 xray=x50 itemAnim=dots fluidAnim=shimmer
powerAnim=crackle aeAnim=channels ends=arrow focus=pin full=stuck far=all wlist=group
extra=[netname]`). Sub-modes by content: Power, Fluids, Items, AE2, with EnderIO's conduits to
join the first three. Routes are true-width tubes with crackle, streaks and dots; right-click a
scanned route pins its network; box corners need Shift; fade, through-walls and dim-empty
toggles; backed-up and stuck warnings, grouped; item in/out and fill fixed. Installed as
`mods/omniutilities-16-pre55.jar` (16-pre54 in `mods.bak-2026-12-09-omniutilities-16-pre54`).
**The laptop server needs this jar.** Tested 2026-12-09: true widths looked blocky, only one
layer showed as a player, the toggles only worked through the Alt menu, items still "0 in".

**16-pre56 (built 2026-12-09, untested in game):** mod repo `18f5183` (round 3 picks
`width=blend joint=round look=shaded strip=icons where=row worldUse=both layersShare=shared
extra3=[keyhint]`). Routes are shaded screen-width bands (6 px near to 3 px far) with round
knots; one saved set of layers for the world and the base view; a bottom-left icon strip
(click in E's screen or the base view, hold I + 1-4, F, X, D in play); item and fluid ends feed
when a GT machine's output face or a mover cover points at the pipe. Installed as
`mods/omniutilities-16-pre56.jar` (16-pre55 in `mods.bak-2026-12-09-omniutilities-16-pre55`).
**The laptop server needs this jar.** Tested OK 2026-12-09, but the flow marks were nearly
invisible (white on steam, nothing on idle power and items).

**16-pre57 (built 2026-12-09, untested in game):** mod repo `44429f6`. Flow direction comes from
each pipe's distance to its fed ends, so idle routes show still chevrons; moving ones stream,
slide or crackle in a contrasting shade, and power gets running chevrons. Client only. Installed
as `mods/omniutilities-16-pre57.jar` (16-pre56 in `mods.bak-2026-12-09-omniutilities-16-pre56`).
Tested 2026-12-09: pipes easier to read; steam into an input hatch ran backwards.

**16-pre58 (built 2026-12-09, untested in game):** mod repo `4895f9c`. Input hatches and buses
no longer count as feeding; routes, HUD, panel and strip stay up with block modes off;
right-click air clears with an empty hand; the last scan comes back with the mode; the HUD card
shrinks again. Installed as `mods/omniutilities-16-pre58.jar` (16-pre57 in
`mods.bak-2026-12-09-omniutilities-16-pre57`). **The laptop server needs this jar** (the hatch
rule is server side). Tested 2026-12-09: steam still ran out of an input.

**16-pre59 (built 2026-12-09, untested in game):** mod repo `782cd27`. Pipe ends decided by a
fixed rule order (input hatch, cover, output face, simulated give/take, GT's received side) with
the rule named in the block's look tag; green diamond and cyan square end marks with bolder
arrows; look settings (pipe ends, width, strength in view and through walls, moving marks).
Installed as `mods/omniutilities-16-pre59.jar` (16-pre58 in
`mods.bak-2026-12-09-omniutilities-16-pre58`). **The laptop server needs this jar.** Tested
2026-12-09: steam still backwards; nothing showed after a restart; HUD "Format error" on %.

**16-pre60 (built 2026-12-09, untested in game):** mod repo `47b2ec1`. A full input tank no
longer reads as feeding; input hatches by type; right-click air goes back to the scan before;
last scan and toggles saved at once; % fixed. Installed as `mods/omniutilities-16-pre60.jar`
(16-pre59 in `mods.bak-2026-12-09-omniutilities-16-pre59`). **The laptop server needs this
jar.** Tested 2026-12-09: some ends still backwards; end colours read from the pipe's side.

**16-pre61 (built 2026-12-09, untested in game):** mod repo `ce428b4`. GT machine sides decide
first (fluid only out feeds, only in takes); end marks read from the machine's side: cyan
square at its output, green diamond at its input. Installed as `mods/omniutilities-16-pre61.jar`
(16-pre60 in `mods.bak-2026-12-09-omniutilities-16-pre60`). **The laptop server needs this
jar.** Tested 2026-12-09: GTSR hatches right; GTNL's Large Steam Hatch read as an output
("its output face points at the pipe").

**16-pre62 (built 2026-12-09, untested in game):** mod repo `122b61e`. Hatches are judged by
name, never by their front (every hatch faces its pipe): named for output feeds, any other
takes. Installed as `mods/omniutilities-16-pre62.jar` (16-pre61 in
`mods.bak-2026-12-09-omniutilities-16-pre61`). **The laptop server needs this jar.** Tested OK
2026-12-09: GT pipes in Inspect are done. GTNL blocks caused most of this batch's direction bugs
(they skip GT's usual classes and hooks); the mod repo's AGENTS.md now says to suspect them
first (`654b2c5`).

**16-pre63 (built 2026-12-09, untested in game):** mod repo `bcb1f8f`. The AE2 sub-mode: a
clicked block's grid or every grid in a box, cables coloured by channels used with a dot per
channel moving away from the controller (still on ad-hoc grids), controller and P2P boxes,
warnings for devices without a channel, ad-hoc grids past 8 channels and controller conflicts,
panel and HUD rows. Installed as `mods/omniutilities-16-pre63.jar` (16-pre62 in
`mods.bak-2026-12-09-omniutilities-16-pre62`). **The laptop server needs this jar**: an older
server drops asks with the AE2 layer on. Tested 2026-12-10: AE2 draws; a selected saved area
and the restored last scan cleared each other every second (flicker), the sub-modes fought the
layer strip, and boxes were too small for big bases.

**16-pre64 (built 2026-12-10, untested in game):** mod repo `f17d432`. Inspect is one mode:
the strip's layers alone decide what's scanned and drawn. Boxes are limited by chunk area at any
height (`inspectMaxChunks`, 32 × 32 default, 64 × 64 max) within render distance; parts 16384.
A saved area clears only its own scan, cut-short scans keep the same parts, big scans rescan
more slowly. Installed as `mods/omniutilities-16-pre64.jar` (16-pre63 in
`mods.bak-2026-12-10-omniutilities-16-pre63`). **The laptop server needs this jar** (new
option). Tested OK 2026-12-10; AE2 buses and other devices had no marks.

**16-pre65 (built 2026-12-10, untested in game):** mod repo `6fa8861`. AE2 devices, from the
round 4 picks on "Omni Inspect Clarity Picks": ME cables in their dye colour (Fluix purple
undyed) with a load-coloured core and white channel dots; a kind-coloured dot where each part
sits, red and slashed without a channel; chevrons on import and export buses; name tags within
12 blocks; a colour key in the panel and Parts grouped by kind. Installed as
`mods/omniutilities-16-pre65.jar` (16-pre64 in `mods.bak-2026-12-10-omniutilities-16-pre64`).
**The laptop server needs this jar.** Tested 2026-12-10: cables right; no bus marks (the scan
skipped parts); no AE2 settings in the Alt menu; the saved area outline distracts.

**16-pre66 (built 2026-12-10, untested in game):** mod repo `d4ff04d`. Parts on cable buses are
found (AE2 marks every part's node but the cable's as not in the world, and the scan skipped
those). Alt menu settings: ME cable colour, ME device dots, ME device names, and Area outlines
(off, faint, full; faint by default). Installed as `mods/omniutilities-16-pre66.jar` (16-pre65 in
`mods.bak-2026-12-10-omniutilities-16-pre65`). **The laptop server needs this jar.** Tested OK
2026-12-10.

**16-pre67 (built 2026-12-10, untested in game):** mod repo `4eb103d`. Round 5 picks: fluids
roll as a glowing current with drops, items tumble as turning squares, power crackles with
bolts, ME cables streak like warping stars. The motion always plays: idle routes slower, softer
and half grey (less dim than the preview), busy ones faster and glowing. Pipe ends run
chevrons (doubled for items) instead of the bold arrow. Client only. Installed as
`mods/omniutilities-16-pre67.jar` (16-pre66 in `mods.bak-2026-12-10-omniutilities-16-pre66`).
Tested OK 2026-12-10.

**16-pre68 (built 2026-12-10, untested in game):** mod repo `252ae0f`. Rescans keep running with
block modes off; the server turned them down, so the routes froze until block modes came back.
Installed as `mods/omniutilities-16-pre68.jar` (16-pre67 in
`mods.bak-2026-12-10-omniutilities-16-pre67`). **The laptop server needs this jar.** Tested OK
2026-12-10.

**16-pre69 (built 2026-12-10, untested in game):** mod repo `2ce2df7`. Panel tabs wrap onto a
second row instead of running off the panel. Client only. Installed as
`mods/omniutilities-16-pre69.jar` (16-pre68 in `mods.bak-2026-12-10-omniutilities-16-pre68`).

**16-pre70 (built 2026-12-10):** frame timer plus the first frame rate fixes
(projection read once a frame, tags batched under one state push, network tags cached per
answer, no `Random` per power run); the look is unchanged. `inspectProfile=true` is set in the
client's `config/omniutilities/omniutilities.cfg`, so the log gets one line a second of ms per
drawing part. Client only. Installed as `mods/omniutilities-16-pre70.jar` (16-pre69 in
`mods.bak-2026-12-10-omniutilities-16-pre69`). Tested 2026-12-10: 14 ms a frame, nearly all
building pipe motion vertices.

**16-pre75 (built and tested OK 2026-12-10):** mod repo `b2f4030`, after 16-pre71 to 16-pre74
on the way. Inspect is down to 0.7-2.2 ms a frame and holds the 120 fps cap on Home. Lighter
discs, off-screen runs skipped, fluid pipes redrawn per the "Omni Fluid Pipe Picks"
(https://claude.ai/artifact/6VHiaCJEuvdcQsHL7iNBVQ: glass body, light dashes, colour from the
fluid's texture), and routes shown by whether their block is in view instead of the depth
test, which hid open routes with through walls off. Client only. Installed as
`mods/omniutilities-16-pre75.jar` (16-pre70 to 16-pre74 in their own
`mods.bak-2026-12-10-omniutilities-16-preNN` folders). The timer is back off
(`inspectProfile=false`).

**16-pre76 (built 2026-12-10):** EnderIO conduits in
Inspect, per the "Omni Conduit Bundle Picks" (https://claude.ai/artifact/1RMgkedXAvzy7Xf2c78AVv:
`layout=eio casing=eio ender=source items=run junction=off ghost=on`). Power conduits join
Power (RF/t, one average per EnderIO network), liquid conduits Fluids, item conduits Items and
ME conduits AE2, each at EnderIO's own spot in the bundle with a rim in its tier colour, and
conduits on layers that are off as faint grey lines. Scanning is server side, so the laptop
server needs this jar too. Installed as `mods/omniutilities-16-pre76.jar` (16-pre75 in
`mods.bak-2026-12-10-omniutilities-16-pre75/`). In game it drew, but routes near a row of
conduits dropped to through-walls strength: the sight rays aim at each face's middle, where
the next conduit's body sits.

**16-pre77 (built and tested OK 2026-12-10):** mod repo `c630fa3` (with 16-pre76). Sight rays
pass through blocks carrying a scanned route. Installed as `mods/omniutilities-16-pre77.jar` (16-pre76 in
`mods.bak-2026-12-10-omniutilities-16-pre76/`).

**16-pre78 and 16-pre79 (built and tested OK 2026-12-10):** mod repo `c73239e`, the Find tab
(the Locator), plan in `~/.claude/plans/squishy-noodling-lighthouse.md`. Picks on the "Omni Find
Picks" page (https://claude.ai/artifact/4C9C2BonnourRBE1KX38tu): `find1: mark=glow wall=faint
outside=world count=all rows=item dir=arrow net=chip click=beam browse=grid hudline=on keep=on
heldauto=off`. Typed or held search of the scan area (else 4 chunks round you) in inventories,
tanks and GT super chests; found blocks outlined, filled and tagged with the world darkened
around them; rows by kind with distance and arrow. 16-pre79: while results are up the scan
hides and clicks reach the world; the panel opens on the chain key (V) instead of E; no grey
EnderIO lines with every layer off. New packet, so the laptop server needs the same jar.
Installed as `mods/omniutilities-16-pre79.jar` (16-pre77 and 16-pre78 in
`mods.bak-2026-12-10-omniutilities-16-preNN/`).

**Next:** Find's AE2 cells and storage-bus tags (16-pre80), Logistics Pipes tags (16-pre81),
then I + H, the NEI hover key and the Browse grid (16-pre82). Count tags pile up when hundreds
of blocks match (seen with superheated steam); cap or fade them by distance.

## Not in these batches

The CraftChain AE2 pattern item stays in `quick-todos.md`. Testing, quality and
performance come after batch 4, in `gtnh-final-refinement.md`.
