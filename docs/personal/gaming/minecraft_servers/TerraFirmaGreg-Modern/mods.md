# Mods — TerraFirmaGreg-Modern

Manually added, removed or overridden mods only. Base pack mods are not listed here.

---

## Added Mods

<!-- Template:
### Mod Name
- **Source:** Modrinth / CurseForge / GitHub
- **Version:**
- **Why:** Reason for adding
-->

### BetterBlockZ
- **Version:** 0.2.10-1.20.1-forge
- **Why:** Block improvements/additions

### Distant Horizons
- **Version:** 3.4.1
- **Why:** LOD rendering for extended view distances without performance cost. DH was suspected of the 2026-12-13 `Biome: 215` crash, but 3.2.0-b crashed the same way; the cause was Streams Reflowing. Restored 3.4.1.

### Better Climbing
- **Version:** 3
- **Why:** Improved ladder/climbing mechanics

### Shoulder Surfing Reloaded
- **Version:** 1.20.1-5.4.0
- **Why:** Improved third-person camera

### Third Person Shooting: Zero
- **Version:** 6.0.0
- **Why:** Third-person compatibility between Shoulder Surfing and TACZ

### Via Romana
- **Version:** 2.2.3+1.20.1-forge
- **Why:** Road-network fast travel; replaces Waystones

### Create: Sound of Steam
- **Version:** 0.9.1+1.20.1
- **Why:** Steam whistle instruments

### Create Railways Navigator
- **Version:** 0.10.1-beta+mc1.20.1-C6
- **Why:** Train scheduling and passenger information

### Dragonlib
- **Version:** 3.1.0-beta.2+mc1.20.1
- **Why:** Dependency for Create Railways Navigator. 3.0.29 stopped the game loading; 3.1.0-beta.2 works.

### Entity Texture Features
- **Version:** 7.2.9
- **Why:** Entity texture support for resource packs. TFC Livestock Skins, the TFG optional mod that needs it, is not installed.

### Entity Model Features
- **Version:** 3.3.16
- **Why:** Entity model support for resource packs; pairs with ETF.

### MidnightLib
- **Version:** 1.9.2
- **Why:** Dependency for Via Romana

### Data Anchor
- **Version:** 1.0.0.24
- **Why:** Dependency for Via Romana

### Yes Steve Model
- **Version:** 2.6.5-forge+mc1.20.1
- **Why:** Custom player model support
- **Note:** Needs `~/.ysm` read and mmap in the Prism AppArmor profile.

### Cartography
- **Source:** Modrinth
- **Version:** 0.5.3-beta
- **Why:** TFC map with rock, temperature and rainfall layers, plus ore discovery tracking. Clicking or breaking a surface nugget marks its cluster, which is how TFG's TFC vein indicators appear. It does not reveal buried veins.
- **Note:** Needs Blaze Map. Tracks only `tfc:ore/small_*` blocks; `tfc:deposit/*` surface rocks and exposed vein ore blocks are not registered, and discoveries show only on the Geology map type (the world map defaults to Aerial View). Verified marking small ores on 2026-12-13. FancyMenu stops its layer buttons showing as selected, which is cosmetic. Last built 2025-02; it initializes cleanly against tfc 3.2.28.

### Blaze Map
- **Source:** Modrinth
- **Version:** 0.7.5-beta
- **Why:** Map backend Cartography needs. Turn its own minimap off with `/blazemap minimap off` to keep Xaero's.

### Create: Extra Gauges
- **Version:** 2.0.7
- **Why:** Additional gauges and displays for Create machinery

### Chimes
- **Version:** 2.1.1
- **Why:** Ambient chime sounds

### Resourcify
- **Version:** 1.8.8
- **Why:** In-game resource pack manager

### Touhou Little Maid
- **Source:** Modrinth
- **Version:** 1.5.3-forge+mc1.20.1
- **Why:** Solo companion and maid task system; cosmetic and homestead help, not part of TFG progression
- **Note:** No 1.20.1 GregTech maid addon exists; GTMaid and TLMNotHard are 1.12.2 GTNH only. Touhou Little Maid Sophisticated is not added because it depends on Sophisticated Backpacks, which 0.13.20 is replacing with GregPacks. Maids are obtained early through a KubeJS spawn-egg recipe (wool cloth and copper); fairy spawns are off and any `#tfc:foods` item tames. The altar is buildable with TFC logs and red alabaster through tags, but its recipes still need Power Points, which now come from chest and fishing loot. TFCMaid already rewrites TLM's altar recipes with TFC items.

### TFCMaid
- **Source:** Modrinth
- **Version:** 1.0.3-forge-1.20.1
- **Why:** TFC compatibility layer for Touhou Little Maid; adds TFC farming, animal chores and feeding/drinking
- **Note:** In development; some TFC tasks are still missing.

### Maid Please Help Me Forge
- **Source:** CurseForge
- **Version:** 0.1.6-1.20.1
- **Why:** Lets maids forge on the TFC anvil; beta addon.

### MaidUseHandCrank
- **Source:** Modrinth
- **Version:** 1.6.1-forge_47.4.10-1.20.1
- **Why:** Lets maids operate Create hand cranks; SU output scales with favour.

### Maid Useful Task
- **Source:** CurseForge / GTO instance
- **Version:** 1.4.2
- **Why:** Adds logging, structure locating and PlayerRevive revival to maids.

### Maid Storage Manager
- **Source:** CurseForge / GTO instance
- **Version:** 1.15.6
- **Why:** Lets maids sort, store and retrieve items; keep networks small to avoid TPS cost.

### Maid Storage Manager Extension
- **Source:** CurseForge / GTO instance
- **Version:** 1.4.5
- **Why:** Adds patrols and Create compatibility to Maid Storage Manager.

### Touhou Little Maid: Manager
- **Source:** CurseForge / GTO instance
- **Version:** 1.0.3-beta2-forge1.20.1
- **Why:** Maid management UI.

### Maid Always Follow
- **Source:** CurseForge / GTO instance
- **Version:** 1.0.2
- **Why:** Keeps the maid close to the player.

### Omni Utilities (trash only)
- **Source:** own build, `~/Projects/omniutilities-modern` (port of the GTNH mod's trash, 2026-12-13)
- **Version:** 1.20.1-0.1.1 in the client instance (2026-12-21, not launched there yet)
- **Why:** Trash slot on the inventory with auto-trash filter, timed recovery and a valuables check; preferred over the CurseForge Trash Slot, which is not installed. Tested in singleplayer 2026-12-13. Needed on the server too; the 0.13.21 server pack from 2026-12-14 includes it. Settings in `config/omniutilities-client.toml` and the world's `serverconfig/omniutilities-server.toml`.

### Prospecting Map
- **Source:** own build, `~/Projects/tfc-prospect-map` (2026-12-13)
- **Version:** 1.20.1-0.1.0
- **Why:** Records TFC propick and TFG ore prospector results on a Blaze Map **Prospecting** map type, one marker per ore per 32-block cell, labelled like `Hematite ×431`. Needs Blaze Map; markers show only on that map type.
- **Note:** TFG's tiered prospectors (copper to red steel) run server-side and fire no event, so the mod rescans the same box client-side using TFG's own bounds and tags.

### Omni Crafter
- **Source:** own port, `~/Projects/omnicrafter-1201`, branch `1.20.1-forge` (2026-12-13)
- **Version:** 1.20.1-0.1.0
- **Why:** Crafting-chain planner and drawer; plans vanilla crafting-table recipes from EMI and crafts the chain from the inventory. Ported from the NeoForge 1.21.1 mod; 101 tests pass, in-game untested. Second build centres text from Inter's real metrics, defaults Browse to craftable-only with a `SHORT ITEMS` toggle, and adds `/omnicrafter dump` for plan diagnostics. Works on the Crafting Station (the pack's crafting table) and in the inventory; with the recipe book open it folds to its side tab on the book's left edge. Third build makes Browse amount-aware and follow the open menu's slots, batches the drawer's draws for the tree view, and hides SHORT ITEMS when the inventory has no stake in them. Browse round 11: AE dark wells with no green border, a remembered 16–32 px icon stepper, counts only above 1, and the panel shadow centred. Round 12 gives the amount its own card under the name (Shift 16, Ctrl 64 in the − and + tooltips, MAX with the limit in its tooltip, click the number to type an amount), draws Browse counts over the icons, and moves Craft to a progress pill in the view pane's corner, and hides the ready line in favour of a check on the icon, with short, failure and run messages moving into the drawer's top. Browse round 13 turns the drawer top into a search field with an icon-size glyph, the ten GTNH category buttons and a sort arrow (NEI order, amount, name; mod groups items under sticky headers), with `@mod`, `$tag` and `#tooltip` search; SHORT ITEMS is gone and the craftable count sits on the bottom line. Round 14 makes Browse own the whole panel: search and categories are pill cards with the icon-size and sort controls, sections carry a colour per mod, collapse on click and pin in their own strip, the sort pill reads NEI / AMT / NAME / MOD, the panel uses the cards' room above and below for the full drawer height, and the pinned strip holds the one header so it never doubles. A run's progress now lives only in the crafting card below (the top strip appears only when that card has no room), the craft pill shows no progress of its own, and Browse shows the item's normal tooltip on hover. Tree round 15 keeps the part card floating beside its slot and adds the tree's corner minimap when the chain does not fit at the current zoom (status-coloured silhouette, accent viewport, click or drag to move), arrow-key slot focus (Enter opens the part card, F fits the tree, Tab switches Tree/Overview), per-target zoom and pan remembered for the session, and a run keeping the step being crafted in view; Browse's scrollbar stays inside the panel and scrolling stops with the last row in view. UI polish: hovering any item in the tree, Overview, part card, target cards, raw materials, history or Browse shows its full item tooltip plus the drawer's status lines; Browse gets a stronger selected category, slot hover ring, brighter headers and more tooltips; the view switch has cleaner icons and an accent active state; Overview's root row is bold and craft rows are slightly stronger; tooltips mention the F and Tab keys. Interface pass 2: removed panel shadows; Browse's hover ring stays inside its slot; view icons stay in place when a status line appears; clicking History's +N opens a popup with all entries to pick; auto-expand keeps the drawer open across every gap in its frame and closes only when the mouse leaves the whole rectangle; TFC's advanced shaped and shapeless crafting recipes (such as the bronze pickaxe) are found by the planner, and an in-stock target reads "✓ in inventory". GT tools now plan when selected from inventory or EMI with saved `Damage:0` and derived `GT.Tool` stats (such as Harvest Level and Tool Speed) that the fresh recipe output omits; recipe-result NBT matching treats the recipe's tags as a subset of the selected stack's. Controls update: the target keybind defaults to C instead of O, and Tab is never consumed by the drawer so the player's Tab inventory key closes screens normally (Tree/Overview still switches with the view icons). Installed 2026-12-15, in-game untested.

---

## Removed Mods

<!-- Template:
### Mod Name
- **Why:** Reason for removal
-->

### Zipline
- **Version:** 1.3.0
- **Why:** Needs a chain item the pack does not have; neither vanilla nor custom chains worked. Jar and config in `/tmp/opencode/tfg-removed/`.

### Reconnectible Chains
- **Version:** 2.2.5
- **Why:** TFC has no iron chain, and its custom chains did not satisfy Zipline; removed with it. Jar and config in `/tmp/opencode/tfg-removed/`.

### DarkModeEverywhere
- **Version:** 1.20.1-1.2.5
- **Why:** Its darkening breaks text contrast in many mod GUIs. Jar and config in `/tmp/opencode/tfg-removed/`.

### Better Combat and Simply Swords
- **Why:** Removed during playtesting to keep the combat and animation stack simple; TACZ and the rest of the pack do not need them.

### Effortless Building Expanded and Placement Fix
- **Why:** Its placement modes bypass block physics and mining restrictions, which breaks TFC progression.

### No Chat Reports
- **Why:** The 0.13.19 pack does not ship it, so the 2.2.2 downgrade no longer applies.

### Tom's Performant Storage
- **Version:** 0.1.0+1.20.1
- **Why:** Not re-added in 0.13.19. Its inventory scans cost TPS when crafting stacks, as the GTNH build did; Sophisticated Storage covers the role.

### Tom's Simple Storage Mod
- **Version:** 1.7.1
- **Why:** Not re-added in 0.13.19; Sophisticated Storage covers networked storage.

### Observable
- **Version:** 4.4.2
- **Why:** Not re-added in 0.13.19.

### Caelum
- **Version:** 1.20.1-2.0.0.0
- **Why:** Not re-added in 0.13.19; TFG no longer lists it in the optional mods.

### TFC Caelum
- **Version:** 1.2
- **Why:** Caelum compatibility addon; gone with Caelum.

### BlueMap
- **Version:** 5.12-mc1.20-6
- **Why:** Removed by hand on 2026-12-13. The client does not need a web map; `bluemap/` and `config/bluemap/` remain.

### Valkyrien Skies stack (VS2, Clockwork, Kelvin)
- **Versions:** 2.4.11, 0.5.7.2, 0.5.2
- **Why:** Physics ship sandbox with no TFC progression role. It was not the Biome 215 crash cause, but it stays out as low value and high risk. Jars are in `/tmp/opencode/tfg-removed/`; its config changes were reverted on 2026-12-13.

### Streams Reflowing
- **Version:** 2.17.5
- **Why:** Crashed TFC chunk generation on 2026-12-13 with `NullPointerException: Biome: 215` in `TFCBiomes.getExtensionOrThrow`. DH 3.2 crashed the same way with Streams present, so Streams was the cause. Jar moved to `/tmp/opencode/tfg-removed/`.

### Chunky
- **Version:** 1.3.146
- **Why:** Distant Horizons 3.3.3 crashed on world generation with `ChunkyProvider.get`; the TFG optional mods page also says DH cannot build LODs while Chunky is installed. Re-added by the 0.13.19 instance and removed again on 2026-12-13 for DH 3.4.1. Jar moved to `/tmp/opencode/tfg-removed/`.

### Waystones
- **Version:** 14.1.20
- **Why:** Replaced by Via Romana for fast travel. Jar moved to `/tmp/opencode/tfg-removed/`.

### Raw's Visual Keybinder
- **Version:** 1.20.1-0.1.12
- **Why:** Not reinstalled in the 0.13.17 instance.
