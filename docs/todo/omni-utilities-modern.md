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
  JEI), FTB Ultimine and Effortless Building Expanded (checked 2026-12-20; removed
  2026-12-22).

## Scope

**Kept:** the Alt menu as the hub, Inspect + Find, Block Swap, Farming (harvest and
replant), Building (to replace Effortless Building in the pack), Logistics
(Insert/Extract), Select (copy/paste, GT covers), Pipes (swap and lay GT and AE2 runs) and
Measure.

**Cut:** chain mining and its settings (GTO tunes FTB Ultimine itself), tree felling,
Minesweeper and Sudoku, Guide, Prospecting, the Rail, Strip and Carousel switchers, the
second menu theme, the Look panel's other options, ModeCustom and the whitelist editor.

**Brought back** (warpledge, 2026-12-23): the Belt, beside the pack's ToolBelt mod, and a
planning layer for Multiblock on top of GTO's terminal. Mining stays with FTB Ultimine.

**Split off** (warpledge, 2026-12-23): everything that's only visual goes in a second,
client-only mod, Omni Enhancements (`~/Projects/omnienhancements`), with its own settings window. It
works without Omni Utilities and on servers without it. Omni Utilities' settings cover its
own tools only.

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

**Multiblock, what GTO has** (dropped 2026-12-22 for this, back as phase 17 for what it
lacks). GTO's GTCEu terminal already previews and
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
  GTO by warpledge. 0.2.1 is on the laptop's server. Effortless Building Expanded and
  Placement Fix were removed from the client and server on 2026-12-22.
- [x] **5. Select, Pipes, Measure** (2026-12-22, `a68ab94`, 0.3.0): Select follows Building's reach
  rule and caps, and copies GregTech settings and covers. The server keeps the copy, so
  settings never pass through the client. Contents are never copied, and a cover's filter
  costs a filter. One click swaps a whole pipe run (server limit 4096) if the clicked pipe is
  in reach; Lay takes every point in reach. Select, Pipes and Building pay from the inventory,
  then AE2 through a linked wireless terminal. The Selection editor waits for Phase 8. Tested
  by script in a Dev 37 copy, with every mod's keys and shaders; warpledge hasn't played it
  yet. It's on the Dev 37 client and the laptop's server.
- [x] **6. Belt on Curios:** dropped (warpledge, 2026-12-22). The pack's ToolBelt mod does it.
- [x] **7. Multiblock:** dropped, see above; its unported mode is out of the code (`8785b3c`).
- [x] **8. 3D editor** (2026-12-22, 0.4.0; warpledge's idea): one in-world editor for Building
  and Select, simpler than GTNH's and doing more. Middle-click in either tool opens it at the
  cursor; placing by clicks stays. Tested by script in the dev client and a Dev 37 copy, with
  GregTech machines, shaders and a 32768-block plan; warpledge hasn't played it yet. It's
  on the Dev 37 client and the laptop's server. Round 1 of its picks page, "Omni Utilities 3D Editor
  Picks" (2026-12-22, private: <https://claude.ai/artifact/Fgsivg8F13E27DmJCGy5uv>):
  `Q1A Q2B Q3B Q4C Q5B Q6A Q7B radius=24 grow=12 Q8B Q9B`, extras sizes, guides, cost,
  hints, repeat and drafts. In words:
  - Orbit camera with a toggle to Fly; the world is dimmed behind the shapes.
  - One panel on the right; shapes are added from a bar at the bottom with number keys. The
    bar has the 7 solids, and a button opens the other 7 in a popup.
  - Pull the faces to resize. Shapes add or cut, and later ones win.
  - The build box is 24 blocks each way, plus 12 per Reach Upgrade.
  - Build pins the plan as ghosts, and what's in normal reach is placed as the player walks.
    A plan holds 4096/8192/16384/32768 blocks by upgrade (warpledge, 2026-12-22).
  - Select has its own tab. Its paste also fills in as the player walks, while Select's own
    keys still paste at once (warpledge, 2026-12-22).
  - Size numbers, snap lines and the ground grid (off at first) are switched in a popup
    behind one small button, so they take no room in the view.
  - 0.4.1 (2026-12-22), from warpledge's first try: Fly's drag, the bottom bar and the kept
    selection fixed, and break shapes slowed to the tool's own mining speed. Building's
    Replace and Block Swap followed in 0.5.0.
  - 0.4.2 (2026-12-22), also from playing it: the camera stops at blocks in Orbit and Fly, and
    any later view away from the player has to do the same (warpledge's rule).
- [x] **Measure's tape list** (2026-12-22, 0.4.2): GTNH's list of tapes had not been ported, so
  only undo removed one. Picks page "Omni Tape List Picks" (private:
  <https://claude.ai/artifact/7BZemCc6GRGTkYx9kGAwK1>): `Q1B Q2A Q3A`, rows lit, hide, name,
  dist and colour. The list is always right of the ring; right-click picks an end up and sets it
  down, Shift + left-click removes the tape, Shift + right-click starts a new one on a used
  block. Undo covers every change. No Clear all.
- [x] **9. Progression** (2026-12-22, 0.5.0): tools are earned with a charged Omni Wrist Unit, and
  the 3D editor with a powered Omni Station. Picks page "Omni Progression Picks" (private:
  <https://claude.ai/artifact/WS5Cv8m3CSM8fNwGSKm3ey>):
  `Q1B Q2A Q3A cost=32 EU Q4A Q5A Q6A Q7A | warn: left, low, cut, ring | panel: blocks, plan, users`.
  - Free without a unit: Inspect, Measure, Building's Single and Line. LV adds the flat shapes,
    modifiers, Farming and Logistics; MV the solid shapes, Block Swap and Pipes; HV Select and
    the 3D editor.
  - A unit works from the inventory or the Curios hands slot and pays 32 EU a block, crop or
    item. It replaces the Reach Upgrades: learned ones still count, their recipes are gone.
  - A station is linked once per dimension with an HV unit and pays for pinned plans, also with
    its chunk unloaded. Without power the plan waits.
  - Block Swap and every survival Replace now take as long as mining by hand, with the best tool
    in the hotbar.
  - Tested by script in the dev client and a copy of the Dev 37 pack (recipes, charger, cables,
    Curios). Not tested: other players, a dedicated server, claims.
- [x] **10. Controls and usability** (2026-12-22, 0.6.0): one key and the same two clicks in every
  tool, down from 21 different controls. A friend of warpledge's who used the mod had found them
  hard to grasp. Picks page "Omni Controls Picks" (private:
  <https://claude.ai/artifact/8XQshTg3wy5ZTHaRDhYjQy>): `Q1A Q2A Q3A Q4A Q5A Q6A Q7A Q8A Q9A Q10A |
  rules: why, air, intro, hand, last, optional`.
  - Tap the Omni key for the wheel, hold it for a strip of the tool's settings and buttons,
    double-tap it for the tool's window. Right-click uses the tool, left-click goes back a step.
    Since 0.8.1 (2026-12-23) a double tap puts the tool away or takes it out, and its window is a
    button on the strip.
    Shift only sneaks. The old keys are still in the key settings, unbound.
  - Looking at a ripe crop, cable or machine offers the tool for it. A tool's first uses show what
    the mouse does, and a click that does nothing says why.
  - A walkthrough of 10 chapters, asked for with the picks: a pretend cursor plays each step in a
    small world of its own, then the player tries it there. Nothing real is changed or sent. A
    shader pack lights it too, except in dimensions without a sky.
    Since 0.8.1 its world always sits at the same far spot (x and z 200,000) while a shader is on, and Distant Horizons
    waits until the camera is back, so it no longer builds terrain at a new far spot each time.
  - Tested by script in the dev client and a copy of the Dev 37 pack with shaders on: every lesson,
    leaving halfway, and the offers on GregTech cables and a machine. Not tested: other players, a
    dedicated server, claims, performance, and Measure's controls after their last change.
- [x] **11. Performance and polish** (0.7.0, 2026-12-22): measure first, then fix what's slow.
  - Time per frame in a copy of the Dev 37 pack at 2560×1440, shaders off, before and after:
    Building preview of 4,096 blocks 4.6 to 0.05 ms, paste preview 1.0 to 0.01, Inspect with 4,000
    cables 7.5 to 1.3 and with 16,000 11.4 to 1.9. 4,096 cables joined in one network take 6.4 ms
    (no figure from before). With shaders on, Inspect takes about a third longer.
  - Inspect's scans and searches share 3 ms a tick between all players; one scan took up to 32.
  - Undo keeps blocks in unloaded chunks for another try and says how many are too far away.
  - Quiet tool sounds (`toolSounds` in the client config), and Inspect's refusals over the hotbar.
  - Plans, building, traffic and memory measured fine and stay as they were.
  - Tested by script on a dedicated server with two players on one PC: building, swapping and undo
    side by side, two searches at once, one leaving mid-job, rejoining. Not tested: land claims (GTO
    turns them off), a real connection's delay, and two players scanning cables at once.
- [x] **12. UI look** (0.8.0, 2026-12-22): the wheel, HUD card, panels, editor and station screen look
  plain. Make them more expressive with a style of their own that still suits the game's UI, stop
  them overlapping each other and other mods' HUDs, and make moving between them smoother. This
  reopens the "ported as it is" rule for the wheel.
  - Picks (2026-12-22, page "Omni look picks"): `Q1A Q2A Q3A shade=50% Q4A Q5A Q6C Q7A size=100% Q8A
    Q9A Q10C Q11A Q12A Q13A speed=200ms`, motion all on but flicker. Projected light without boxes, a
    pattern per tool, text coloured by meaning, info on the thing and only while working, brackets
    round the crosshair and a badge by the hotbar, charge as an arc, the hotbar flipping into the
    tool's controls while Alt is held, a floating ring, a hand in the wheel and in slot 9, unframed
    windows, the station's readout over its block, the editor's tools in the hotbar's place.
  - Building gets a Place/Break switch, since the flipped hotbar hides the tool's durability. Break
    uses Auto or a chosen hotbar tool, whatever is in hand, and shows its durability. A held pickaxe
    no longer starts breaking.
  - The 3D editor's controls sit in separate groups by job, at the edges of the view.
  - The network version is 11, so client and server need 0.8.0 together.
  - Tested by script in the dev client and a copy of the Dev 37 pack: breaking with Auto, a chosen
    tool, a GregTech pickaxe, Silk Touch and Fortune, a tool breaking mid-job, undo, and all 29
    walkthrough steps. Pictures on sand and snow, at GUI scales 2 to 4 and with shaders on. The marks
    and figures take 0.1 to 0.2 ms a frame, from short samples. Not tested: other players, a
    dedicated server, and the 3D editor in a narrow window.
- [x] **13. Settings, pickups and movement** (2026-12-23, 0.9.0, with Omni Enhancements 0.1.0): settings window for the
  tools, picks page "Omni settings picks" (private:
  <https://claude.ai/artifact/Jrf23odajg8uBjAtEyzjwf>), which also settles Omni Enhancements' window.
  - Pickups can fill the main inventory before the hotbar (off by default), players step up a block
    unless they sneak, and climbing speeds up. The server's `[movement]` settings set the limits.
    Replaces the KeepStepping jar.
  - Omni Enhancements starts with the GTNH inventory flair, at warpledge's GTNH picks: flash on changed
    slots, edge on new items, hover highlight and pop, in vanilla, AE2 and GregTech windows.
  - The network version is 12, so client and server need 0.9.0 together.
  - Picks (2026-12-23): `Q1A width=70% text=90% Q2A Q3A Q8B Q4A Q5A Q6A Q7A | parts: search, reset,
    dot, heads`. A centred window with lit corners, a named sidebar, choices on one joined track (a
    switch where they don't fit) in Omni Crafter's soft style with no corner marks, the hovered
    setting explained at the bottom, a live preview strip above the rows, server limits on their own
    page, and gold for Omni Enhancements.
  - Better Climbing is in the pack and climbs faster than ours (0.28 blocks a tick from the start), so
    ours stands aside and its setting is greyed out while that mod is installed.
  - Tested by script in a copy of the Dev 37 pack: pickups, step-up, climbing with and without Better
    Climbing, every settings page, saving, reset, refused server changes, and the flair in the
    inventory, a chest, an ME Drive and a GregTech machine. A copy of the laptop's server
    started and stopped with it. On the Dev 37 client and the laptop's server. Not tested: joining a
    dedicated server, other players, frame time with the flair on, and warpledge hasn't played it yet.
- [ ] **14. Tool Belt** (0.10.0): Curios slot, double-tap a number to swap that tool, Sneak + wheel,
  middle-click for the whole hotbar, a row in the inventory, a bronze-age recipe, and GregTech
  maintenance hatches using its tools. Picks for the row and popup only.
- [ ] **15. Harvest pops and loot summaries** (0.11.0): counts sent by the server for Farming, Block Swap
  and Building, plus Ultimine without changing its limits, hunger or drops.
- [ ] **16. Inspect base view and saved areas** (0.12.0): the camera stops at blocks; areas shared by FTB
  team.
- [ ] **17. Multiblock planning** (0.13.0): a Pin plan button on GTO's preview screen (tried first; if it
  fails, ask before building the rest), several ghosts, a checklist, a team list, marks on needed
  items. Building stays with GTO's terminal.

Omni Enhancements (Omni Visuals until 0.6.0, renamed 2026-12-24 as music and interface tools joined the
plan) grows on its own after that (picked 2026-12-23, more ideas added 2026-12-24). Each feature gets a
picks page first, a switch of its own, and its frame time measured with it on and off, with shaders too,
before it's installed:

- **First picks, built in 0.3.0 (2026-12-23):** mining, breaking and placing animations, marks and a
  tooltip on dropped items (as World Tooltips 1.2.3 in GTNH, not Omni Ocular), damage numbers, window
  transitions and blur. Picked on "Omni Visuals world picks" (private:
  <https://claude.ai/artifact/HcQaUjK3CPcPp4xESWMQw3>); the other options are in the settings. Jade's
  box stays as it is. If it's ever moved, Jade 11.13.3's before-render callback can stop its box and
  hands over the contents.
- **Digging in, outline, mob deaths, built in 0.4.0 (2026-12-23):** picked on "Omni Visuals dig and
  death picks" (private: <https://claude.ai/artifact/DA5CvWWSJqurXjMLVKHGyE>):
  `Q1A Q2B Q3A Q4A depth=90% Q5A Q6B Q7A width=2px strength=70% Q8B stay=3s`, with every option as a
  setting and blood as a choice for what flies out of a hit mob. Off by default: the game's cracks, a
  breathing outline, bosses, a white flash. Mob pieces are cut from the vertices as drawn, so they fit
  Fresh Animations and other Entity Model Features packs. Yes Steve Model players are untested.
- **GregTech and AE2, built in 0.6.0 (2026-12-23):** picked on "Machines playtest" (public:
  <https://claude.ai/artifact/6YCaqZuop1Ct6iGFyRSnQM>). A stuck machine gets a warning sign, also
  through walls (nothing, red pulse, red border); one out of work nothing (green pulse, green border);
  a multiblock's blocks click together in 900 ms (nothing, wave, block by block, scan); coils breathe
  (light up, embers out of the top); an AE2 craft leaps out of the crafting monitor (nothing). Dropped
  by warpledge: a paused light, heat haze, AE2's ripple and lit border. Effects stay on or in front of
  the front face, since machines get built into walls; the clicking together and the embers are the two
  exceptions. GTO's GTCEu 26.12.9 sends the client `RecipeLogic.status`, a multiblock's `isFormed` and
  `activeBlocks`, but not recipe progress, why a machine stopped, or which blocks a multiblock has: the
  mod reruns `Structure.match` on the client for those. A generator with a full buffer also waits, so
  generators get no sign. AE2 doesn't tell a cancelled craft from a finished one.
- **HUD, built in 0.5.0 (2026-12-23):** picked on "Hotbar and pickup playtest" (private:
  <https://claude.ai/artifact/PTvjeuRdrSPtJTeUn7gYMC>). Marker glides in 200 ms (or jumps, hops); item
  swings (still, grows); name on a tag (fades, slides); count rolls (squashes, lights up); pickup list
  for 3 s with totals, 97% across and 63% down (off, icons, by the crosshair); red pulse below 10%
  durability (off). The tag sits above the hearts, so it never hides them. Dropped by warpledge: smooth
  bars, a stretching marker, a lifting item, no name, dropping in, cracks on the icon, blocks left.
- **World effects:** sparks and landing dust, better explosions, and particles that suit the block, both
  when you touch it and when you place it. Falling leaves, kept cheap: Cull Less Leaves and Leaves Be
  Gone in the pack don't add any. Dropped by warpledge: chunk fade-in.
- **Your own death:** the player falls as a ragdoll, seen in first person. Builds on the pieces from mob
  deaths (0.4.0). Yes Steve Model replaces the player's model, so it needs its own check.
- **Camera, hands, menus:** hand sway, camera weight (off by default), button, scroll and chat motion.
  Anything that makes the camera jump moves it smoothly instead.
- **Tool animations, built in 0.8.0 (2026-12-24):** picked on "Tool animations playtest" (private:
  <https://claude.ai/artifact/CEAzx71ApYGuDWMytHki4y>). First person only: Better Combat animates weapon
  attacks and Yes Steve Model replaces the player model. Coming out, every time (when you stop scrolling,
  after 15 s): sword drawn with a glint (twirls, on guard), pickaxe and axe off the shoulder (tossed),
  shovel spins (scoops up), hammer heavy (off the shoulder), wrench finger spin (from the belt), drill
  revs up. Mining: pickaxe overhead, axe sideways (splits), shovel digs and throws, hammer slams, wrench
  ratchets (unscrews), drill pushed in (worked around); hits bite (nothing, bounce off). The game's own
  is always a choice. Dropped by warpledge: tossed wrench, palm taps, edge turn, planted shovel, heavy
  pickaxe, pull start, checked drill, left and right, pecks, notches, stabs, scrapes, side slam, taps,
  levers, in and out, view nudge. GregTech's drills point up and to the left in their picture, unlike
  every other tool, so the mod reads a tool's direction from it.
- **Items moving in the inventory:** an own take on Smooth Swapping with more to choose from. The pack's
  Smooth Swapping 0.9.3.2 leaves once this works.
- **New-item mark:** in 0.1.0 already, on the player's own 36 slots only, but also while a chest or
  machine is open. Wanted subtle, and only in the inventory. Goes with the group above.
- **Health bars:** over the mob or player you look at, also when it's hurt, with the lost part chipping
  away and healing filling up. Jade 11.13.3's Entity Health line has to be off with it, or health shows
  twice; that's an option in Jade's settings.
- **HUD and interface:** a hotbar overhaul on top of 0.5.0, an editor to place everything the mod adds to
  the screen (it takes over the pickup list's position sliders), and an exact GUI scale with a preview.
- **Music:** control over the game's music, with continuous play, and a small player at the bottom of the
  inventory, left of the trash slot. That slot is Omni Utilities', so it has to look right without it.
- [x] **Dark mode for every window** (2026-12-23, Omni Enhancements 0.2.0): a light window's texture gets a
  dark copy the first time it's shown, and dark text and light fills change to match. GTO's machines
  get their colours from a list instead, which is swapped without changing the scheme picked in GTO.
  - Picks, from the page "Omni dark mode picks" (private:
    <https://claude.ai/artifact/4jXzAHaB1zH8AoXwQTQBF6>): `Q1A dark=46 text=86% Q2B Q3B Q4A Q5A Q6A Q7B |
    extras: skip, skipmod, sliders, fields, creative, adv`. Slate, sunken slots, flat edges, lighter
    side buttons, dark metal for steam machines, dark parchment and a moon button beside the window.
    Text, slots, edges and the button are settings too, at warpledge's request.
  - Tested by script in a copy of the Dev 37 pack: about 65 windows, the moon button, exceptions, the
    settings pages and EMI's recipes. Drawing a window takes up to 0.08 ms a frame longer (0.05 ms with
    plain Complementary Unbound), and a texture about 3 ms once, when first shown. Not tested:
    warpledge's own shader edit, the two keys, FTB Quests, and most maid windows.
  - Vanilla's grey buttons stay as they are, and so do Ad Astra's middle-grey windows other than the
    coal generator's.
- **Durability and charge on the icon:** numbers or a bar, as DuraDisplay in GTNH. The pack's Durability
  Tooltip only covers the tooltip.
- **Holo glasses:** a container's contents floating over it, as HoloInventory in GTNH. Can be client only
  where the server has Jade, as the laptop's does: Jade 11.13.3 sends the contents of what the player
  looks at, up to 54 kinds of item, and hides locked containers and unopened loot.

Not decided, from GTNH and missing in GTO: dynamic lights (Angelica), fuller leaves and grass (Better
Foliage), fog by biome and weather (Dynamic Surroundings).
