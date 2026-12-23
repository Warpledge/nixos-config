# GTO 0.6.0 Updating, Trials and Debugging

Dev builds come out often and can corrupt saves, so nothing new reaches the real world
(main is `GregTech.Odyssey-0.6.0-dev37` since 2026-12-21, copied from Dev 36 with the
new jars; Dev 36 stays until Dev 37 has two good sessions, and the commands below
still show dev27's staging name, so swap in the current one) before it has passed in a
copy. The copy is a staging instance, and [tools/gto.py](../tools/gto.py) does the
copying, carrying and checking. Run it with the game closed:

```bash
alias gto='python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GregTech-Odyssey/tools/gto.py'
```

| Command | Does |
| --- | --- |
| `gto backup <inst>` | Copies the whole instance to `~/Documents/Minecraft_Servers/GTO-backups/<inst>-<date>/` |
| `gto stage <inst>` | Clones it, world included, to `<inst>-staging` (`--replace` backs up and redoes an old one). Prism must be closed |
| `gto carry <old> <new>` | Copies your jars, files and Java settings from [overlay.json](../tools/overlay.json) into a new build; `--saves` copies the worlds too |
| `gto diff <old> <new>` | Mods added, removed or updated (including a jar rebuilt under the same version, such as quarkblocks), your jars the pack now ships, and every config file that changed |
| `gto check <inst>` | Errors in `logs/latest.log` that the instance's baseline lacks, plus mixin, dependency and load failures and crash reports. Exits 1 on findings |
| `gto check <inst> --save-baseline` | Records this log's errors as normal for the instance |
| `gto map <inst>` | GTO's jars, forks and mixins by target, and the classes other mods patch too ([internals/](./internals/index.md)) |
| `gto map <inst> --mod <jar>` | Checks a candidate jar against them: ModLauncher services, missing or forked dependencies, mixins into code GTO owns or patches |
| `gto server <inst> --zip <server zip>` | Builds a dedicated server folder from the release's server zip, the instance's jars and your non-`clientOnly` jars; `--tar` packs it to move to the laptop ([server.md](./server.md)) |
| `gto datapack <inst>` | Installs the repo's recipe datapack, [datapack/warpledge-gto](../datapack/warpledge-gto/), as `config/openloader/data/warpledge-gto/`, replacing the old copy |

## Recipe overrides

dev27 has no KubeJS, so recipes are changed the way GTO changes its own: an Open Loader
datapack with a JSON at the same `data/<ns>/recipes/<id>.json` as the mod's recipe.
[tools/gregify.py](../tools/gregify.py) writes it from each mod's jar by swapping
ingredients for GT parts; [mods.md](./mods.md#recipe-overrides) lists what each mod
gets. After updating Tom's Simple Storage, Simply Swords or Illager Invasion, or after
editing a swap in `gregify.py`:

```bash
python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GregTech-Odyssey/tools/gregify.py ~/.local/share/PrismLauncher/instances/GregTech.Odyssey-0.6.0-dev27-staging/minecraft/mods
gto datapack GregTech.Odyssey-0.6.0-dev27-staging
```

It prints any recipe it no longer writes, so delete that file from the datapack. In
game, `/reload` picks up the change; check each changed recipe in EMI for an empty slot,
which means a tag GT doesn't register.

Every writing command takes `-n` to print what it would do. `<inst>` is a folder name
under Prism's `instances/` or a path.

## Integrated structures and Create

**dev27 only.** The Dev 33 remake dropped all of these mods, and the repo's `reliable/`
rules went with them (git history has them). The steps stay for bringing them back.

The Integrated mods, Create and Supplementaries come with generated files
([mods.md](./mods.md#integrated-structures-2026-11-12)): the quarkblocks jar, the
Reliable Remover/Recipes rules, the `warpledge-gto-integrated` pack, and a patched
`mods.toml` in three of the jars. After updating any of those mods, in this order:

```bash
python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GregTech-Odyssey/tools/quarkblocks/build.py ~/Downloads/Quark-4.0-462.jar ~/.local/share/PrismLauncher/instances/GregTech.Odyssey-0.6.0-dev27-staging/minecraft/mods
python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GregTech-Odyssey/tools/libgate.py ~/.local/share/PrismLauncher/instances/GregTech.Odyssey-0.6.0-dev27-staging/minecraft/mods
gto datapack GregTech.Odyssey-0.6.0-dev27-staging
```

`build.py` takes the Quark jar only to copy its blocks (Quark 4.0-462 from Modrinth; it
never goes in `mods/`). `libgate.py` takes about 10 minutes, mostly rewriting templates,
and stops if a `quark:` id is left anywhere. It keeps the result: while the Integrated
jars' contents, `quarkmap.py`, `nbt.py` and the quarkblocks block list are unchanged
(`datapack/warpledge-gto-integrated.stamp`), a rerun, on staging or main, reuses the
templates and takes seconds. A change to how `libgate.py` itself rewrites them needs its
`UNQUARK_VERSION` bumped. A fresh download of IDAS, Integrated Dungeons Arise, Seven
Seas or Integrated Cataclysm won't load until `libgate.py` has patched it. Changes to
the pack reach only new chunks, so test in a new world.

All three clear gtocore's resource cache (`gtocore/cache` and `gtocore/hash` in the
instance), so close the game first. The cache keys on jar names and never notices a jar
rebuilt under the same name: on 2026-11-13 staging ran a quarkblocks jar whose items,
models, recipes, loot and tags it couldn't see, and showed missing textures. If a
quarkblocks change doesn't show up in game, check that `gtocore/cache` is newer than the
jar.

## Patched jars

[tools/mixinpatch.py](../tools/mixinpatch.py) removes mixins that break against the
pack from Maid Storage Manager and Youkai's Homecoming, and one search target from the
pack's own Just Enough Characters ([mods.md](./mods.md)). A fresh download of either mod
crashes or breaks JEI, and every new pack build brings JECh's key bind search bug
back, until it has run:

```bash
python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GregTech-Odyssey/tools/mixinpatch.py ~/.local/share/PrismLauncher/instances/GregTech.Odyssey-0.6.0-dev27-staging/minecraft/mods
```

[tools/classpatch.py](../tools/classpatch.py) compiles replacement classes from
`tools/classpatch/<mod>/` against the instance's Forge, FML, SRG Minecraft and Guava
jars (from Prism's libraries, so launch the instance once first), swaps them into the
jar, and applies small `RAW_PATCHES` jar-entry edits. It patches Alex's Mobs Continued's
brewing, without which EMI's reload fails
([mods.md](./mods.md#alexs-mobs-continued-2026-11-12)), Maidsoul Kitchen's login warning
([mods.md](./mods.md#maid-addons-and-youkais-homecoming-2026-11-12)), Maid Storage
Manager 1.15.6's Botania generator integration, whose six generators reference Botania
recipe classes removed in 500.2611.7
([mods.md](./mods.md#dev-34-overlay-carry-2026-12-17)), Distant Horizons 3.4.1's
chunk update cache leak
([mods.md](./mods.md#dev-36-structure-and-exploration-mods-2026-12-20)), Maid Storage
Manager Extension 1.4.5's render-thread terrain-cache save
([mods.md](./mods.md#dev-36-structure-and-exploration-mods-2026-12-20)), FastEvents
1.20-26.10.1's listener cache, which could crash a start ([mods.md](./mods.md)), and
Supplemental Patches 1.0.2's duplicate `midCoord` insertion and `vec3(1.0)` default
([shaders.md](./shaders.md#supplemental-patches-102)). A fresh download or pack build
needs it:

```bash
python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GregTech-Odyssey/tools/classpatch.py ~/.local/share/PrismLauncher/instances/GregTech.Odyssey-0.6.0-dev27-staging/minecraft/mods
```

Its jar names are exact versions, since each replacement is a copy of that version's
class. Before updating a patched mod, decompile the new jar's class (`nix run
nixpkgs#cfr -- <class> --outputdir <dir>`), carry its changes into the source, then
bump the jar name in `PATCHES`. It uses `javac` from `PATH`, or else `nix shell
nixpkgs#jdk21`.

## The baseline

A normal dev27 session logs about 140 ERROR lines (EventBus transformer noise, Curios
slot warnings, Distant Horizons' hanging entities), so a raw grep shows nothing useful.
`check` reduces each ERROR and FATAL line to a signature, with numbers, coordinates and
hex stripped, and reports only signatures the baseline lacks. Save a baseline after a
session you're happy with; it lives in the instance as `gto-baseline.txt`, so `stage`
copies it. `--against <inst>` compares with another instance's baseline, such as the old
build's after an update.

## Test checklist

After each launch of a new build or trial:

1. Create a new world for the test (every trial gets its own), or load the copied one
   for a new build.
2. Open the quest book and EMI.
3. Open a running GT multiblock and the AE2 terminal.
4. Fly into unexplored chunks for a minute (worldgen and Distant Horizons).
5. Save and quit, relaunch, and load the world again.
6. Quit and run `gto check`.

A fresh world matters most for worldgen mods, since chunks that already exist never get
their features. A new world's first launch logs `Configuration file ... is not correct.
Correcting` for each server config Forge fills in; that's normal.

## A new dev build

1. `gto backup GregTech.Odyssey-0.6.0-dev27` (use the current main instance's name).
2. Import the new zip into Prism as a new instance. Never unzip it over the old one.
3. Close Prism, then `gto carry <main> <new> --saves`. Where the pack's copy of a
   carried file differs, carry keeps it as `<file>.pack-new`, so a new build's new
   options in `gtocore-rules.txt` can be read before deleting it. The carry list also
   includes the YSM custom models and the shader/Oculus settings.
4. `gto diff <main> <new>` and read it. `!` lines are your jars that the pack now ships.
   Take them out of `overlay.json` and [mods.md](./mods.md). If gtceu or gtocore
   changed, rerun `pbrpack.py --replace` on the new instance's `mods/`
   ([shaders.md](./shaders.md#the-pbr-packs)).
5. Launch the new instance, run the checklist, then `gto check <new> --against <main>`.
6. If it's clean, the new instance becomes main: `gto check <new> --save-baseline`, and
   update the instance name in this note and [index.md](./index.md). The world's rules
   stay locked in it, so check View Rules once.
7. Keep the old instance until you've had two good sessions on the new one.

## A mod trial

One mod at a time, or a small batch from one section of
[candidates.md](./candidates.md):

1. Check the jars offline with `gto map <main> --mod <jar>` and
   [internals/new-mod-checklist.md](./internals/new-mod-checklist.md).
2. `gto stage <main>` (`--replace` if an old staging copy is there).
3. Add the jars and the libraries they need to the staging instance's `mods/`.
4. Launch it, run the checklist and `gto check`.
5. If it passes, add the same jars to main, add an entry to `overlay.json` (jar, modId,
   name, source URL, date added), and note it in [mods.md](./mods.md). After main's next
   clean session, save the baseline again.
6. If it fails, nothing in main changed: delete the jars from staging, or the whole
   staging copy.

## Debugging

Debug in staging, not main. Copy the failing state first with `gto stage --replace`.

- `gto check` names new errors. Search each signature's logger and mod name, and read
  `crash-reports/` for a crash.
- Disable a jar in Prism's mod list (it renames it to `.jar.disabled`) to split the
  suspects in half, then relaunch and check again.
- To test against a clean pack, make a staging copy of a freshly imported build without
  `carry`. If the problem stays, it's the pack's; report it upstream with the log.

## Backups inside the pack

The pack ships Advanced Backups, which keeps differential and incremental sets in the
instance's `minecraft/backups/<world>/`. To restore one, run `restore-script.sh` in
`backups/` (it needs Java on `PATH` and may need `chmod +x`). These live inside the
instance, so `gto backup` is the copy that survives a broken instance.

The 0.5.6-to-0.6 migration bug, GregTech-Odyssey#2013, is fixed, but no world here was
migrated: every 0.6 world here started on 0.6.
