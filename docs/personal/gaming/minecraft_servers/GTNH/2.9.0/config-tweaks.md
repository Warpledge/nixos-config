# GTNH 2.9.0 Config Tweaks (QoL / Difficulty)

Paths are relative to `.minecraft`. Defaults below were read from the 2.9.0 instance on
2026-11-01. Files for hand-added mods do not exist until those mods are installed.

The list is complete for what was actually edited: hashing the 2.8.4 instance's
`config/` against the pack's own 2.8.4 tree found 69 differing files out of 8,497, and
the rest were mod-version noise. Apply them in small groups and launch between groups.

## HUD

### InGameInfoXML: `config/InGameInfoXML/InGameInfo.xml`

**Removed on 2026-11-17 for InfoHUD** (see [mods.md](./mods.md#infohud-added-on-2026-11-17)).
The custom layout and `InGameInfoXML.cfg` are in `backups/removed-mods/2026-11-17/`; the
list below is what it showed, kept as a guide for rebuilding it in InfoHUD's editor.

- **Removed:** dimension and chunks line, temperature, light levels, entity count, chunk
  coordinates, storm countdown, FPS, facing direction, X/Y/Z
- **Top left:** username with ping icon; year, day and time; biome and humidity; moon
  phase as a fraction; biome-aware weather; chunk center, slime chunk and GT ore chunk
  indicators; Thaumcraft warp (total plus perm, sticky and temp) and Blood Magic LP, both
  color coded; up to 3 nearby players with distance
- **Middle left:** equipped item and armor durability, color coded by condition
- **Bottom right:** active potion effects with timers, up to 9 slots

## GregTech

### Pollution: `config/GregTech/Pollution.cfg`

- `B:"Activate Pollution"=false` (2.9 default: `true`)

### World Generation: `config/GregTech/WorldGeneration.cfg`

Both defaults are `true`, set to `false`:

- `B:generateUndergroundDirtGen=false`
- `B:generateUndergroundGravelGen=false`

### Machine Explosions: `config/GregTech/GregTech.cfg`

All seven default to `true`, set to `false`:

- `B:machineExplosions`
- `B:machineFireExplosions`
- `B:machineFlammable`
- `B:machineNonWrenchExplosions`
- `B:machineRainExplosions`
- `B:machineThunderExplosions`
- `B:machineWireFire`

### Client: `config/GregTech/Client.cfg`

- `B:wailaAverageNS=true` (default: `false`). GT's own config wins over NH-Utilities'
  mixin, so it has to be set here.

## Mobs & Difficulty

### Special Mobs: `config/SpecialMobs.cfg`

Same keys and defaults as 2.8.4. Each appears once per mob section, so edit the one in
the named section.

Variant weights are pack defaults except for the variants disabled on 2026-12-20. Every
special variant was set to `0` from 2026-11-01 to 2026-11-10 and restored together.

`B:enderman_griefing=false` [true]: endermen never pick up or place blocks. The mod reads
this switch, so it applies even if `mobGriefing` is on.

Disabled (`0`) on 2026-12-20:

- `creeper_rates`: `fire`, `lightning`
- `enderman_rates`: `lightning`
- `skeleton_rates`: `fire`, `gatling`, `poison`, `spitfire`
- `silverfish_rates`: `poison`
- `slime_rates`: `lemon`, `strawberry`
- `spider_rates`: `poison`
- `zombie_rates`: `fire`, `plague`
- `pigzombie_rates`: `plague`

Also on 2026-12-20: `I:plague_bow`, `I:plague_sword`, `I:poison_bow` and
`I:poison_sword` are `-1`; `_extra_spawning` `I:nether_fire_creeper` is `0`; and
`blaze_rates` `B:_special_blazes=false` disables all special blazes, leaving vanilla
blazes. Special ghasts and `lavamonster_fires=false` are unchanged. Gatling Skeleton has
no knockback switch: its knockback comes from its bow's random Punch enchantment, so the
variant weight is `0` instead. Vanilla witches and cave spiders still poison, and ghasts
and vanilla blazes still shoot fireballs.

### Infernal Mobs: `config/InfernalMobs.cfg`

Modifier counts, health factor, rarities and the `mm_*` values are the pack defaults.

Kept off, each default `true`:

- `MM_Blastoff`, `MM_Gravity`, `MM_Choke`, `MM_Darkness`: fling you into the air, drag
  you around, drain your air through armor or blind you
- `MM_Exhaust`: adds hunger exhaustion (chosen when Hunger Overhaul slowed hunger, which
  is vanilla again since 2026-11-18)
- `MM_Poisonous`, `MM_Vengeance`: vengeance reflects half your damage with no cap
- Since 2026-12-20: `MM_Fiery` (sets the attacker on fire), `MM_Ghastly` (fires ghast
  fireballs), `MM_Storm` (lightning storms) and `MM_Alchemist` (can throw splash poison)

Still on: `MM_Webber`, `MM_Quicksand`, `MM_Wither` and the remaining pack defaults.
`MM_Webber` returns before placing a cobweb unless `mobGriefing` is on, so it does
nothing with mob griefing off.

The laptop's server copy of this file must match the client's, since the server decides
which modifiers a mob gets; the local debug server's `config/` copies match the client
on 2026-12-20.

### Anger Mod: `config/angermod.cfg`

The file moved out of `config/GTNewHorizons/` and the flat keys are gone. 2.9 uses
sections:

- `kamikaze` → `B:enabled=false`, or keep it on with `I:chance=0` [10]. The section also
  has `B:doTerrainDamage=false` by default.
- `friendly-animal-revenge` → `B:enabled=false` [true]

## Thaumcraft

### Thaumcraft: `config/Thaumcraft.cfg`

- `B:wuss_mode=true` (default: `false`). Warp still accumulates; its side effects stop.
- `I:biome_taint_spread=0` [200]: no taint when a block updates. Existing tainted land
  stays, and the wiki warns the option may not stop every spread path.
- `I:research_difficulty=-1` [1]: all research is bought directly with research points,
  with no research-table minigame. Set on the client and local debug server on
  2026-12-20.

## Food & Survival

### Hunger Overhaul: `config/HungerOverhaul/HungerOverhaul.cfg`

Since 2026-11-18 hunger, healing and low-stat effects are vanilla, to match GregTech
Odyssey (1.20.1, no Hunger Overhaul; vanilla hunger plus Farmer's Delight). Every option
in the `difficulty scaling`, `food`, `health`, `hunger` and `low stats` sections was set
to the `[vanilla: ...]` value the file lists, except `difficultyScaling` and
`difficultyScalingBoneMeal` (farming) and `addFoodTooltips`. The farming sections
(growth delays, seeds, harvesting, HarvestCraft) stay as GTNH ships them. Backup:
`HungerOverhaul.cfg.bak-2026-11-18`. The changed keys [previous value]:

- `S:hungerLossRatePercentage=100.0` [25], `I:minHungerToHeal=18` [8],
  `B:disableHealingHungerDrain=false` [true], `B:modifyRegenRateOnLowHealth=false` [true]
- `B:modifyFoodValues=false` [true], `B:addWellFedEffect=false` [true]; the food
  dividers stay `2.0` and `20.0`, unused while food values are unmodified
- `difficultyScalingEffects`, `difficultyScalingHealing`, `difficultyScalingHunger`,
  `difficultyScalingRespawnHunger` all `false` [true]
- `B:addLowStatEffects=false` and `B:addGuiText=false` [true], plus the weakness and
  mining-slowdown debuffs `false` [true]; nausea and slowness were already off

Spice of Life was compared with GTO's (Carrot: +1 heart per 10 different foods up to +10;
Classic: decay over the last 5 meals) and left as GTNH has it, by choice.

### Spice of Life: `config/SpiceOfLife.cfg`

- `B:food.modifier.enabled=true` is already the default, nothing to change

## Gameplay QoL

- **LootGames**: `config/lootgames/games/game_of_light.cfg` → `I:weight=0` [1]
- **StructureLib**: `config/structurelib.cfg` → `I:autoPlaceBudget=200` [25],
  `I:autoPlaceInterval=50` [300]
- **EnderStorage**: `config/EnderStorage.cfg` → `item.storage-size=2` [1]
- **Iguana Tinker Tweaks**: `config/IguanaTinkerTweaks/main.cfg` → `B:easyToolRepair=true` [false]
- **AE2**: `config/AppliedEnergistics2/AppliedEnergistics2.cfg` →
  `I:craftAmtButton2=64` [10], `I:craftAmtButton3=256` [100], `I:craftAmtButton4=1024` [1000]
- **Find-It**: `config/findit.cfg` → `S:SearchRadius=48` [16]
- **Bogosorter**: `config/bogosorter.cfg` → `I:dropoffRadius=24` [4]
- **Adventure Backpacks**: `config/adventurebackpack.cfg` → in the `status` section,
  `B:"Enable Overlay"=false` [true]. Leave the `tanks` section alone; that is the worn
  backpack overlay, not the potion HUD.

## NEI

- **Hidden handler**: `config/NEI/hiddenhandlers.cfg` →
  `com.asdflj.ae2thing.nei.InfinityStorageCellUsageHandler`. AE2Things 1.3.4 and 1.3.5
  throw a `NullPointerException` in `getUsageHandler`, which puts "There was error
  during loading recipe" in chat on every usage lookup. The file is read at startup;
  remove the line once a release fixes it.

## Bees

### Gendustry: `config/gendustry/overrides/tuning.cfg`

Keys and defaults are unchanged from 2.8.4. Halve each value:

| Machine | Key | Set | Default |
| --- | --- | --- | --- |
| Mutatron | `DegradeChanceNatural` | 15 | 30 |
| Mutatron | `DeathChanceArtificial` | 40 | 80 |
| MutatronAdv | `DegradeChanceNatural` | 5 | 10 |
| MutatronAdv | `DeathChanceArtificial` | 25 | 50 |
| Imprinter | `DeathChanceNatural` | 10 | 20 |
| Imprinter | `DeathChanceArtificial` | 20 | 40 |

## Server Utilities

The config lives at `.minecraft/serverutilities/serverutilities.cfg`, not under
`config/`. The client keeps its own copy for singleplayer and LAN worlds, and the server
build needs the same edits; `server/ranks.txt` is server-side only. Values are in
[server.md](./server.md#serverutilities).

## Undocumented edits found in the 2.8.4 instance

These were applied by hand in 2.8.4 but never written down. Found by diffing the
instance's `config/` against the pack's own 2.8.4 tree; every key below still exists in
2.9.0 with the old default.

- **Waila**: `config/Waila.cfg` → `I:waila.cfg.alpha=0` [80], `B:waila.cfg.liquid=false`
  [true], `I:waila.cfg.scale=79` [100], `I:waila.cfg.posx=4999` [10000],
  `I:waila.cfg.posy=0` [10000]. Transparent background, smaller and moved from the top
  right.
- **Botania**: `config/Botania.cfg` → `D:flowerParticles.frequency=0.0` [0.75],
  `D:worldgen.flower.tallChance=0.0` [0.05]. Particle and worldgen cost off. The
  `B:shaders.enabled=false` from 2.8.4 was a workaround for the old renderer and is left
  at its default on 2.9; turn it off only if Botania's effects misbehave under Celeritas.
- **Forestry**: `config/forestry/common.cfg` → `B:disable.butterfly=true` [false].
- **BetterQuesting**: `config/betterquesting.cfg` → `S:Theme=betterquesting:shadow_ui_2`
  [light], `B:"View mode"=true` [false]. `B:"Lock tray"=true` is already 2.9's default.
- **Default Server List**: `config/defaultserverlist.cfg` → `B:useURL=false` [true].
- **InGameInfoXML**: `config/InGameInfoXML.cfg` → `S:topleft=2 22` [2 50], which moved
  the custom HUD up to match the layout. The mod was removed on 2026-11-17.

The rest of the hash differences were mod-version noise: new keys added by updates
during 2.8.4's life, configs rewritten by the game, and BetterQuesting's own quest-line
files.

## Added Mod Configs

These files appear once the mod is installed. Check a new version's file for added keys.

- **GTNHRates**: `config/gtnhrates.cfg` → the multipliers are in
  [Balance edits](#balance-edits-2026-11-03). Keep `enableNEIBookmarksContents=false`
  [true]: the bookmark NPE was never confirmed fixed. `ic2CropsYield` now multiplies
  CropsNH drops.
- **EZNuclear**: `config/EZNuclear.cfg` → `B:DEExplosion=false`, `B:IC2Explosion=false` [true]
- **BetterSprinting**: `config/BetterSprinting.cfg` → sprinting in all directions needs
  `B:enableAllDirs=true` in both copies, the client's `client` section [true] and the
  server's `server` section [false]; a server left at `false` overrides the client.
- **Effortless Building Gadgets**: `config/effortless.cfg` → `B:consumesEnergy=false`
  [true] on both sides. The config isn't synced, so a side left at `true` still checks power.
- **NH-Utilities**: `config/NHUtilities/NHUtilities.cfg` →
  `accelerateGregTechMachineDiscount=0.25` [0.8], so GT machines get 25% of the
  acceleration effect, and `enableNumberMultiplierTexture=true` [false]. Left at their
  defaults: `enableTimeAcceleratorBoost=false` (keeps the maximum at 128x),
  `enableSimpleTimeVialRecipe=false`, `limitOneTimeVial=true`,
  `enableAlwaysDisplayRecipeOwner=true`. `enableTimeVial` stays `true`: turning it off
  crashed on load in 1.6.4, and that hasn't been retested on 1.7.0.
- **YesSteveModel Unofficial**: `config/ysmu.cfg`, left at the values the mod writes on
  first launch. It also creates `config/ysmu/`: `custom/` for added models, `builtin/`
  for the ones unpacked from the jar (`default`, `misc`, `wine_fox`), plus `auth/`,
  `cache/` and `export/`. Both sides need the folder: the server keeps its models in
  `custom/` and syncs them to each player who joins (`/ysm sync` resyncs, `/ysm reload`
  rebuilds the cache, OP only), and a client model can be uploaded up to
  `MaxModelUploadMb=64`. `debug { * }` stays off for normal play.

  A model dropped into `custom/` is picked up by `/ysmclient load` without a restart;
  that is the command behind the log line `Local model load complete: registered=24,
  skipped=0, failed=0` (first launch, 2026-11-02). Five warnings name `lance` animations
  of the builtin `default` model as unreachable on 1.7.10; that content ships in the jar
  and is harmless.

  The model GUI is **Alt+Y**: `PlayerModelScreenKey` checks `KEY_LMENU` (56) or
  `KEY_RMENU` (184) itself, and Controls only lists the Y part, so Y alone does nothing.
  `general { DisclaimerShow=true }` puts a disclaimer screen in front of the GUI the
  first time. Alt+P opens the extra player render config, Z the animation roulette and L
  its lock; those three have no modifier. In that config screen, drag the green square to
  move the HUD preview, the blue square to scale it, right-drag to rotate, Alt+R to reset;
  the values land in `extra_player_render` in `ysmu.cfg`.

  Models come from
  [Elaina69/Yes-Steve-Model-Repo](https://github.com/Elaina69/Yes-Steve-Model-Repo)
  (state 2026-08-18: 906 `.ysm` files and 208 zips of the older folder format). The
  scanner walks `custom/` recursively, so the repo's franchise folders stay and each zip
  is unpacked to `<Franchise>/<zip name>/`. The full set is too much for the client:
  969 models need more than 12G at world load (it froze at 670/900 with 12G and went
  through with 18G). 117 of the `.ysm` are unreadable on 1.9 (`Failed to load OpenYSM
  binary model`), 23 were byte-identical copies, and 5 collided with a zip folder of the
  same name, where the `.ysm` wins.

  The kept set was 86 models (70 `.ysm`, 16 folder models), the ones starred in the model
  GUI. By 2026-11-19 the client's `custom/` had shrunk to 45 `.ysm` files (105 MB), and
  the server's `custom/` was mirrored from it that day; the server's older 271-file set is
  in its `backups/pre-sync-2026-11-19/ysmu-custom/`. Stars are stored in the player's NBT as
  `ysmu_StarModels`, a hex-encoded path under `config/ysmu/custom`, not in a config file.
  `/ysm reload` on the kept set takes seconds and 320-390 s on the full one, blocking the
  server while it runs. The index keeps only the entries a run re-recorded, so a start
  following a cached one rescans; at this size that is a few seconds.

## Balance edits (2026-11-03)

Applied to the client and server copies.

**123Technology reads `config/123technology.cfg` since 2.2.1.3.** Its mod id became
`123technology`, so Forge's suggested config file is the lowercase name and the edited
`123Technology.cfg` went unread from 2026-11-16: 2.2.1.3 wrote a fresh lowercase file with
the overpowered recipes on and a 1.5 multiplier. The three edits below were moved into
the lowercase file on 2026-11-19 (backup `123technology.cfg.bak-2026-11-19`), and the old
file is renamed `123Technology.cfg.legacy-unread` on the client. On a 123Technology
update, check which file its `getSuggestedConfigurationFile` resolves to.

| Mod | File | Change |
| --- | --- | --- |
| 123Technology | `123technology.cfg` | Overpowered integrated-factory recipes off, output multiplier 1.5 to 1.0, NHU egg-machine compat off. The pre-2.2.1.3 `123Technology.cfg` repeated each category under a pinyin and a Chinese name; the lowercase file has one copy. |
| GTNHRates | `gtnhrates.cfg` | Every multiplier halved from the mod defaults: ores 2.0, coal 8.0, energy 2.0, tools 4.0, bees, crops, pump, resin, IC2 crops and GT++ Radium-226 decay rate 2.0, sapling chance 1.0. `gtSimpleMinersEnergyDiscount` stays 1.0. |
| Omni Miner | `omniminer/omniminer_server.cfg` | Local `6.6-balanced.13` fork of EZMiner; its defaults are these settings. Ten tiers under `tiers { }`: Stone 4/8, Copper 4/16, Iron 5/24, Bronze 5/32, Steel 6/48, Obsidian 6/64, Ardite 7/96, Cobalt 7/128, Manyullyn 8/192, Manyullyn+ 8/256 (radius/blocks), capped by `bigRadius=8` and `blockLimit=1024`. Harvest level or GT quality picks the tier; a GT drill/jackhammer on ore, chainsaw/buzzsaw on wood or Vajra adds one, electric GT adds its voltage tier, capped at 10. `stopOnUnbreakable` and `fireBreakEvent` true, `smallRadius=1` (connected only). Main modes are Chain and Special. Chains follow a tool family: pickaxe, shovel, axe, shears, or hand (empty hand, 16 blocks of ground cover at radius 8); a mattock uses the shovel and axe lists, while scythes, hammers, excavators and lumber axes never chain. An axe fells one connected tree: `logBigRadius=4` (2..4) sideways, leaves walked but not broken, up to `logBlockLimit=1024` logs. Per-family `mod:name@damage` entries live under `tools { }` (all empty: the built-in lists are used); the OP server tab opens a NEI-style editor per family, and the `Add Block to Tool List` key adds the looked-at block or an NEI item (Shift removes). Only OPs, a cheats-enabled world or the server-owner list may edit them. Block Swap drops the old block and only touches player-placed blocks, 256 at radius 2. `addExhaustion=0.01`, `breakPerTick=128`. Features under `features { }`: Chain, Minesweeper, Crop Harvest, Sudoku, Planting and Block Swap on; Prospecting and Cached Chain off. Probe cooldowns 0.1 s, prospect probe 3600 s, under `general`. The client config `config/omniminer/omniminer.cfg` keeps the preview, `useHud=true`, `hudScale=75`, wave HUD animation and the full-inventory tool switch. `omniminer_server.cfg.bak-2026-11-18` keeps the test-time lists from before they were cleared. Old configs stay in `EZMiner_Server.cfg.bak-2026-11-17-fork` and `config/EZMiner/`; the server file sits at the instance root, not in `config/`. |
| GTMB | `gtmb-stargate-rules.cfg` | `enabled=true`: blueprint demolition cannot mine ores, cut/paste cannot move or overwrite ores, and decoration vouchers are off. |
| GTSWN | `gtswn/gtswn_network.cfg` | `UplinkLossEU=0.1`, so wireless power uploads lose 10 percent against the 15 percent downlink. |
| GTSWN | `gtswn/gtswn.cfg` | `deviceTeleportXPCost=0`, so device info terminal teleports are free like the Waystones. |
| GTSR | `gtsr/gtsr.cfg` | `singularityDestroyBlocks=true` is back at the default, on the client and the server. It was off while singularities were common; at the client's 168x168 chunks they are rare enough to leave their block eating alone, and the server is back at 48 (below), so they are commoner there. |
| GTSR | `gtsr/gtsr.cfg` | `singularitySpawnFrequency` is back at the default 48 on the server since 2026-12-12 (backup `gtsr.cfg.bak-2026-12-12`); it had been 168 [48], which made a Spacetime Singularity Altar average one per 168x168 chunks, about 3.5 times rarer. New chunks only; `shatteredSingularityMultiplier` still makes the Shattered dimension 8 times denser than that. The client still has 168. |

Left alone on purpose: Twist's Blood Hatch infinite drain, Waystones' free
teleports, and 123Technology's Alien Fishery (a late-game goal).
