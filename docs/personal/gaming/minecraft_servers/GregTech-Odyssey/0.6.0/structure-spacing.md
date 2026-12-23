# Structure Spacing

Dev 36 has about 81 active structure sets from 20-odd mods before disabling Maid
Spell's namespace. Without a spacing pass, common sets crowded biomes and overlapped
rare ones. Since 2026-12-20 Structurify 2.0.43 and YACL 3.6.6 are back with Dev 36
tables: overlap prevention, spacing tiers for common sets and a flatness check enabled
only on Luki's land structures.

Structurify was removed in the Dev 33 remake on 2026-11-20 and added back on
2026-12-20. The earlier Dev 27 page described the Integrated structure mods, which are
no longer installed.

## How It's Set Up

[tools/structures.py](../tools/structures.py) writes `config/structurify.json` from its
tables; nothing is set in the in-game screen. Structurify's screen didn't save on
2026-11-08, so the script is the source, and `overlay.json` carries the file to new
builds and copies it to the server.

```bash
python3 -I tools/structures.py sets <instance>        # every set: spread now -> after
python3 -I tools/structures.py structures <instance>  # every structure: step, terrain fit
python3 -I tools/structures.py write <instance>       # rewrite the config (game closed)
```

Structurify reads the config during startup. `/structurify dump` works from the server
console and writes `config/structurify_dump.json`, which shows the values the game
loaded. The keys it uses, read from its 2.0.43 serializers and source:

| Key | Where | Set to |
| --- | --- | --- |
| `prevent_structure_overlap` | `general` | `true` |
| `overlap_padding` | `general` | `1` chunk |
| `is_disabled` | a `structure_namespaces` entry | `true` for `touhou_little_maid_spell` |
| `is_disabled` | a `structures` entry | `true` for `dungeons_arise:small_blimp` (48-block ladder start shows as a solid pillar in Distant Horizons) |
| `exclude_from_overlap_prevention` | a `structures` entry | `true` for the small pieces and the stronghold |
| `override_global_flatness_check`, `enable_flatness_check` | a `structures` entry | both `true` for Luki's village and pillager outpost structures |
| `override_global_spacing_and_separation_modifier`, `spacing`, `separation` | a `structure_sets` entry | the new spread |

Not used: the global spacing modifier, biome checks and the global flatness check.

For a Structure Gel `grid_placement` set, Structurify 2.0.43 treats the JSON `offset`
as the separation and supports spacing overrides through its grid compat mixin.
`structures.py` reads the offset as separation for those sets, so their spacing scales
with the same tiers as random spread sets.

## Spacing

Spacing is the average distance in chunks between structures of one set, separation
the minimum. Rarity goes with spacing squared, so spacing x1.41 is 2x rarer and x1.73
is 3x. `SPREAD` sets a hand value, `RARITY` sets a multiplier by set id or namespace,
and `TIERS` covers every other unlisted set: under 30 chunks gets 6x rarer (x2.45),
30 to 39 gets 3x rarer (x1.73), and 40 and up stays.

| Group | Change | Examples (2026-12-20) |
| --- | --- | --- |
| Hand spread | own values | AE2 meteorites 32/8 to 78/20, Dungeon Crawl 32/12 to 78/29, Nether bastions held at vanilla's 27/4, End cities at Nullscape's 26/18 |
| Progression and rare sets | own spacing | YUNG's desert temples 30/20 and jungle temples 24/8 (they hold End Remastered's Old and Rogue eyes), YUNG's fortress and small dungeons and mineshafts, Dungeons Arise major at 60/50 for 31 structures |
| Sunken Spires ocean sets | own spacing | 10 sets from conduit ruins at 64/16 to ocean spires at 250/30, still checked for overlaps |
| Luki villages | mod default | `minecraft:villages` at 50/35 chunks for the five Luki village structures; it is the only village set, so it is not thinned further |
| Filler | 6x rarer | Dungeons Arise minor 35/25 to 86/61, Apotheosis towers 26 to 64, Deeper Darker 28/8 to 69/20, Dungeons Enhanced `dungeon_variant` grid 19/15 to 47/37, Incendium lesser 20/12 to 49/29 |
| Illager Invasion | thin one set | `illagerinvasion:sorcerer_hut` 18/14 to 44/34 (6x); `firecaller_hut`, `illager_fort`, `illusioner_tower` and `labyrinth` keep 42 to 48 spacing |
| Unlisted mid sets | 3x rarer | Ars Nouveau wilden den 36/10 to 62/17, Incendium greater 30/16 to 52/28, Youkai sets at 32/8 to 55/14 |

`KEEP` leaves small dungeons, Better Mineshafts, Better Fortresses and Ad Astra's
planets at their own spread. Kept sets in `KEEP` (except Better Fortresses) are also
listed in `exclude_from_overlap_prevention` with vanilla mineshafts, buried treasure,
ruined portals, Nether fossils and the stronghold, so a small piece can't cancel a rare
one and Eyes of Ender always resolve.

`structures.py write` writes 35 structure sets respaced, 34 structure
entries and 6 clean ground checks. The 34 entries are the 27 overlap-exempt
structures, the 6 clean ground structures and the disabled Small Blimp. The disabled
Touhou Little Maid Spell sets and the concentric stronghold ring set are left out of
the spacing overrides.

## Overlap

With overlap prevention on, the structure that generates second is dropped. A small
structure could otherwise cancel a rare one, so the pieces in `NO_OVERLAP` and
`NO_OVERLAP_SETS` are left out of the check. `/locate` reads the placement grid and
doesn't run the overlap check, so a structure it names can turn out to have been
dropped when you get there.

## Clean Ground

Structurify's flatness check cancels a structure when the terrain across its piece
samples varies more than its tolerance, or when too many sample columns aren't solid.
The default mode is `AUTO`: the allowed height difference is `sqrt(area) * 0.35`
clamped to 3 to 32 blocks. It is off globally and enabled only for Luki's five village
structures and `minecraft:pillager_outpost` through `CLEAN_GROUND`.

That list is deliberately small. A global check was tried on 2026-11-08 and removed
the same day: its non-solid test fails over water and air, which cancels ships,
airships, spires, swamp builds and ocean structures. Structurify also forces the check
off for water, swamp and underground structures by default. Luki's swamp hut stays
exempt here, and Sunken Spires' ocean sets use `OCEAN_FLOOR_WG` start heights with
terrain adaptation off, so they are not checked. The flatness check only skips
placements on ground that is too uneven; it does not add foundations to builds that
already carve or adapt terrain.

## Adding a Structure Mod

1. Add the mod to the client `mods/` folder and `overlay.json` (`mods`, or `removed`
   if it is switched off), then run `structures.py sets` and `structures.py structures`
   on the instance. Check its spread, structure sets, terrain fit and missing pool or
   loot references.
2. Decide its tier: bosses and progression at `RARITY` 1, villages and other rare sets
   at 1, filler at 6, and mid sets fall through `TIERS`. Add a hand `SPREAD` only when
   the tier gives a bad result. Put ocean or terrain decor whose own spacing is already
   sparse in `RARITY` by namespace rather than `KEEP`, so it still checks overlaps.
3. Add small pieces to `KEEP` so they aren't respaced and don't cancel large builds.
   A mod whose structures shouldn't generate at all goes in `DISABLED_NAMESPACES`
   (Structurify's `is_disabled` on its namespace); one structure in `DISABLED_STRUCTURES`
   (`is_disabled` on that structure entry).
4. Only add a structure to `CLEAN_GROUND` when it is a land structure with no terrain
   fit or with a terrain fit that still looks wrong on slopes. Never add ocean, swamp,
   underground, ship, airship or spire structures there. Prefer the structure's own
   terrain adaptation if it has one.
5. Run `structures.py write` on staging, restart, dump `/structurify dump` from the
   server console to confirm the loaded values, then test `/locate` and generate chunks
   nobody has visited before (`/tp @s 30000 200 30000`).
6. Copy the jar to main, run `structures.py write` on main and the client, commit the
   tables with the mod, and rebuild the server folder and archive.

## Things to Know

- Only chunks generated after a change are affected; explored worlds keep their
  structures, and one crossing the edge of explored land can come out cut.
- Some mods group many structures in one set. Dungeons Arise puts 31 structures in
  `dungeons_arise:major_structures`, so they share one spread.
- An Integrated reskin replaces its base mod's set file; the scan shows the Open Loader
  pack as the source, and that's the file the game uses.
- `structures.py` exits naming any table entry that's gone from the pack, after a mod
  is removed or renames a set.
- Structurify 2.0.43 logs duplicate salt warnings for some untouched sets during
  `/structurify dump`; they come from the mod files, not this config.
- Luki's Grand Capitals 1.1.3 and Luki's Strongholds v1.0 had pack issues handled in
  the `warpledge-gto` Open Loader datapack: the missing `revampedvillages:outpost/points`
  pool is supplied as an `empty_pool_element`, and the two unused
  `strongholds:stronghold_equipment*` loot tables are replaced with empty pools because
  their 1.20.3 inline format fails to parse on Forge 1.20.1.

## Staging Check (2026-12-20)

A throwaway server copy with the five structure jars (Luki's Grand Capitals 1.1.3,
Luki's Strongholds v1.0, Sunken Spires 1.0, Structurify 2.0.43, YACL 3.6.6) and 170
jars loaded 182 mods and reached `Done (13.887s)!` on a fresh world for seed
`-4538764873519285624`. `config/structurify_dump.json` showed the respaced sets, the
disabled Touhou namespace and `enable_flatness_check` on the six Luki structures.
`locate` found Luki's plains village, pillager outpost, swamp hut, a stronghold and
Sunken Spires' conduit ruins, sunken city and prismarine forge. The generated stronghold
portal room had 12 vanilla End Portal Frame blocks, which is what End Remastered needs.
With the datapack overrides, startup logged no Luki Strongholds loot table parse errors
and no `revampedvillages:outpost/points` pool warnings. A `dh pregen start
minecraft:overworld 0 0 48` run took 72.98 s against 84.56 s for the previous 166-jar
BWG-off server with the same seed; both ran while another host build kept the load
average between 12 and 51, so those absolute times are not comparable to the idle
47.8 s benchmark in [server.md](./server.md#pregeneration-speed-2026-12-20).

On 2026-12-20 Illager Invasion 8.0.7 was added in staging. `structures.py write`
reported 35 sets respaced, and `/locate` found the new `firecaller_hut`,
`labyrinth`, `illusioner_tower` and `illager_fort` in a new world; `sorcerer_hut` keeps
its 44/34 override. Dreamwoods biome tags for `illager_fort`, `illusioner_tower` and
`sorcerer_hut` are generated by `gregify.py` into `warpledge-gto`.

## Sources

- Structurify's [Modrinth page](https://modrinth.com/mod/structurify), 2.0.43 Forge
  1.20.1 jar and [GitHub source](https://github.com/Faboslav/structurify), read
  2026-12-20, for the serializers, flatness check, grid placement compat and natural
  spacing
- Spreads scanned from the installed jars by `structures.py` on 2026-12-20
- Luki's Grand Capitals [Modrinth page](https://modrinth.com/mod/lukis-grand-capitals),
  Luki's Strongholds [Modrinth page](https://modrinth.com/mod/lukis-strongholds) and
  Sunken Spires [Modrinth page](https://modrinth.com/mod/sunken-spires), read
  2026-12-20
