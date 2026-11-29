# Omni Hand Quick-Todo Batches

**Goal:** work through the 14 Omni Hand items in `quick-todos.md` in five batches, one
session per batch, checking each item off here as it lands.

Added 2026-11-27.

## What's already in the repo

- Source: `~/Projects/ezminer-balanced` (warpledge's fork of EZMiner 6.6), branch
  `balanced`. Since 2026-11-27 `origin` is the private `Warpledge/omni-hand` repo and
  `upstream` is `czqwq/EZMiner`.
- Build record: the Omni Hand row in
  `docs/personal/gaming/minecraft_servers/GTNH/2.9.0/mods.md`, one line per pre build.
- Test instance: `~/.local/share/PrismLauncher/instances/GT_New_Horizons_2.9.2_Java_17-26/`.

## How each batch runs

1. One session per batch, run one at a time in the mod folder itself (no worktree, so it
   sees uncommitted work). Two batches never run at once: they share `OmniMenuScreen`,
   `Config` and the lang file.
2. The session reads this file, does only its batch and bumps the pre number.
3. Design choices (layouts, HUD looks, mode previews) go through a picks page first, per
   CLAUDE.md's **Any visual or design choice** workflow.
4. It builds the jar, hands it back for in-game testing, and checks items off here only
   after warpledge confirms they work. It commits in the mod repo when tested, pushes
   `balanced` and any new tag to `origin` (the private repo; warpledge asked for this on
   2026-11-27), and records the build in `mods.md`.
5. Item numbers below match `quick-todos.md` under **Omni Hand**.

## Batch 1: bug fixes and small polish (15-pre21)

- [x] 3. Pressing two Alt+number mode keys at once crashes. Crash 2026-11-27 21:32:
  `IndexOutOfBoundsException: Index 4 out of bounds for length 2` at
  `OmniMenuScreen.scene(OmniMenuScreen.java:850)` from `drawPane:1019`
  (`crash-reports/crash-2026-11-27_21.32.45-client.txt`).
- [x] 4. Switching modes with Alt+keys doesn't redraw the mode preview.
- [x] 6. Block Swap sometimes refuses to swap; check for a leftover player-placed guard.
- [x] 7. Raise the default build reach; show an indicator when the target is out of
  reach.
- [x] 9. Clicking a category remembers and reopens its last sub-mode.
- [x] 10. Wheel labels follow rebound keys (Guide on G still shows 6).
- [x] 11. Remove the numbers from the animated mode icons.

Done 2026-11-27 in 15-pre21, which also added two asks from testing: Settings → Mode keys
can reorder the modes and hide or show each one, and the Reach Upgrades give 24, 32 and 48.

## Batch 2: previews and quick keys (15-pre22)

- [x] 5. Fix the mode preview animations (Farming, Mining, check the rest) against the
  planned "Omni Hand Menu Picks" preview artifact.
- [x] 8. Bring back vein-mine modifier + scroll to cycle modes (Mining, Farming, Games,
  plus Logistics); Shift adds sub-mode cycling, Ctrl range, Alt stays with the menu.
  Client settings get a checkbox per mode for the cycle. The info panel shows the
  mode's animated icon (static if it costs frames), the HUD shows the modifier hints,
  and the HUD gets a transparency setting. In HUD move mode, Ctrl+scroll resizes and
  Shift+scroll changes transparency.

Done 2026-11-28 in 15-pre22 (fork commit `61a066a`). The planned previews were in the "Omni
Hand Menu Redesign" page. Testing asked for a split HUD next, done in 15-pre23 (`53b2b5e`): a fixed preview square,
a colour-coded info panel, a mode bar with a sub-mode dropdown, HUD part switches, and the
cycle no longer tied to the Menu box.

## Batch 3: menu layout (15-pre24, picks page first)

- [x] 12. Split the modes into World (Mining, Farming, Logistics) and Building (Guides,
  Swap, Building) sets, Games under Extras. Switch sets by clicking the wheel centre or
  an Alt+key.
- [x] 14. Zen view: only the wheel, with the panel and settings shown on demand.
- [x] 13. Optional hotbar slide-out menu (off by default): scroll to move, click to pick,
  sub-options expand vertically, holding Alt frees the cursor for clicking, and an entry
  opens the main settings GUI.

Done 2026-11-28 in 15-pre24 (fork commit `9d1bb71`). Testing asked for more, all in the same
build: the hotbar menu became the Alt menu's third layout (redrawn from a friend's
side-hotbar mockup) with a settings panel per mode, ring + cards was dropped, Look and
Settings merged into one colour-coded window with live previews, and the HUD editor got its
own settings.

## Batch 4: cable and pipe tier swap (15-pre25)

- [x] 1. A Swap sub-mode that upgrades GT cables and pipes in place, keeping wrench
  side settings and connections. Highlight preview of what will change, a notification
  naming the swap, right-click to apply. Likely needs the server side.
  Added 2026-11-28:
  - Fluid pipes: keep the fluid through the swap if that's possible. If not, check for
    fluid in the pipe and refuse rather than void it, with a mode setting to turn the
    check off in case of false positives.
  - AE2 cables: swap between cable types and colours (glass, covered, smart, dense and so
    on).
  - Cover anything else where a quick tier or type swap makes sense: item and fluid
    pipes, power cables and other logistics pipes in the pack.

Done 2026-11-28 in 15-pre25 (fork commit `49d261a`) as Swap's Pipes sub-mode: GT pipes,
cables and wires, AE2 cables and EnderIO conduits. BuildCraft, Logistics Pipes and IC2
cables were left out: BC and LP types aren't tiers and a swap would drop items in transit,
gates and LP modules, and GTNH replaces IC2 cables with GT ones. Picks from the "Omni Hand
Pipe Swap Picks" page, https://claude.ai/artifact/S9cpNR6FFgbsaRHaKiXu1N.

## Batch 5: multiblock auto-builder (15-pre26 onward, plan mode and picks page first)

- [x] 2. A mode that builds GT multiblocks: pick or clear a multiblock with right-click,
  save it as a build plan, a checklist of what's needed against what you have, place
  blocks as you get them, Shift+right-click on the controller to finish. Tier choice for
  coils, casings and the like (detected from inventory and storage, offered as a pick).
  Hatches and buses placed automatically or by hand (a mode setting), with a prompt for
  any still missing. A disassemble mode that returns every block, checking inventory
  space. Optional pull from and deposit to AE2 through a wireless terminal. Big enough to
  split into phases once planned.

Planned 2026-11-28 as a new Building-set mode, **Multiblock**. Design, picks and per-phase
lists are in the mod repo's `docs/multiblock-builder.md`; a fresh session can run any
phase from that doc. Picks from the "Omni Hand Multiblock Picks" page,
https://claude.ai/artifact/6B6mBorUYSZNAuEh4THPxB. Item 2 is checked off when all five
phases are.

- [x] Phase 0, first (added 2026-11-28): rework the Alt menu into view modes, each with its
  own layout and widgets. Build view: Building, Guides, Swap's block modes, later a tape
  measure. Logistics view: machines, storage, networks, with Multiblock and Swap's Pipes
  moved here, later power and AE trackers. Mining and Farming get a minimal view or stay
  on the vein-mine key + scroll only. A widget framework so later tools slot in. Picks page
  and plan in its own session; details in the doc's Phase 0.
  Done 2026-11-28 in 15-pre26: Explore, Build and Logistics views behind a pill switcher,
  each with its own layout, floating widgets, Pipes as its own Logistics mode and a new
  Measure (tape measure) Build mode. Picks from the "Omni Hand View Picks" page,
  https://claude.ai/artifact/CXuMCKSjE5aQkbjwp1pY53.
- [x] Phase 1, 15-pre27 to 15-pre30: plan from the machine's own build code, hologram, HUD
  checklist. Done 2026-11-28 (fork `1dff80c`). Testing added no block limit, planning a few
  ms a tick, HUD-pinned widgets, a redesigned hologram ("Omni Hand Hologram Picks") and
  Settings reorganized into a page per mode with live previews ("Omni Hand Settings Picks").
- [x] Phase 2, 15-pre31: right-click places what you have, Shift finishes, hatches auto.
  Done 2026-11-28 (fork `992c720`). Testing changed it: blocks go in any order (hatch-spot
  casings included), and since GT only auto-places required hatches, the rest go on by hand
  in the world (hold one, right-click a lit spot). No undo for multiblock builds; a loading
  label; mode widgets show only in their mode.
- [x] Phase 3, 15-pre32: 3D plan editor, tier list, hatch spots in the editor, templates.
  Done 2026-11-29 (fork `ca8d199`). Picks from "Omni Hand Editor Picks" and "Omni Hand
  Editor Panels". Testing changed it: picking through the frame's own matrices, glass as a
  hidden tier channel, hatch lists tested in the dummy world (addon buses through the item
  filter), every casing a hatch may replace as a spot plus an "any block" option, moving a
  hatch on Shift + build, R on built hatches, paced count requests, and a redone picker
  (kind rail, mod groups, type-to-search) with template chips.
- [x] Phase 4, 15-pre33: disassemble, AE-first return, space check. Done 2026-11-29 (fork
  `30a71f1`). Picks from "Omni Hand Disassemble Picks". Right-click previews, Shift twice
  takes it apart; full hatches, wrong blocks and items with no room stay; the plan is kept.
  Testing changed it: the preview no longer fires Forge's break event (it left ghost
  blocks), and the take needs the use key released after the confirm card.
- [x] Phase 5, 15-pre34: performance and quality pass. Done 2026-11-29 (fork `afe55d7`).
  Picks from "Omni Hand Performance Picks". The hologram and Disassemble preview are baked into
  display lists per 8-block section; an unchanged world check no longer rebuilds anything; the
  editor, labels, the build's short items and AE counts got cheaper; hatch 5 no longer matches
  15. New draw distance slider, draw-time HUD line, and a finished machine is let go. On the
  Mega Bricked Blast Furnace the drop to about 40 FPS is gone. Testing changed it: the editor
  turned with the 20 Hz tick and now turns every frame. Replaced the machine list on
  2026-11-29: everything starts from a placed controller, so the list wasn't worth the work.
