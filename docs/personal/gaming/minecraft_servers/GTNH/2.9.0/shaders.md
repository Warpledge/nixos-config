# GTNH 2.9.0 Shaders

Three packs are installed: [Eclipse with ChromaPatch](#eclipse-with-chromapatch),
[NeonTech](#neontech), and Unbound GTNH from ChromaPatch 1.2.0's Unbound patch. Unbound
GTNH is selected since 2026-12-19 and worked in game, with Euphoria Patcher 1.11.7 and
`ComplementaryUnbound_r5.10.1.zip` generating `Unbound GTNH [OBS07-Chroma Patch].zip`.

Eclipse is the pick (2026-12-10). With `GTNH Materials.zip` under both at the same spots,
Complementary r5.10.1 + Euphoria 1.11.6 fell well short. It had no Photonics path
(ChromaPatch 1.1.0 patched only Eclipse and Photon; 1.2.0 adds Unbound GTNH), so its SSR
and world-space reflections smeared on modded blocks, and it showed the same CTM POM
seams Eclipse had before edit 8. Porting Photonics reflections into it was judged not
worth the work.

## Eclipse with ChromaPatch

KuramA's and OBS07's setup, from KuramA's install post dated 2026-11-05: an edit of the
Eclipse shader with coloured lighting, plus LabPBR packs for GTNH's neon blocks. The edit
can't be redistributed, so the ChromaPatch mod builds it locally from the Eclipse zip.

### Versions

Installed 2026-11-06; ChromaPatch 1.2.0 replaced 1.1.0 on 2026-12-19 (1.1.0 replaced 1.0.3
on 2026-11-30), with Eclipse still pinned to `e89e6c6` (1.0.3 had replaced 1.0.2 and
`3c18afc` on 2026-11-15). It needs GTNH 2.9.0 or newer on Java 25 or newer; the 2.9.3 Omni
instance runs Java 25.0.5.1, Angelica 2.2.56 and Photonics NH 0.2.1. Euphoria Patcher
1.11.7 is installed alongside for Unbound GTNH, with Complementary Unbound 5.10.1's zip
in `shaderpacks/`; ChromaPatch wrote `Unbound GTNH [OBS07-Chroma Patch].zip` on 2026-12-19
and it worked in game, with the plain Complementary presets and the Low, Medium, High
and Ultra `+ Photonics` presets (SSR + Raytraced reflections by default, Basic lighting).

| Part | Version | File |
| --- | --- | --- |
| ChromaPatch | 1.2.0 | `mods/chromapatch-1.2.0-forge1710-1.7.10.jar` |
| Eclipse source | `e89e6c6` (2026-10-16) | `shaderpacks/Eclipse-Shader-e89e6c6.zip` |
| Patched pack | Eclipse GTNH patch 1.2.0 (rebuilt 2026-12-19) | `shaderpacks/Eclipse-Shader KuraEdit [OBS07-Chroma Patch].zip` |
| KuramA's config | 2026-11-05 | the patched pack's name plus `.txt` |

Avoid ChromaPatch 1.0.1 on GTNH: its changelog says most lamps gave no light until 1.0.2.

Eclipse is pinned to the commit ChromaPatch's patch profile names as its base (`base=` in
`data-forge1710/chromapatch/eclipse_gtnh.chroma` since 1.0.3, which gave the 1.7.10 jar its
own GTNH patch). 1.0.3 turned the OBS07 fog, godrays, dust and lamp beams off by default,
raised the moonlight and lowered the fog; 1.1.0 keeps the same base and adds the Color LUT,
softer night fog, stronger lamp glow and Sharp Bloom, gives Ultimate the 1.0.2 atmosphere
back and removes the Atmosphere preset. 1.2.0 keeps `base=Eclipse Unstable e89e6c6`, adds
Performance Mode (Off, Safe or Full), makes AgX Punchy the default tone map, matches held
light to placed torches with Photonics, lets Carpenter's slopes, gates, doors and other
partial shapes let light through, stops glowing Manglass covers lighting themselves
white, makes Malisis forcefields see-through, colours Nether portals, and turns
Translucents in Reflections on in every preset; it also adds Photon
patch 1.2.0 and Unbound GTNH support. Warpledge Edit's settings pin the 1.0.2 values (see
[Settings](#settings)). The `gtnh-mod-updates` skill reports new commits to
Eclipse and to the Kura packs against the pins in
[mod-sources.json](./mod-sources.json); change a `pin` when you move to that commit.

### Install

Close the game first: it rewrites `options.txt` on exit.

1. Download the Forge 1.7.10 jar from
   <https://github.com/Summxx/ChromaPatch/releases> into `mods/`. Check it against the
   release's `SHA256SUMS`. It accepts any remote version, so a server without it still lets
   you join.
2. Download Eclipse into `shaderpacks/` without unzipping it. The pinned commit is
   <https://github.com/Merlin1809/Eclipse-Shader/archive/e89e6c6eda248ae946480bd131db1b2a0a0f5c9e.zip>.
3. Copy these from <https://github.com/KuramA-777/GTNH-2.9.X-Shader-Edits-and-PBR-Packs>,
   which has no releases, so take them from `main`:
   - `KuraNeonGTNH`, `KuraReflectionsGTNH`, `KuraBetterCoilsGTNH` and `KuraNeonExtrasGTNH`
     zips into `resourcepacks/`, still zipped
   - `Eclipse-Shader KuraEdit [OBS07-Chroma Patch].zip.txt` into `shaderpacks/`, keeping
     that exact name, so the pack finds its settings
4. Build the patched pack by starting the game, or without it, as below. Either way it
   reports the match count, and a failed patch writes a `.log` listing the failed parts.

   ```bash
   java -cp mods/chromapatch-1.2.0-forge1710-1.7.10.jar obs07.chroma.Patcher
   ```

5. Select the patched pack under Video Settings, Shader Packs. The same setting is
   `shaderPack=` in `config/shaders.properties`.
6. Enable the packs, with this order from the top of the in-game list:
   `KuraNeonGTNH`, `KuraReflectionsGTNH`, `KuraBetterCoilsGTNH`, `KuraNeonExtrasGTNH`,
   `Neon.Horizons.v1.2`, `ModernHDFont`, `Shadow.UI.v5.47`, `GTNH-Faithful-x32`.
   `resourcePacks:` in `options.txt` holds the same list bottom first.

The first launch shows a ChromaPatch welcome page with the patch result, and asks whether
to allow its version check (`updates=ask|on|off` in `config/chromapatch.properties`). The
mod never downloads code.

### Warpledge Edit

Since 2026-11-07 there are two copies of the patched pack in `shaderpacks/`:

- `Eclipse-Shader KuraEdit [OBS07-Chroma Patch].zip` is ChromaPatch's output with
  KuramA's settings file, downloaded fresh from the pinned commit and unedited. It's the
  reference; don't change settings on it.
- `Eclipse-Shader Warpledge Edit.zip` is the one in use: the same pack with the edits
  below and its own settings.

GregTech Odyssey runs the same edits on ChromaPatch's 1.20.1 build
([its shaders.md](../../GregTech-Odyssey/0.6.0/shaders.md)).

#### The edits

Eclipse is "All rights reserved", so the repo keeps no copy or diff of its files, only
[eclipse-warpledge-edit/build.py](./eclipse-warpledge-edit/build.py), which finds each
spot by a short anchor and adds the lines below. The full diffs are local, in
`.minecraft/eclipse-tuning/`.

1. **False lights in the distance** (`dimensions/all_solid.fsh`; confirmed in game on
   2026-11-07 with Mipmap Levels at 4). labPBR glow maps mark "no glow" with alpha 255,
   and the Kura packs also use 0. Mipmaps average those with glowing texels, and Eclipse
   reads anything under 254.5/255 as glow, so distant walls and edges lit up as strip
   lights that don't exist, flickered as the averaging shifted, and showed up again as
   shimmering, jagged reflections. The edit samples the glow map again at full size
   (`textureLod(specular, ..., 0.0)`) and only lets a texel glow where both agree, as
   Complementary's `customEmission.glsl` does. Official Eclipse (`3c18afc` and `e89e6c6`)
   has the same bug, so KuraEdit shows it too.
2. **Distant Horizons shimmer** (`dimensions/composite6.fsh`; not tested on its own). On
   LOD pixels the anti-aliasing keeps 90% of the last frame, skips Eclipse's
   `difference / history` boost (which drops history on dark, high-contrast detail) and
   keeps the full 3x3 colour range, much as Complementary's TAA treats LODs.
3. **Mod Support menu** (`shaders.properties`). ChromaPatch adds an `[Atmosphere]` row to
   the main shader menu; the edit drops the blank row under it so Misc Settings and Mod
   Support fit. Whether that row was really cut off is unconfirmed.
4. **GTCEu bordered lamps** (`block.properties`; since 2026-11-15, for GTO). ChromaPatch's
   1.20.1 list gives only the borderless GTCEu lamps their colour; the edit adds each
   `gtceu:<colour>_lamp` beside its borderless one. GTNH ignores those ids.
5. **Glowing beehives** (`block.properties`; since 2026-11-17). Forestry 4.11.40 gives
   `Forestry:beehives` vanilla light 12 in code (`BlockBeehives`), so Eclipse lit them
   like lamps; their Neon Horizons maps have no glow. The edit adds them to `block.1`,
   which ChromaPatch uses for Ztones Lave as a solid block without light. If the ground
   around a hive still lights up, that's 1.0.3's `OBS07_VANILLA_LIGHT_FALLBACK`
   (Atmosphere page), which brings back vanilla light the shader's own lighting misses.
6. **Rough reflection spread** (`lib/settings.glsl`, `lib/specular.glsl`,
   `shaders.properties`, `lang/en_us.lang`; since 2026-12-10, not yet tuned in game).
   With Rough reflections off, every surface reflects along the exact mirror direction,
   so stone bricks and frame boxes look like glass. With it on, each pixel traces a
   direction picked from the material's full roughness, and on the speculars' middling
   stone and steel values the denoised result averages to a flat colour plus the sun
   highlight. The new `ROUGH_REFLECTION_SPREAD` slider (Materials / Resource Pack Support
   → Specular Reflections, under Denoised rough reflections, 10 to 100%, default 100 =
   stock) scales the roughness used for the
   reflection direction and the SSR blur. The sun highlight, Fresnel, the visibility
   threshold and the denoiser keep the full value.
7. **Rough reflection denoiser** (`dimensions/composite2.fsh` plus the same four files;
   since 2026-12-10, not yet tuned in game). Rough reflections trace one random ray per
   pixel, so without Denoised rough reflections they show as static that TAA can't
   clear. Eclipse's denoiser keeps 97.5% of the last frame, so it only cleans up when
   you stand still, and on 2026-12-10 it dimmed Photonics reflections on stone compared
   with the denoiser off at the same spread (cause not found). `REFLECTION_DENOISER`
   (1 = Warpledge, default; 0 = Eclipse) swaps in a 12-sample disk blur of the
   reflection buffer weighted by depth and normal, with a radius from
   `REFLECTION_DENOISE_RADIUS` (px at full roughness, scaled by the spread roughness),
   then mixes in `REFLECTION_DENOISE_HISTORY`% of the reprojected last frame, clipped
   to the blur's mean ± 1.5 standard deviations. Both sliders sit under the spread
   slider; the options only act with Denoised rough reflections on.
8. **POM seams through CTM blocks** (`dimensions/all_solid.fsh`; since 2026-12-10,
   seams confirmed gone in game that day). POM in every shader takes its texture box from
   `mc_midTexCoord`, the centre of the quad being drawn, and wraps the ray inside it.
   MyCTMLib draws each CTM face as four quarter quads, so the ray wrapped inside each
   8 px quarter and drew a line across and down the middle of the block, at half depth.
   Slabs and stairs do the same with half quads. The edit measures each quad's size and
   place on the block face from screen derivatives and, for axis-aligned half and
   quarter parts, traces POM over a box the size of the whole face. A CTM quarter then
   reads the rest of its 16 px cell and MyCTMLib's padding instead of wrapping. Other
   quads keep Eclipse's box. The pack before this edit is
   `eclipse-tuning/Eclipse-Shader Warpledge Edit.zip.bak-2026-12-10-pre-edit8`.
9. **Metal Base Color past 0.4** (`lib/settings.glsl`; since 2026-12-10). labPBR metals
   have no diffuse, and Eclipse multiplies their reflectance by the albedo, so the GT
   casings in `GTNH Materials.zip` read near black. ChromaPatch's `OBS07_METAL_DIFFUSE`
   (Chroma Settings → Neeyo → Metal Base Color) keeps part of the lit colour but stopped
   at 0.4; the edit adds 0.5 to 0.8. 0.8 matched the casings' own texture in game.
10. **Dark patches on water with Photonics** (`lib/specular.glsl`; since 2026-12-10,
    confirmed gone in game that day). With Photonics NH 0.1.0 on, some water faces come
    out of chunk building with sky light 0, while Photonics off does not do this.
    Wherever a water reflection misses (past the screen for SSR, or a world-space ray
    that hits nothing), Eclipse falls back to the sky reflection, scaled by that sky
    light. Those blocks then showed as dark, reflectionless squares, and as thin strips
    at a distance. They were worst on lakes and oceans and moved on every shader reload
    or block update. The edit raises water's sky reflection to the player's own sky
    light (`eyeBrightnessSmooth`), so water in caves stays dark. Ruled out on the way:
    Photonics GI, the alpha mode, the voxel cache, its voxel and shadow passes, the
    water's block ID, stacked faces, NaNs and the LPV.

Tried and dropped on 2026-11-07: steadier anti-aliasing on distant real chunks (no
change; the false lights were the cause), and Mipmap Levels 0 (only a test).

#### Rebuilding it

ChromaPatch never rebuilds Warpledge Edit, so after a ChromaPatch or Eclipse update:

1. Close the game and launch it once so ChromaPatch rebuilds KuraEdit, then close it again.
2. Move the old `Eclipse-Shader Warpledge Edit.zip` out of `shaderpacks/`, keeping its
   `.txt`.
3. From `.minecraft`, run the script on the KuraEdit pack:

   ```bash
   python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GTNH/2.9.0/eclipse-warpledge-edit/build.py "shaderpacks/Eclipse-Shader KuraEdit [OBS07-Chroma Patch].zip"
   ```

   It stops without writing anything if an anchor no longer matches, which means Eclipse
   changed there and the edit needs redoing by hand from the description above.
4. If the `.txt` is lost, copy
   [eclipse-warpledge-edit/settings.txt](./eclipse-warpledge-edit/settings.txt) to
   `shaderpacks/` as `Eclipse-Shader Warpledge Edit.zip.txt`.

On 2026-11-07 the script's output from KuraEdit matched the hand-edited pack file for
file. On 2026-11-15 all three anchors still matched ChromaPatch 1.0.3 on `e89e6c6`; the
1.0.2 build is in `backups/replaced-mods/2026-11-15/`. On 2026-11-17 the beehive edit's
anchor matched too, and the other three files came out identical to the 2026-11-15 build.
On 2026-11-30 the three shader and block anchors matched ChromaPatch 1.1.0 on the same
`e89e6c6`; the Atmosphere row is gone, so the menu-row edit skips it. The old zip is in
`.minecraft/eclipse-tuning/Eclipse-Shader Warpledge Edit.zip.bak-2026-11-30`.
On 2026-12-19 ChromaPatch 1.2.0 duplicated the TAA clamp in `composite6.fsh` and the GGX
sample and environment-reflection calls in `specular.glsl`; edits 2 and 6 now apply to
every branch, and `build.py` reproduced the tested Warpledge Edit zip byte for byte. The
old zip is in `.minecraft/eclipse-tuning/` as `.bak-2026-12-19-pre-chroma1.2.0`.

#### Settings

[eclipse-warpledge-edit/settings.txt](./eclipse-warpledge-edit/settings.txt) is the copy
from 2026-11-10 15:50. Most values follow KuraEdit where they help GTNH (emission mode,
curve, coloured light saturation, minimum light, sharpening off); clouds, fog, water and
weather stay on Eclipse's defaults. Dated copies, KuramA's file as it was used before and
the local diffs are in `.minecraft/eclipse-tuning/`.

The file only keeps values that differ from the pack's defaults, so a ChromaPatch update
that changes a default changes the look. On 2026-11-15 the file gained 1.0.2's values for
the options 1.0.3 changed: `OBS07_LIGHT_FOG` 1.0, `OBS07_LIGHT_FOG_DAY` 0.1,
`OBS07_FOG_DRIFT` on, `OBS07_GODRAYS` 0.6, `OBS07_DUST` 1.0, `OBS07_LAMP_BEAM` 5.0,
`TOD_Fog_mult` 1.0 and `moon_illuminance` 600. `LPV_SIZE` was already set to 8.
ChromaPatch 1.2.0 changed four defaults without a matching `.zip.txt` value: `TONEMAP` is
ToneMap_AgX_Punchy (was AgX minimal merlin), `TRANSLUCENT_IN_REFLECTIONS` is on in every
preset, `OBS07_HANDHELD_STRENGTH` 0.4, and `OBS07_PERF_MODE` 0 (Off); Warpledge Edit
worked in game with them on 2026-12-19.

#### KuramA's settings file

KuramA recommends the `KuraBalanced` profile for FPS and compatibility in GTNH. Their
config file matches it, checked against the patched `shaders.properties` on 2026-11-06,
with two exceptions:

- The file leaves out `indirect_effect`, so it falls back to `SSAO_FILTERED` where the
  profile sets `VANILLA_AO`. This instance's copy leaves it that way.
- The file adds `LPV_NOSHADOW_HACK=true`, which the profile doesn't set.

The profile leaves the OBS07 fog, dust and lamp beam effects off; they're on the Atmosphere
page of the shader options.

### Resource pack choices

KuramA's load order lists Modernity-GTNH under their packs. This instance keeps its
Faithful x32 base instead, so:

- `KuraBetterCoilsGTNH` is a Modernity edit and replaces the GregTech coil textures, in
  Modernity's style, on top of Faithful.
- `KuraNeonExtrasGTNH` swaps Chisel terracotta and Valentine textures rather than adding
  maps. KuramA's README says to install "3-4 zip files" without naming the optional one.
- `Neon.Horizons.v1.2` stays below the Kura packs because it covers far more blocks.
  `KuraNeonGTNH` replaces 837 of its 871 files where they overlap. KuramA's README
  doesn't name this combination, so try removing it if a block looks wrong. Without it,
  Ztones Lave stops reflecting: only Neon Horizons has `_s` maps for most variants,
  `KuraReflectionsGTNH` only for (8) and (12) (off 2026-11-06 to 2026-11-17).
- `Neon.Horizons.v1.2.zip` is authored for Complementary; the `- Eclipse-Photon` copy is
  tuned for Eclipse and Photon. `GTNH Addon Speculars - Complementary.zip` and
  `GTNH CTM Speculars - Complementary.zip` are the Eclipse coverage with Complementary
  values; the `- Eclipse` specular packs are for Eclipse. Generate the Complementary
  packs with `eclipse-tuning/generate_addon_speculars_complementary.py` and
  `generate_ctm_speculars_complementary.py`.
- `POM Bricks and Steel Casings v1 (rebuilt).zip` (2026-12-08) restores the deleted v1
  normal maps for bricks and steel casings; v5 was bricks only. The MyCTMLib 1.5.1
  PBR/CTM fix is the retry; the generator is `eclipse-tuning/regen_pom_v1.py`.
- `POM Extras v1.zip` (2026-12-09) adds 44 vanilla, 110 GT casing, 3,197 Chisel and
  531 Ztones normal maps, plus 396 MyCTMLib CTM sheets; enable it above the v1 pack.
  The generator is `eclipse-tuning/regen_pom_extras.py`. MyCTMLib lays a compact sheet
  out in padded 2x2 cells (8 px around each 16 px unit, so 32x32 becomes 64x64), and
  the CTM map is written as `<sheet>_ctm_n.png` in that same padded layout. A map cut
  from the raw sheet lands 8 px off and breaks the connection seams. Alpha stays in a
  240-254 band: Complementary reads it as POM height, and a full luminance range turns
  every texture into carved crystal. 59 animated sheets and the glass, glow, lamp,
  overlay and active families are skipped.
- `GTNH Materials.zip` (2026-12-10) replaces `GTNH CTM Speculars - Eclipse`,
  `GTNH Addon Speculars - Eclipse` and `POM Eclipse v2` under Eclipse; those three are
  in `eclipse-tuning/replaced-2026-12/`. It goes at the top of the list, above Kura and
  Neon Horizons. [tools/materials.py](./tools/materials.py) generates it from the
  albedo each texture actually uses (mod jars, then the enabled packs), writing both
  `_s` and `_n`. Path rules sort textures into wood, stone, sand, brick, casing,
  machine, overlay, pipe, coil, ore, polished, detail and default; each family's
  values are in its `DEFAULTS`, and a `materials-picks.json` beside it overrides them (the "GTNH Material Picks" artifact
  previews them). What was tried in game on 2026-12-10:
  - Casings and machines are labPBR metals. The fallback is iron (230), not albedo as
    F0 (255): Eclipse multiplies the reflectance by the albedo again, so 255 squares it
    and steel went black. A high non-metal F0 (51, then 120) kept the colour but lost
    the metal look. The brightness comes from Metal Base Color 0.8 (edit 9).
  - Polished and default textures keep a hand-made Neon Horizons or Kura map when one
    exists: a generated polished map turned Ztones Lave, the usual floor, from a mirror
    into grooved tiles. Glass, lamps, screens, fluids, plants, particles, emission
    masks and NEI's ore-list blocks are skipped.
  - GT overlays get POM height from 2026-12-10: machine fronts, controllers, hatches,
    buses, covers and energy ports, in GregTech and its addons (GT++, BartWorks,
    TecTech, GTNH Community Mod, Science Not Leisure and the rest in `OVERLAY`), about
    1,650 layers. The darkest parts (screens, vents, ports) sink in four flat steps and
    the bezel stays on the face, using the 10th to 70th brightness percentile. The
    `_ACTIVE`, `_PAUSED` and `_GLOW` layers take their base overlay's height, so lit
    parts stay on their panel. A hand-made overlay `_s` is kept and only `_n` is added.
    An overlay is its own quad over the casing, so it sinks only within itself, and
    only with Photonics on: without it Eclipse's POM depth write hides the sunken
    overlay behind the casing. The `materialicons` overlays (ore and casing tints) are
    left out.
  - GT pipes in the metal icon sets (dull, metallic, shiny, magnetic, rough) are metal
    with POM: the bore of a pipe end sinks, with half the usual blur so a tiny pipe
    keeps it. Plastic pipes share the dull set, so they come out metal too. Gem, wood
    and fluid pipes keep their family.
  - Also from 2026-12-10 (`COIL`, `ORE`, `CUTOUT_DEPTH`):
    - GT and addon coils are metal with grooves between the windings; Kura's cutout
      `_FOREGROUND` winding gets stepped heights like an overlay.
    - GT ore chunks (`materialicons/*/ore`, `oreSmall` and their `_OVERLAY`) are a
      cutout quad over the stone. Domed normals alone were too faint, so since the
      same day the chunks sit on the face and the holes at the bottom (depth 0.45,
      `chunk_height`): a ray entering a hole meets the chunk's side, which shows as a
      wall and makes the chunk stand proud. The metal icon sets are rough metal, gem
      sets stay dielectric.
    - Full ore textures (vanilla and other mods' `*_ore`, `ORE_BLOCK`) get the
      `ore_block` family: texels far in colour from the texture's median are the
      chunks, kept on the face, and the stone round them sinks (depth 0.5). A
      hand-made `_s` is kept.
    - Textures with a hand-made `_s` but no `_n` keep the `_s` and get a generated
      `_n` (the `detail` family: default's material plus depth). Ztones Lave (`FLAT`)
      and anything with a hand-made `_n` stay as they are. Textures no rule matches
      get `detail` too, not the flat `default`. First Chisel, Ztones and vanilla only;
      the coverage sweep (below) opened it to every mod.
    - Ladders, rails, scaffolds, doors, trapdoors, iron bars, anvils, hoppers and
      cauldrons get stepped POM with their holes on top, instead of none.
    - Bricks, polished and `detail` textures had POM so shallow it didn't show: the
      min/max stretch, capped by `MAX_STRETCH`, left their alpha at 221-245. They now
      stretch the 10th-70th brightness percentile into flat `levels` like overlays,
      with depth 0.5 (brick) and 0.3-0.35, reaching alpha 128-180. Brick mortar sinks
      on whichever side is the minority (`invert: auto`): light in red brick, dark in
      stone brick. Stone, wood, sand, casings and machines keep the old stretch.
  - Coverage sweep (2026-12-10): a dry run listed what still had no `_n` by mod, about
    6,500 kept hand-made `_s` (AE2, EnderIO, Project Red, Forestry, Thaumcraft, IC2,
    OpenComputers, Galacticraft, Nuclear Control, Botania, drawers) and 3,000 flat
    `default` textures. All now get `detail` depth, except:
    - GT-addon casings that matched no rule (GTSR's `critical/`, Science Not
      Leisure's meta blocks, GTNH Community Mod, GT++ `metro`, `qft`, `chrono` and
      the rest in the `machine` rule, GT's `icons/`) are `machine` metal. GTSR's
      `ctm/` pieces (`CTM_PIECE`) get no edge groove, and its coils join `COIL`.
    - A full GT texture swapped in while a machine runs (`_ACTIVE`, or `_ACTIVE8`
      with a frame number) was skipped, so turbine and generator faces lost their
      depth when running. It now takes its idle twin's height (`twin_maps`), about
      70 faces.
    - GT material wires and bare IC2 copper, gold, iron and tin cables (`WIRE`) are
      `pipe` metal; insulated IC2 cables (`CABLE`) are `detail`. Glass fibre stays
      skipped.
    - Iron Chests draws its chests from model skins (`textures/model/*chest.png`,
      Modernity's on top), not block textures, so `TEXTURE` takes those too
      (`chest_maps`). Angelica loads `_n`/`_s` for model textures as it does for
      Neon's OpenBlocks models. In Modernity's skins the frame is the chest's
      material (labPBR metal for iron, gold, copper, silver; polished for diamond)
      and stands proud, and the wood panels, found by matching the iron chest's
      brown texels, get wood's material and sink. Obsidian, crystal, dirt and dark
      steel are one material throughout, with blur scaled to the 64 px skin.
  - `GTNH Ground Materials.zip` (2026-12-10), written by the same run: vanilla
    textures in the sand family (grass, dirt, gravel, sand, clay, hardened clay,
    farmland, podzol, mud, snow, soul sand) at depth 0.4 with a 10th-70th percentile
    stretch and no steps (`ground`), instead of sand's 0.06, which read as flat.
    `grass_side_overlay` takes `grass_side`'s height so the fringe stays on the dirt.
    It's a separate pack placed above GTNH Materials, so switching it off brings back
    the flat maps.
  - `GTNH Emissives.zip` (2026-12-10), also from the same run: labPBR emission (`_s`
    alpha 60-240) for 910 textures that look lit but had none in any pack,
    each `_s` copied from the map it would otherwise use (ours, a kept hand-made
    one, or a flat default), with only the alpha changed. A survey of light-named
    textures without emission found them. Which ones (`EMISSIVE`, `unlit_twin`):
    GT and addon `_GLOW` layers (GT's own fully transparent placeholders have
    nothing to light), Science Not Leisure glow blocks, GTSR `_emission` masks,
    AE2-family lights and screens, Chisel lamps, LEDs and lanterns, Catwalks light
    strips, vanilla and backported lit blocks, and any texture with an unlit twin
    (`foo_on`/`foo_off`, `On`/`Off`, an `on/` folder, `_lit`, `w_lights`/`no_lights`),
    such as Nuclear Control's panels and Forestry's alveary heater. Where it glows
    (`glow_mask`): where it differs from its twin and is brighter, else the whole of
    a cutout layer, else its bright body (60% of the 90th percentile), which leaves
    a lamp's dark frame out. A texture any pack already made glow is left alone.
    Firebox casings (2026-12-11, `FIREBOX`, `ember_maps`): the pack also carries an
    albedo for the five side textures and their CTM sheets (bronze, steel, titanium,
    tungstensteel, Staballoy), with the dark grate bars (luma 25 or less, two bar
    neighbours) repainted dark ember red (`EMBER`) and emitting dimly at alpha 30-70
    (`EMBER_GLOW`). It has to recolour because labPBR emission takes the albedo's
    colour and the bars were near black. The casing is a static block (only the
    boiler controller's front switches on and off), so the glow can't follow the
    boiler; it stays dim so a cold boiler doesn't look running.
  - CTM pairs (`ctm_pairs`, 2026-12-10): a connected face draws its outer corners from
    the base texture and the rest from the sheet (MyCTMLib's `_ctm` or Chisel's
    `-ctm`), so a base and sheet with different maps showed as matte or unlit corners.
    A sheet now follows its base texture's family, a pair counts as hand-made only when
    both halves have a hand-made `_s`, the base's glow is spread over the sheet when it
    covers most of the base, and a cutout sheet gets the same stepped POM as its base.
    Chisel pairs get no edge groove, since Chisel's sheet holds block edges mid-tile.
    A pair shares one brightness range (`tone`) and one height offset, and its
    normals clamp at unit edges instead of wrapping, so neighbouring units meet at the
    same height; per-unit stretching drew faint seams across connected walls.
    Where Neon Horizons' own base and sheet disagree (Chisel factory blocks among
    them), the base takes the sheet's smoothness and F0. Chisel's wireframe was caught
    by the `wire` skip rule and is now a metal casing.
  - Hand-made glow (alpha 1-254) is copied into the maps that replace it; see-through
    textures get material but no POM or edges.
  - Casings get a chamfered groove round the block edge. On MyCTMLib compact sheets the
    groove follows the connections, per `CtmIconManager` and `fillCompactIndices`: the
    top-left unit is fully connected (no groove), top-right is connected up and down
    (left and right edges), bottom-left left and right (top and bottom edges),
    bottom-right is inner corners (corner notches only), so a connected wall has one
    border round its outline. Sheet maps use MyCTMLib's padded layout.
  - Normals are DirectX style (green points down the image), as in KuramA's hand-made
    maps; POM v2 had green flipped, so its bumps were lit from the wrong side vertically.
  Untested under Complementary; the `- Complementary` packs still serve it.
- `POM Eclipse v2.zip` (2026-12-10, replaced the same day by `GTNH Materials.zip`)
  replaced both v1 packs under Eclipse; the generator is `eclipse-tuning/regen_pom_v2.py`, a copy of the
  Extras one. The v1 maps looked baked and crystallised under Eclipse: they wrote
  normal Z into blue, which labPBR reads as AO, so `MATERIAL_AO` darkened every
  brightness edge, and each 16 px texel got a steep bevel (strength 1.8, 0.6 px blur,
  full contrast stretch) that glints in the sun. Bricks and Steel Casings v1 also
  carved alpha over the full 18-253 range. v2 writes blue 255 except a light cavity
  AO, uses strength 0.6 (0.35 on grainy textures), a 1 px blur and at most a 2x
  stretch, and gives POM height only to structured textures (file names with brick,
  casing, tile, panel, plate, pillar and similar), in a 200-255 band. Grainy (sand,
  planks, dirt, ore) and other textures get alpha 255, so Eclipse skips POM on them.
  Vanilla `brick.png` takes height from inverted brightness for its light mortar. It
  also covers the bricked blast furnace casing, which v1 Extras skipped because
  "inactive" matched its `active` filter.

Also in `resourcepacks/` since 2026-11-06, not enabled when added:
`Modernity-2.9.x-fa35a3d` (Modernity-GTNH weekly 2026-10-26),
`Modernity-f1-3.10.3.1` (AstroTibs; the wiki lists it for 2.8.X only),
`Zedtech-GTNH-1.8.0` and `GTNH Polished Textures v2.9.0-RC-2`.

KuramA's README warns of visual bugs on blocks that are both reflective and emissive, and
calls the packs a work in progress.

`DarkReimagined_290.3.zip` is the dark GUI pack. `DarkTrashSlot/` (2026-11-18, folder
pack) sits above it and recolours TrashSlot 1.0.31's
`assets/trashslot/textures/gui/slot.png` and trash-can icon to its slot palette, because
the dark pack ships no `assets/trashslot` and the mod's sheet is vanilla grey. It is a
separate folder, so a Dark Reimagined update leaves it in place. Since 2026-11-21 Trash Slot
is gone (Omni Tweaks 0.3.0 draws its own dark slot card), so `DarkTrashSlot/` does nothing
and can be removed.

### Updating

- **ChromaPatch:** replace the jar in `mods/`. The patched pack is rebuilt on launch when
  the Eclipse zip or the patch changes.
- **Eclipse:** add the new zip to `shaderpacks/` and restart; the newest zip is used. A
  version too far from the target writes no pack, only a `.log`.
- **Warpledge Edit:** rebuild it after either update, as in
  [Rebuilding it](#rebuilding-it).

### Switching back

Set `shaderPack=ComplementaryUnbound_r5.10.1 + EuphoriaPatches_1.11.6` and drop the four
Kura packs, in game or in the two files from the install steps. For Complementary, enable
the standard `Neon.Horizons.v1.2.zip` and the `- Complementary` addon and CTM speculars;
the `- Eclipse` variants are for Eclipse. ChromaPatch can stay in `mods/`. **RP Support**
must be **labPBR** (or seuspbr); **Integrated PBR+** ignores the resource pack's `_n` and
`_s` maps and builds its own materials from the albedo. Set **POM** on under Custom PBR
settings: the POM packs supply `_n` maps only and do nothing while it is off.
`GENERATED_NORMALS` can stay on; it fills blocks without a `_n` map.

Coloured blocklight in Complementary is Advanced Color Tracing (`COLORED_LIGHTING`, under
Performance Settings): `0` is off, and the bundled profiles turn it on from VERYHIGH up.
The settings file has `384` (12 chunks) and it needs shadows on. Light colours come from
block IDs `21000` to `21024` in `shaders/blockProperties/1.7.10/block.properties`, one
group per dye colour (white, brown, red, orange, yellow, lime, green, cyan, light blue,
blue, purple, magenta, pink); the merged `block.properties` is generated from that folder.
Euphoria shipped only part of the set, so the 13 groups were filled on 2026-12-09 with
everything ChromaPatch gives Eclipse and Photon: ProjectRed lamps, ExtraUtilities colour
lightgems, greenscreens and the chandelier, Chisel anti-blocks and torch7, Botania shiny
flowers and blaze block, Natura glowshrooms and thornvines, sciencenotleisure glow blocks
and water candle, Blood Arsenal lamps, Thaumic Horizons crystal, fether glow flowers,
Twilight Forest firefly jar and Troll Ber, Ztones lampf, Biomes O' Plenty coral and
crystal, Galacticraft Mars cavern vines, witchery glintweed and the AE2 quartz lamp. The
entries are in the 1.7.10 fragment and the merged file. Another lamp family goes in by
listing its 1.7.10 name under the group for its dye colour.

Photon's ChromaPatch mapping is the full set; Eclipse's Warpledge Edit carries a smaller
one, so Photon is missing nothing from it.

## NeonTech

NeonTech is S4mpsa's Euphoria Patches configuration for GTNH 2.9: neon emissives and
LabPBR reflections, paired with the Neon Horizons resource pack that supplies specular
and emissive maps for GTNH blocks. It replaces the 2.8.4 setup entirely; the
hand-edited `block.properties` and `terrainIPBR.glsl` from that pack do not carry over.

### Versions

The guide (last updated 2026-07-01) was tested with:

- GTNH 2.9.x
- Angelica 2.1.32 (the pack ships 2.2.43)
- Complementary Unbound 5.10.1
- Euphoria Patches 1.11.6

The 5.8.1 / 1.9.3 pair was the earlier tested set; its values were copied into
`ComplementaryUnbound_r5.10.1 + EuphoriaPatches_1.11.6.txt` by hand. The config works
on newer releases, but its values then have to be copied across by hand. Complementary
Reimagined 5.7 is not compatible with 2.9; the GTNH wiki gives 5.6.1 for 2.8.x and
5.8.1 or newer for 2.9.x. On 2026-12-08 the 5.10.1 / 1.11.6 pair worked with the
standard Neon Horizons and the two `- Complementary` specular packs; keeping the
`- Eclipse` packs enabled had caused a two-second shader reload loop and an invisible
world. Euphoria Patcher is now 1.11.7 and renamed the 1.11.6 config to
`Outdated ComplementaryUnbound_r5.10.1 + EP_1.11.6.txt`; copy its values to
`ComplementaryUnbound_r5.10.1 + EuphoriaPatches_1.11.7.txt` (the generated folder's name
plus `.txt`) when switching back to NeonTech.

### Install

1. Complementary Unbound 5.10.1 (`ComplementaryUnbound_r5.10.1.zip`) from
   <https://www.complementary.dev/shaders/> into `shaderpacks/`.
2. Euphoria Patches 1.11.7 for Forge 1.7.10 into `mods/`; it detects Unbound and writes
   a patched variant into `shaderpacks/` on first launch.
3. Neon Horizons v1.2 (`Neon.Horizons.v1.2.zip`) from
   <https://github.com/S4mpsa/NeonHorizons/releases> into `resourcepacks/`.
4. The NeonTech config zip (`NeonTech Shader v1.1.zip`), unzipped into `shaderpacks/`.
   It holds a single settings file,
   `ComplementaryUnbound_r5.10.1 + EuphoriaPatches_1.11.6.txt`, which must carry the
   patched pack's exact name.
5. Enable the standard `Neon.Horizons.v1.2.zip`, `GTNH Addon Speculars - Complementary.zip`
   and `GTNH CTM Speculars - Complementary.zip` under Resource Packs, and the patched
   Unbound pack under Video Settings, Shader Packs.

The settings file names the patched pack, so keep the `.txt` name in step with the
folder. The 5.10.1 / 1.11.6 pair is newer than the guide; its values were copied from
the 1.9.3 file, so retune the material and reflection settings if the look is off.

### Settings

- Coloured lighting: Euphoria Patches → Popular → Colored Lighting → `Screen-space`.
- Emission strength: Materials → labPBR/seuspbr Materials → Custom Emission Intensity.
- Anti-aliasing (2026-11-04): Temporal Filtering on, Temporal Smoothing High, Temporal
  Jitter Low. With filtering off, Distant Horizons terrain shimmers badly; Full jitter
  stops that but makes edges vibrate while standing still.
- Distant Horizons jitter patch (2026-11-04): keeps Full jitter on distant terrain only.
  It adds `TAAJitterLod` to `lib/antialiasing/jitter.glsl`, the same function without the
  `TAA_JITTER` scaling, and calls it for both `TAAJitter` uses in
  `program/dh_terrain.glsl`. It lives in the generated patched folder, so redo it if
  Euphoria regenerates that folder. The patch file and originals are in the instance's
  `.minecraft/eclipse-tuning/`.

### Files kept

Its files stay in place: `ComplementaryUnbound_r5.10.1.zip`, the Euphoria-generated
`ComplementaryUnbound_r5.10.1 + EuphoriaPatches_1.11.7` folder and its `.txt`,
`Neon.Horizons.v1.2.zip`, the `- Complementary` addon and CTM speculars, the Euphoria
Patcher jar, and ChromaPatch's `Unbound GTNH [OBS07-Chroma Patch].zip` and `.txt`. The
earlier 5.8.1 / 1.9.3 base and patched folder are kept for rollback. The patches from the
earlier Eclipse and Photon experiments are in `.minecraft/eclipse-tuning/`.

### Extra mods

- **Distant Horizons** (see [mods.md](./mods.md)): enable Aggressive Chunk Loading under
  Video Settings → Performance to stop transparent chunks.
- **Photonics NH 0.2.1 alpha** (see [mods.md](./mods.md)): client only,
  `mods/photonicsgtnh-0.2.1.jar`, with the official `Photonics-0.3.4.jar` in `photonics/`,
  never `mods/`. It adds traced lamp light, sky light and world reflections to Eclipse
  through ChromaPatch 1.2.0's Photonics screen; Basic is the default and ReSTIR is
  optional. The 0.2.1 pre-release works with Angelica 2.2.54+ (the 2.2.47 pin is gone),
  and 0.2.0 restored support for Angelica 2.2.48+ with vertex pulling on. First load
  rebuilds the look cache once; settings live in `photonics/photonics.properties` and the
  shader's Photonics screen, and `preset=photonics` restores the pre-0.2.0 defaults.
  Expect lower FPS in large bases; GregTech LEDs and the AE2 controller still give no
  light yet.
- **Living Horizons** (see [mods.md](./mods.md)): built for vanilla looks, not shaders.
  Its `sunShadows` and `contactShadows` capture each entity mid-frame and switch buffers,
  which makes mobs flicker invisible under Eclipse; keep both off. Its fog, sky, colour
  grading, lightmap warmth, shadows and water-surface effects duplicate the shader and
  should be off too. Ground decor, particles, critters, the Wind & Waves sway and slanted
  rain are safe to keep.
- **Better Foliage** was tried at 1.2.4 and removed. `separateAo = false` did fix the
  black foliage, but the mod was too buggy under 2.9, so that key is back at its default
  `true`. If it is reinstalled, set it in the generated patched folder's
  `shaders/shaders.properties`; the source zip is hash-checked by Euphoria.

### Known issues

- Botania's mana pool can cast shadows that follow the player. If that happens, set
  `B:shaders.enabled=false` in `config/Botania.cfg`; it is on by default on 2.9.
- The 2.8.4 pack's manual block material edits were written for Complementary
  Reimagined 5.7.1 and Euphoria 1.8.6. Neon Horizons supersedes them.

## Sources

- [S4mpsa/NeonHorizons](https://github.com/S4mpsa/NeonHorizons)
- [Summxx/ChromaPatch](https://github.com/Summxx/ChromaPatch)
- [KuramA-777/GTNH-2.9.X-Shader-Edits-and-PBR-Packs](https://github.com/KuramA-777/GTNH-2.9.X-Shader-Edits-and-PBR-Packs)
- [Merlin1809/Eclipse-Shader](https://github.com/Merlin1809/Eclipse-Shader)
- [GTNH wiki: Shader](https://wiki.gtnewhorizons.com/wiki/Shader)
- [Angelica 2.x changelog](https://changelog.gtnh.ogricanx.ch/2.8.4_to_2.9.0/chapters/angelica-2-x.html)
