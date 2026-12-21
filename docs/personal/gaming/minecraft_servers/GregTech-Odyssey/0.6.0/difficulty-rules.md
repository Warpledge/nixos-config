# GTO 0.6.0 Difficulty Rules

Goal: GTNH-style recipe, processing and logistics difficulty on a Normal base, without
the grind and failure penalties. Weather and terrain explosions, terrain damage, active
transformer explosions and tool damage RNG are off; low-energy progress loss and
shutdown stay false. The rules cannot turn off GTCEu's hardcoded overvoltage and dry
boiler explosions or GTO's own Fission Reactor and Stellar Forge explosion overrides.
A 2026-12-17 attempt to classpatch GTCEu was reverted after it broke client login with
`Unexpected custom data from client`
([mods.md](./mods.md#dev-34-overlay-carry-2026-12-17)).

## How rules work

Rules live in `config/gtocore-rules.txt`. Dev 34 has 105 rules. Its generated file shows
key lines only for the three `[可调]` (adjustable) rules, which can change outside
Custom: `resources.ancient_steam_ruins`, `machines.jumbo_furnace_firebricks` and
`research.no_space_challenge`. Under `preset = custom`, every rule can be set there, and
any rule not set takes the **Normal** value. The preset and changed rules are written
into a world when it is created and locked there; editing the file later changes new
worlds only. A rule change needs a game restart; the world creation screen's Save Rules
and Quit button does that. A 0.5.6 world migrated to 0.6 keeps Normal for good; in 0.5.6
difficulty was `gamePlay.difficulty` in `config/gtocore.yaml`.

Both Dev 34 instances took this file on 2026-12-17. Existing worlds keep their locked
rules, including staging's `New Worldfgdhd`, created on 2026-12-17 under Normal. Create
a new world to get this set. At world creation the GTO difficulty selector shows Custom,
and View Rules or Edit Rules shows these values beside the Normal and Expert values. Every rule with its preset values is in
[internals/rules.md](./internals/rules.md).

## Recipe and processing difficulty

These nine rules take the Expert value where Normal differs.

| Rule | Name | Custom | Normal | Expert |
| --- | --- | --- | --- | --- |
| `recipes.tier` | Recipe Difficulty | expert | normal | expert |
| `recipes.mod_integration` | Mod Recipe Difficulty | expert | normal | expert |
| `recipes.ore_processing` | Ore Processing Difficulty | expert | normal | expert |
| `resources.fluid` | Fluid Resource Difficulty | expert | normal | expert |
| `machines.jumbo_furnace_firebricks` | Firebrick Jumbo Furnace | true | false | true |
| `gtm.harder_rods` | Harder Rods | true | false | true |
| `gtm.harder_bricks` | Harder Bricks | true | false | true |
| `gtm.hard_multiblock_controllers` | Hard Multiblock Controller Recipes | true | false | true |
| `gtm.ordered_assembly_line_fluids` | Ordered Assembly Line Fluids | true | false | true |

## Failure handling

| Rule | Name | Custom | Normal | Expert |
| --- | --- | --- | --- | --- |
| `gtm.explosion_damages_terrain` | Explosions Damage Terrain | false | true | true |
| `gtm.weather_explosions` | Weather and Terrain Explosions | false | false | true |
| `gtm.harmless_active_transformers` | Harmless Active Transformers | true | false | false |
| `gtm.electric_tool_damage_chance` | Electric Tool Damage Chance (%) | 0 | 20 | 40 |
| `gtm.recipe_progress_low_energy` | Reset Progress on Low Energy | false | false | true |
| `machines.power_loss_shutdown` | Shut Down on Power Loss | false | false | true |

The safety rows pin Normal's values. GTO comments out the three that equal
Normal when it rewrites the file, so the world creation screen shows 12 changes from
Normal.

## Left at Normal

These stay at Normal because Expert only adds time, resource grind or failure
punishment:

- Power and steam: Expert lowers boiler, solar, tank and generator output, raises array
  loss, fuel generator cost, bio stimulation time, turbine damage and wireless loss.
- Duration and upkeep: Expert slows steam machines, scans, repeated scans, energy data
  warmup and space elevator work, and raises Space Elevator computation demand.
- Resource and utility grind: loot, rubber tree chance, bedrock ore distance, quest
  subsidy, virtual coin cost, Ultimine limit, ME hatch energy, muffler amplifiers, Time
  Twister energy, fluid pipe throughput (Normal 2), circuit assembly line amount
  (Normal 3), field generators (16) and fuel cell membrane efficiency.
- Chores and mechanics: maintenance wear stays 2 rather than 3, auto maintenance limits
  stay Normal, muffler mechanics stay Normal, `gtm.dual_chamber_mode` stays 1, the tech
  tree stays Normal, and electric tool energy stays 200%.
- Fuel waste stays off: `gtm.generate_energy_no_match` is false at Normal, so generators
  do not burn fuel when their buffer is full.

Of Dev 34's three new rules, `machines.jumbo_furnace_firebricks` is set true above,
while `resources.ancient_steam_ruins` stays false and `me.capacity_limit` stays true,
matching Normal. The existing `research.no_space_challenge` also stays false.

## Vanilla game rules

The `warpledge-gto` datapack's `#minecraft:load` function sets three vanilla gamerules
on every world load: `keepInventory true`, `mobGriefing false` and `doFireTick false`.
The function is
`datapack/warpledge-gto/data/warpledge/functions/world_rules.mcfunction`; change it
there and run `gto datapack <instance>` to reinstall. Because it runs every load,
changing these rules in-game does not survive a restart.

## World locks

Rules lock when a world is created and cannot be changed later. The earlier 2026-11-08
Custom file on dev27 was replaced by Normal during the dev33 rebuild.

## Sources

- `config/gtocore-rules.txt` and `com.gtocore.config.GTORules` in
  `gtocore-forge-1.20.1-26.12.2.jar`, Dev 34 instance, read 2026-12-17
- GTOCore-Main `0.6.0` `docs/world-rules.md`, `BaseNodes.java` and `GTOConfig.java`,
  read 2026-12-17
- [GTO difficulty guide](https://gtodyssey.com/articles/en/cdc6dab6-7923-5774-993d-1e7e9d02c305?locale=en),
  dated 2026-11-05, read 2026-12-17
