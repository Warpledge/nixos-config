# Config Tweaks — TerraFirmaGreg-Modern

Config file changes made to the base pack. Organized by file.

Client configs were re-applied to the fresh 0.13.17 instance on 2026-11-03. On the 0.13.19 instance the lithium, Create Connected, Sodium Extras and GTCEu values are in place; the Zipline and Reconnectible Chains files appear only after the first launch with those mods.

---

<!-- Template:
## `config/example.toml`

### Setting Name
- **Changed:** `key = old` → `key = new`
- **Why:** Reason
-->

## `config/zipline.json` *(created — did not exist on server)*

### Durability disabled
- **Changed:** `consumeDurability: false` (explicit — was already the hardcoded default)
- **Why:** Prevent zipline items from degrading with use.
- **Note:** `snapRadius` (auto-attach) = 2.0 blocks, `clickReach` (right-click attach) = 3.0 blocks.
- **State:** The 0.13.19 instance has no `config/zipline.json` until Zipline 1.3.0 runs once. Recreate these values after the first launch; 1.3.0 still uses the same keys.

---

## `config/connectiblechains.toml`

### Max chain range
- **Changed:** `maxChainRange = 32` → `128`
- **Why:** Default 32 blocks too short for zipline setups over long distances.
- **Re-applied:** 2026-11-03 on the 0.13.17 instance; the 0.13.7 pack update had reset it to 32. Reconnectible Chains 2.2.5 still reads `maxChainRange` (limit 512) and adds `showRangeWarningHud`, which keeps its default.
- **State:** The 0.13.19 instance has no `config/connectiblechains.toml` until the mod runs once. Re-apply 128 after the first launch.

---

## `config/waystones-common.toml` (removed with Waystones)

Waystones was replaced by Via Romana on 2026-11-03; this config is no longer used. Values kept for reference.

### Cooldowns
- **Changed:** `warpStoneCooldown = 30` → `10`, `inventoryButtonCooldown = 300` → `10`
- **Why:** Private server, no reason to gate teleportation heavily.

### XP cost disabled
- **Changed:** `maximumBaseXpCost = 3.0` → `0.0`, `dimensionalWarpXpCost = 3` → `0`
- **Why:** `maximumBaseXpCost = 0` disables all distance-based XP costs. Dimensional warp cost also zeroed. All multipliers were already 0.

---

## `defaultconfigs/ftbranks/ranks.snbt` + `Aevum/serverconfig/ftbranks/ranks.snbt`

Server-side only; not applied to the client instance.

### Simplified to two ranks
- **Changed:** Removed `member`, `vip`, `moderator` ranks and all `command.*: false` denials from `novice`
- **Why:** Server is private (2 players). The `novice` rank's explicit command denials were blocking op-level players from using commands like `/chunky` even with `command: true` in the admin rank. FTB Ranks wildcard doesn't reliably override explicit node denials from always-active ranks.
- **Result:** `novice` (everyone) has no command restrictions and generous chunk limits. `admin` (ops) gets `command: true` with nothing blocking it.
- **Note:** Both files must be kept in sync — server overwrites `Aevum/serverconfig/` on shutdown, `defaultconfigs/` is the persistent source of truth for new worlds.

---

## `config/DistantHorizons.toml`

Not re-applied to the 0.13.17 instance: DH moved from 3.0.2-b to 3.3.3 and the mod changed substantially. The keys still exist, but the values below are from the older version. The 0.13.17 pack config already has `distantGeneratorMode = "INTERNAL_SERVER"` and `enableAdaptiveTransferSpeed = true`; `noiseIntensity` and the cave-block list were left at the pack defaults pending testing. Chunky was removed on 2026-11-03: DH 3.3.3 crashed during worldgen with `ChunkyProvider.get`.

DH 3.4.1 was suspected of the 2026-12-13 `NullPointerException: Biome: 215` crash, but DH 3.2.0-b crashed the same way. The cause was Streams Reflowing, which was removed; DH 3.4.1 was restored with its config from `config/DistantHorizons.toml.bak-2026-12-13-dh341`. The 3.2 config is kept as `config/DistantHorizons.toml.bak-2026-12-13-dh320`.

The restored 3.4.1 config is the pack default: `chunkGeneratorMode = "FEATURES"` (the key was `distantGeneratorMode` before 3.4), `noiseIntensity = "0.05"`, `ignoredRenderCaveBlockCsv = ""` and `enableAdaptiveTransferSpeed = false`. The values below are the old settings, kept for reference; they are not currently set.

### Noise intensity
- **Changed:** `noiseIntensity = "0.05"` → `"5.0"`
- **Why:** Default reset by DH update; restored prior value for better LOD texture detail.

### Chunk generator mode (was `distantGeneratorMode` before 3.4)
- **Changed:** `chunkGeneratorMode = "FEATURES"` → `"INTERNAL_SERVER"`
- **Why:** Most compatible mode — generates structures correctly via the local server.

### Ignored cave blocks
- **Changed:** `ignoredRenderCaveBlockCsv = ""` → full list: `minecraft:glow_lichen,minecraft:rail,minecraft:water,minecraft:lava,minecraft:bubble_column,minecraft:cave_vines_plant,minecraft:vine,minecraft:cave_vines,minecraft:short_grass,minecraft:tall_grass,minecraft:small_dripleaf,minecraft:big_dripleaf,minecraft:big_dripleaf_stem,minecraft:sculk_vein`
- **Why:** Restored prior list after DH update reset the config. Prevents these blocks from rendering underground in LODs.

### Adaptive transfer speed
- **Changed:** `enableAdaptiveTransferSpeed = false` → `true`
- **Why:** Restored prior value; auto-adjusts transfer rate to minimize connection lag.

### Overdraw prevention
- **Note:** v3 config had `"0.0"` (v3's auto). v4 changed auto to `"-1.0"` — kept at `-1.0` (v4 auto).

### Chunky
- **Note:** `Chunky-1.3.146.jar` was present again in the 0.13.19 instance and removed on 2026-12-13. DH cannot build LODs while Chunky is installed; the jar is at `/tmp/opencode/tfg-removed/`.

---

## `defaultconfigs/ftbessentials-server.snbt`

Server-side only; not applied to the client instance.

### Teleport commands enabled with warmup
- **Changed:** Enabled `/home`, `/back`, `/tpa`, `/spawn`, `/warp` (all were `enabled: false`)
- **Warmup:** 3 seconds (must stand still or teleport cancels)
- **Cooldown:** 10 seconds on all commands
- **Max homes:** 3
- **Note:** This is the persistent config — the server copies it to `Aevum/serverconfig/ftbessentials.snbt` on world load. Edit here, not in `serverconfig/`.

---

## `config/lithium.properties` (Radium)

### POI mixin disabled
- **Note:** `mixin.ai.poi=false` was already present. This is the Radium/Canary fix for the Valkyrien Skies `MixinPOIManager` crash.

---

## `config/create_connected-common.toml`

### Redstone link wildcard
- **Changed:** `redstone_link_wildcard = true` to `false`
- **Why:** Required for redstone links and flap bearings to work on Valkyrien Skies ships.

---

## `config/sodiumextras-client.toml`

### Block entity distance culling
- **Changed:** `[embeddiumextras.performance.distanceCulling.tileEntities] enable = true` to `false`
- **Why:** Valkyrien Skies has no compatibility with max block entity distance culling; ships render incorrectly with it enabled.

---

## `config/gtceu.yaml`

### Minimap integration off
- **Note:** `compat.minimap.toggle` leaves FTB Chunks, JourneyMap and Xaero all `false`, and `surfaceRockProspectRange` is `1` (default 24). GTCEu's Visual Prospecting only knows GT ore veins, and TFG generates TFC cluster veins, so enabling it would mark nothing. `worldgen.oreVeins.oreIndicators` is also `false`. Cartography covers the TFC side.
