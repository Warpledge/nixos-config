# GTO 0.6.0

Client instance: `GregTech.Odyssey-0.6.0-dev36` (Prism Launcher, CurseForge import,
built 2026-12-20 from the release zip with `gto carry` from Dev 34)
Path: `~/.local/share/PrismLauncher/instances/GregTech.Odyssey-0.6.0-dev36/minecraft/`
World: `New Worldsdfsfgsg`, created on Dev 36 on 2026-12-20 without BWG, with
Dreamwoods: Grand Terrain and the first terrain pass; new chunks use the retuned
terrain. The Luki, Sunken Spires and Structurify update on 2026-12-20 affects only
chunks generated after it, so existing chunks keep their structures. The earlier
`New Worldsdfsdgs` also used the first terrain pass, and `New Worldfgdfhdfrfhg` was
created on Dev 34 with Biomes O' Plenty.
`GregTech.Odyssey-0.6.0-dev34` stays until Dev 36 has two good sessions; Dev 27's
instance is kept as
`GregTech.Odyssey-0.6.0-dev27-old`, and the laptop server has its own world
([server.md](./server.md)).

Minecraft 1.20.1, Forge 47.4.29. The dev36 manifest lists 140 CurseForge files
(Effortless Building is optional and left out), and the zip's overrides add 5 more jars
(GTOCore, Botania, ExtendedAE, DataSyncLib and gto-seal-runtime). With the Dev 34
overlay carried over, the instance has 223 enabled jars, with the 12 previously disabled
biome jars no longer in its mods folder (Biomes O'
Plenty, CorgiLib, Delightful, GlitchCore, MoreMoreLang, Oh The Biomes We've Gone, Oh
The Trees You'll Grow, Terralith, TerraBlender 3.0.1.10, TerraBlender 3.0.1.11,
YUNG's Better Caves and YUNG's Better Witch Huts).

0.6.0 is a development build. The dev27 release notes (read 2026-11-07) warn of
crashes, corrupted saves and progress blockers, and give no changelog. A world started on
0.6 is the only way to get the rule set in [difficulty-rules.md](./difficulty-rules.md),
which is why this world runs on a dev build instead of waiting for beta.

## Sub-Notes

- [java-and-launch.md](./java-and-launch.md): Java, Prism's JVM args and memory
- [difficulty-rules.md](./difficulty-rules.md): the Custom preset, every rule changed and why
- [mods.md](./mods.md): the jars added by hand
- [shaders.md](./shaders.md): the 1.20.1 Eclipse edit, Chroma Patch and the generated
  GT PBR pack
- [candidates.md](./candidates.md): the Cosmic Frontiers mods sorted by risk for trials
- [structure-spacing.md](./structure-spacing.md): Structurify's overlap prevention,
  spacing tiers and selective clean-ground checks, and how to fit a new structure mod in
- [quests.md](./quests.md): how far the quest book goes
- [internals/](./internals/index.md): what GTO's own jars, forks, mixins and rules
  change, and the checklist for a new mod
- [server.md](./server.md): the dedicated server on the laptop, built with `gto server`
- [updating.md](./updating.md): new builds, mod trials and debugging through a staging
  instance, with the test checklist
- [../tools/](../tools/): `gto.py` (backup, stage, carry, diff, check, map) and
  `overlay.json`, what you add on top of the pack; `gregify.py` and `libgate.py`, which
  write the recipe, ban and structure files; `structures.py`, which lists structure
  sets and writes Structurify's config; `quarkblocks/`, the Quark block jar;
  `pbrpack.py`, the GT PBR resource pack

## Sources

- [0.6 guide](https://gtodyssey.com/articles/en/c1f8b283-dbe1-433f-aaaf-ec023e90379f)
- [Rules guide](https://gtodyssey.com/articles/en/cdc6dab6-7923-5774-993d-1e7e9d02c305)
- `flame/manifest.json` in the instance, for the file count and loader
