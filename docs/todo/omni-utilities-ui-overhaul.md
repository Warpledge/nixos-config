# Omni Utilities UI overhaul

**Goal:** give Omni Utilities a new Alt menu where the widgets are the menu and modes are easy to reach however many there are, clean up the Settings window (one home per setting, a smaller and better-scaling window), and make the mode previews much higher quality, then fix the bugs found along the way. Item 3 under **Omni Utilities** in `quick-todos.md`.

Added 2026-11-30.

## What's already in the repo

- Source: `~/Projects/ezminer-balanced`, branch `balanced`, last build 16-pre10 (commit `be291df`). `origin` is the private `Warpledge/omni-hand` repo. Builds are recorded in `docs/personal/gaming/minecraft_servers/GTNH/2.9.0/mods.md`; test instance as in `omni-hand-batches.md`.
- Alt menu: `client/menu/OmniMenuScreen.java` (2041 lines: tabs window, wheel, zen and hotbar layouts, view pill), `MenuModel.java` (each mode's pane rows in `rows()`), `HotbarMenu.java`, `MenuLook.java`, widgets in `client/menu/widget/` (`WidgetHost`, `WidgetLayout`, `PreviewWidget`, `ToolsWidget`, `ModeInfoWidget`, `TapesWidget`, `MbChecklistWidget`, `MbHologramWidget`).
- Settings: `client/gui/settings/SettingsPanel.java` (pages and categories), `ModeRows.java` (a mode's page), `LookRows.java` (Menu, HUD, Hotbar, Effects, Belt, Trash, Flair pages), `Previews.java` plus `EditorPreview`, `BeltPreview`, `TrashPreview`, `FlairPreview`, `MovePreview`; HUD editor `client/gui/HudConfigGui.java`.
- Previews today: `client/menu/IsoRenderer.java` and `ModePreviews.java` draw flat-coloured iso cubes.
- Picks pages (open with the Artifact tool's read action to see the agreed designs and reuse their code):
  - Alt menu: "Omni Utilities UI Overhaul", https://claude.ai/artifact/K5C8WzvBLLXjQ1jLrnc47Y. Its JavaScript renderer (textures, painter-sorted faces, particles, drops) is the model for the new previews.
  - Settings window: "Omni Utilities Settings window", https://claude.ai/artifact/8YmSmL53qG6416Z7Ei5e6U, with the hover-driven Multiblock and Mining previews and the one-home table.

## Agreed picks

Picks lines from warpledge, 2026-11-30:

```
overhaul r2: fourth=carousel panel=tiles ring=dials strip=rows switch=[scroll,keys,peek] blockKey=tapAlt groups=views frame=titled place=free widgets=[editMode,hudPin,perView] render=lit cam=sway anim=[ghost,items,particles,outline] noSetting=[]
settings r1: layout=side nav=rail text=small scale=own rows=auto desc=hover hover=[callout,option,isolate] subTabs=preview keys=keys fx=mode homes=suggested
```

What they mean:

- **Alt menu.** Four switchers, picked in Settings › Menu: side rail (with the Mode widget beside it), hotbar strip (stacked rows: sub-mode slots over the picked mode, settings chips over those), ring (dials: sub-mode tiles round the left half, one dial per setting round the right), carousel (mode cards over the crosshair, sub-modes and settings dropping down under the focused card). Grouped by the three views. Alt + scroll cycles, key hints and hover peek on; no type-to-jump, no recent modes.
- **Quick buttons in each switcher:** undo, redo, block modes off, settings, widgets list (rail foot, both ends of the strip, round the ring's bottom right, over the carousel). The Tools and Preview widgets go. ⚙ in a mode panel opens that mode's Settings page.
- **Widgets:** titled frames, placed anywhere, layout mode before they move, a set per view, every one but the Mode panel can be hidden (the eye quick button brings them back), pinning keeps one on the HUD.
- **Previews:** textured and lit, sway camera, ghost blocks, target outline, particles, drops flying in. One renderer for sub-mode tiles, hover peek, the HUD square and every Settings preview. Pipes join up end to end.
- **Every in-game option from the round 2 checklist is kept** (`noSetting=[]`).
- **Settings window:** a side panel at its own scale (same size at any GUI scale) with small text and a UI size setting; icon rail with flyouts; rows show choices inline when they fit, a ◂ value ▸ switch when not; descriptions as tooltips. Hovering a setting points at what it changes, hovering a choice previews it, and the rest dims. The sub-mode chips on a mode page become a "Previewing" switch on the preview.
- **No setting is removed.** One home per duplicated setting, the suggested split: quick controls in the Alt menu panel (ranges, amounts, building shape options, swap brush, spacing, snap and pattern, guide shape and colour, pipe limit and fluid check, measure axis legs, the Multiblock editor button), looks and preferences in Settings (mining preview and style, guide outline, behind blocks, layers, placed blocks and distance, measure through blocks, all hologram rows), Multiblock Focus in both.
- **Other duplicates:** mode keys and "in the menu" live only in Keys › Mode keys; mode effects live on their mode page and Effects keeps toasts.
- **HUD:** the HUD page leaves the categories; an Edit HUD button in the window header opens the HUD editor, which holds every HUD setting on one screen.

Added by warpledge with the picks (2026-11-30), not yet on a picks page:

- A pinned widget shows in its slim frame outside the Alt menu.
- Several styles for drops flying to you (picks page first).
- Double-tapping Alt toggles block modes with a small popup on and off. The menu mustn't flash on screen while doing it: show nothing until Alt has been held past the double-tap window, then fade the dim and the menu in rather than cutting to them.
- A Settings › Settings window page so the window's own look uses the options from the Settings picks page (layout, categories, text size, UI size, rows, descriptions, hover behaviour).
- The Alt menu gets a UI size setting too, so it fits at GUI scale 3 and 4.

## Steps left

Each phase is one session in the mod folder, like `omni-hand-batches.md`: build the jar, hand it back for testing, commit and push `balanced` to `origin` once warpledge confirms, record the build in `mods.md`, tick the phase here. Start each phase in a fresh session; this note and the two picks pages hold everything it needs.

1. [x] **Bug scan (16-pre7).** Read `SettingsPanel`, `ModeRows`, `LookRows`, `Previews` and the pane rows in `MenuModel` for bugs and errors: the mode previews that play at random and glitch, rows that write the wrong field, resets that miss fields. List them for warpledge before fixing; fix the agreed ones. Done 2026-11-30 in 16-pre7 (`fcfe6c7`): all nine found fixed, plus the hotbar menu's reversed sub-mode scroll; `SETTINGS_TAB` now allows pages up to 63 for phase 3.
2. [x] **Preview renderer.** Port the picks page renderer to GL: block icons from the atlas per face, per-face shading, side gradient, ground shadow, ghost blocks, target outline, particles, drops flying in, joined pipes. Replace the flat cubes in `IsoRenderer` and `ModePreviews`; use it for tiles, peek, HUD square and Settings. Add General › Previews. Picks page for the drop-flight styles first. Done 2026-11-30 in 16-pre8 (`a7a7a9f`), with the in-world chain ripple and styled drops folded in (Server › Performance › Chain Ripple).
3. [x] **Settings window.** Own scale and UI size, small text, the side panel with the icon rail, inline or ◂ ▸ rows, tooltips, hover callouts, option preview and dimming. Mode pages per the one-home split and the Previewing switch; Keys and Effects per the picks; HUD page out, Edit HUD in the header, HUD editor holds all HUD settings. Settings › Settings window page. Keep every setting: check each one against the old pages before committing. Done 2026-12-02 in 16-pre9 (`a434792`), changed in testing by the round 2 and 3 picks below: Settings is centred and resizable with a labelled sidebar, the Alt menu hides behind it, and Menu, Hotbar menu and Widgets moved to Edit HUD's Alt menu tab beside the live menu. Also: whole-row hover, previews that keep playing on hover, a HUD that shrinks to its shown parts, and the held HUD view always on in block modes.
4. **Alt menu.** The switcher framework and the four switchers with their panels, quick buttons, block modes off, double-tap Alt with the popup and the delayed fade-in, hidden and pinned (slim) widgets, layout mode, widgets per view, Alt menu UI size. The in-game options from the round 2 checklist go in Edit HUD › Alt menu (its Menu and Widgets pages, since 16-pre9). Split into three test builds on 2026-12-02:
   - [x] **4a.** Switcher framework, side rail, Mode panel, quick buttons, block modes off, double-tap Alt with the popup and delayed fade, Alt menu UI size; the old layouts and the Hotbar menu page retired; Edit HUD's Menu page rewritten. Done 2026-12-02 in 16-pre10 (`be291df`), tested by warpledge. Also retired: Reopen on last tab, the limit and hint lines, the big preview and the hover tooltip. Widgets still draw over the menu, so 4c should move Mode info and Tapes off the rail's edge.
   - [ ] **4b.** Hotbar strip, ring (dials) and carousel.
   - [ ] **4c.** Widgets: hide (eye), slim pinned frame, layout mode, a set per view; the "your own" grouping with its group editor.

## Open questions

- ~~Retire the old Alt menu layouts (tabs window, wheel, zen, hotbar menu) and the Hotbar menu page, or keep them as options next to the switchers?~~ Retire them (warpledge, 2026-12-02). Also decided then: the side rail is the default switcher, Recent modes is a setting that starts off, and picking a mode or sub-mode turns block modes back on.
- ~~Which drop-flight styles to offer (phase 2 picks page).~~ Answered below.

## Settings window picks, rounds 2 and 3 (phase 3)

"Omni Utilities Settings Navigation", https://claude.ai/artifact/UMBUyZ6neVPuKrByrpjpeA. Round 2's icon rail with hover flyouts was hard to use, so warpledge asked for more room (2026-12-02). Picks line:

```
settings r3: width=75 layout=top nav=tree extras=[dots,crumb] edit=[side=away,switch=tabs]
```

Also from warpledge that day: Menu (Look), Hotbar menu and Widgets leave Settings for Edit HUD, Previews stays; Edit HUD keeps its name; closing Settings brings the Alt menu back. After testing, the width became resizable with 35 % as the default.

## Drop-flight picks (phase 2)

"Omni Utilities Drop Flight", https://claude.ai/artifact/KzpdretzduhLwaT1uwkcW7. Picks line from warpledge, 2026-11-30:

```
drops r1: default=hop offer=[hop,magnet,vortex,burst,bounce,stream,merge,fade] to=slot speed=normal fx=[trail,sparkle,count,shadow] where=world
```

`where=world` means real pickups use the style too. warpledge added that chain breaks (vein mining, farming harvest, multiblock disassemble) remove every block in one go, so the effects all pop at once. They asked for a real ripple (2026-11-30): blocks break in order outward from the mined block, a capped number per tick, each with a crack and particles, drops spawning as each goes. Folded into phase 2.
