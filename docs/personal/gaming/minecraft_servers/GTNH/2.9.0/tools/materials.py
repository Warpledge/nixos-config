#!/usr/bin/env python3
"""Generate one LabPBR material pack (_s and _n maps) for GTNH 2.9 block textures.

Usage, from anywhere, with the game closed or the pack reloaded afterwards:
    nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [p.pillow p.numpy])' \\
        -c python3 -I <this file> <.minecraft> [-n] [--sample DIR] [--picks FILE]

Each map is generated from the albedo actually in use: the mod jars, then the packs in
options.txt's resourcePacks (later wins), leaving out the packs this one replaces.
Families (wood, stone, casing, ...) are matched by path in RULES; their values come from
materials-picks.json beside this file, which the picks page writes. Hand-made maps in
the kept packs (Neon Horizons, Kura) stay for glass, glow and lamp families, and their
glow is copied into the maps that replace them. MyCTMLib compact sheets get maps in its
padded 2x2 layout, with plate edges only on unconnected sides. Nothing from the jars or
packs is copied; shaders.md explains the values.
"""

import argparse
import io
import json
import re
import sys
import zipfile
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

PACK_NAME = "GTNH Materials.zip"
# Deeper vanilla ground maps, kept apart so they can be switched off; goes above
# PACK_NAME in the pack list. GROUND picks the textures, by key and family.
GROUND_PACK = "GTNH Ground Materials.zip"
GROUND = re.compile(r"^minecraft/(?!wool)")  # wool shares the sand family
GRASS_OVERLAY = "assets/minecraft/textures/blocks/grass_side_overlay.png"
# labPBR emission (_s alpha) for lit textures no pack gave any; above both packs.
EMISSIVE_PACK = "GTNH Emissives.zip"
EMISSIVE = re.compile(
    r"^(gregtech|miscutils|bartworks|tectech|gtnhlanth|kekztech|goodgenerator|ggfab"
    r"|gtnhcommunitymod|sciencenotleisure|nhutilities|gtsr|twistspacetechnology)/.*glow"
    r"|^gtsr/.*emission"
    r"|^(appliedenergistics2|ae2stuff|ae2thing|ae2wtx|neoecoae)/.*(light|screen|status)"
    r"|^chisel/.*(lamp|lantern|glow|(?<![a-z])led|led(?![a-z]))"
    r"|^catwalks/.*(?<!no_)lights$"
    r"|^minecraft/(.*_lit(_|$)|redstone_torch_on|redstone_lamp_on|glowstone|shroomlight"
    r"|sea_lantern|pumpkin_face_on|furnace_front_on|beacon|end_rod|magma)")
# Firebox casings: their dark grate bars (luma <= EMBER_LUMA) are repainted ember orange
# and made to glow; labPBR emission takes the albedo's colour, which was near black.
FIREBOX = re.compile(r"^(gregtech|miscutils)/.*machine_casing_firebox_[a-z]+(_ctm)?$")
EMBER_LUMA = 25
EMBER = ((95, 18, 4), (175, 52, 10))  # (dark, bright) ends of the bar ramp
EMBER_GLOW = (30, 70)  # emission alpha at the dark and bright ends: dim, like cold coals
# The unlit twin of a lit texture: (pattern, replacement) tried in order. Any texture
# with a twin glows where it differs from it, so on/off pairs need no name list.
UNLIT = ((re.compile(r"_ON(?=_?\d*$)"), "_OFF"), (re.compile(r"On(?=_?\d*$)"), "Off"),
         (re.compile(r"on(?=_?\d*$|_|/)"), "off"), (re.compile(r"_lit(?=_|$)"), ""),
         (re.compile(r"(?<![a-z])w_lights$"), "no_lights"))
# Packs this one replaces, by name prefix; any shader variant of them.
REPLACED = ("GTNH CTM Speculars", "GTNH Addon Speculars", "POM ")
# Block textures, plus Iron Chests' model skins: a chest is a model, not a block face
TEXTURE = re.compile(
    r"^assets/([^/]+)/textures/"
    r"(?:blocks/|(?<=^assets/ironchest/textures/)(?=model/[a-z]+chest\.png$))(.+)\.png$")
MAP_SUFFIX = ("_n", "_s")
PADDING = 8  # MyCTMLib CtmSheetSprite.DEFAULT_PADDING

#-- Rules, matched in order against "<mod>/<path>" in lower case

SKIP = re.compile(
    r"glass|pane(?!l)|window|lens|screen|monitor|display|lamp|glow|emissive|overlay"
    r"|(?<![a-z])light(?!_?(gray|grey|blue|brick|cobble|smooth|tile))|_active(?!_casing)"
    r"|status|liquid|(?<!pipe_)fluid(?![a-z_]*casing)|water(?!_?plant)|lava"
    r"|fire(?!box|brick|clay|hazard|wall|stone)"
    r"|portal|leaves|(?<![a-z])leaf(?!/)|sapling|(?<!water_)plant|flower|crop|coil|animations/"
    r"|cable|wire(?!less|frame)|torch|emission|particle"
    r"|^gtneioreplugin/"  # NEI's ore-list blocks, never placed
)
RULES = (
    ("polished", re.compile(r"marble|polished|ruby|sapphire|emerald|diamond|crystal"
                            r"|gem|amethyst|topaz|opal|jade|quartz")),
    ("brick", re.compile(r"^(?!.*plated).*brick")),  # bronze plated bricks are casings
    ("casing", re.compile(
        r"casing|plated|iconsets/block_|frame|materialicons/.*/block"
        r"|(iron|gold|steel|copper|tin|bronze|lead|silver|platinum|alumin\w*)_block$")),
    ("wood", re.compile(r"plank|log|wood|bark|timber")),
    ("sand", re.compile(r"sand(?!stone)|gravel|dirt|soil|clay|grass|mud|snow|farmland"
                        r"|wool|carpet|cloth")),
    ("stone", re.compile(r"stone|cobble|rock|granite|diorite|andesite|basalt|netherrack"
                         r"|obsidian|bedrock|_ore|ore_|concrete|asphalt")),
    ("machine", re.compile(
        r"^(gregtech|miscutils|bartworks|gtnhlanth)/iconsets/|^gregtech/icons/"
        r"|^gtsr/critical/|^sciencenotleisure/meta_block|^gtnhcommunitymod/"
        r"|^miscutils/(metro|qft|special|chrono|redox)/")),
    ("polished", re.compile(r"^(chisel|ztones)/|tile|smooth")),
)
# GT machine faces, hatches, buses and covers: a cutout overlay quad over the casing,
# matched before SKIP. POM on it needs Photonics on: Eclipse's POM depth write hides a
# sunken overlay otherwise. materialicons overlays tint ores and casings; left out.
OVERLAY = re.compile(
    r"^(gregtech|miscutils|bartworks|tectech|gtnhlanth|kekztech|goodgenerator|ggfab"
    r"|gtnhcommunitymod|sciencenotleisure|nhutilities|gtsr|twistspacetechnology)/"
    r"(?!materialicons/)(?:[^/]+/)*(?:overlay|[^/]*_overlay|controllerfaces/)")
# GT pipes, tinted by material. Only the metal icon sets; gem, wood and fluid pipes keep
# their family. Plastic pipes share the dull set, so they come out metal too.
PIPE = re.compile(
    r"^gregtech/materialicons/(dull|metallic|shiny|magnetic|rough)/pipe[a-z]*$")
LAYER = re.compile(r"(_active|_paused)?(_glow)?$", re.I)  # _paused comes from a pack
GLOW_LAYER = re.compile(r"_glow$", re.I)
# A full texture swapped in while a machine runs; it shares its idle twin's height
ACTIVE = re.compile(r"_active(\d*)$", re.I)  # LARGETURBINE_NEW_ACTIVE8 -> _NEW8
# GT wires and IC2 cables. Bare IC2 copper, gold, iron and tin are metal like GT wires;
# insulated ones (CableI, CableII, plain blockCable) are rubber.
WIRE = re.compile(
    r"^gregtech/materialicons/.*/wire$|^ic2/wiring/cable/block(copper|gold|iron|tin)cable$")
CABLE = re.compile(r"^ic2/wiring/cable/")
# Iron Chests model skins, by material; the iron chest's wood panels are the reference
CHEST = re.compile(r"^ironchest/model/([a-z]+)chest$")
CHEST_REF = "assets/ironchest/textures/model/ironchest.png"
CHEST_TRIM = {"iron": "chest", "gold": "chest", "copper": "chest", "silver": "chest",
              "netherite": "chest", "darksteel": "chest", "diamond": "polished",
              "crystal": "polished", "obsidian": "polished", "dirt": "sand"}
# GTSR's connected-texture pieces: no plate edges, or every seam shows a groove
CTM_PIECE = re.compile(r"^gtsr/.*/ctm/")
# GT coils: an opaque frame and winding, plus a cutout winding layer (Kura's _foreground)
COIL = re.compile(
    r"^(gregtech|miscutils|bartworks|tectech|gtnhlanth|kekztech|goodgenerator"
    r"|gtnhcommunitymod|gtsr)/.*coil(?!.*(glow|emission))")
# GT ores: cutout chunks tinted by material over the stone, plus an untinted _OVERLAY
ORE = re.compile(r"^gregtech/materialicons/(?:custom/)?([^/]+)/ore(small)?(_overlay)?$")
# Full ore textures by name: iron_ore, ore_zinc, amberore; not core, store or more
ORE_BLOCK = re.compile(r"(?<![a-z])ores?(?![a-z])|_ores?(?![a-z])|(?<![cmbt])ores?$")
METAL_SETS = ("dull", "metallic", "shiny", "magnetic", "rough")
FLAT = re.compile(r"^ztones/sets/lave/")  # the usual floor; it stays a mirror
# Cutout textures that get stepped POM (holes on top) instead of none
CUTOUT_DEPTH = re.compile(
    r"ladder|(?<![a-z])rail|scaffold|trapdoor|door|iron_bars|anvil|hopper|cauldron")
# labPBR hardcoded metals (G channel); anything else metal is iron. Not 255: Eclipse
# multiplies the F0 by the albedo again, so albedo-as-F0 squares it and dark steel
# goes black (specular.glsl, HCM_F0 and metalAlbedoTint).
METAL_FALLBACK = 230
METALS = (
    (re.compile(r"gold"), 231), (re.compile(r"alumin"), 232),
    (re.compile(r"chrome"), 233), (re.compile(r"copper|bronze|brass"), 234),
    (re.compile(r"lead"), 235), (re.compile(r"platinum"), 236),
    (re.compile(r"silver"), 237), (re.compile(r"(?<!wrought)iron(?!wood)"), 230),
)

#--- Family values; materials-picks.json overrides any key
# smooth: labPBR R range, dark pixels get the low end. f0: 0-229 dielectric, or
# "metal". porosity: B 0-64. normal: bump strength. depth: POM band as a share of
# the alpha range. ao: cavity darkening in _n blue. edge: groove, rim or none,
# edge_px: its width in 16 px texels. invert: height from inverted brightness.
DEFAULTS = {
    "wood": {"smooth": [40, 80], "f0": 10, "porosity": 40, "normal": 0.35,
             "depth": 0.08, "ao": 0, "edge": "none", "edge_px": 0},
    "stone": {"smooth": [30, 70], "f0": 10, "porosity": 30, "normal": 0.45,
              "depth": 0.12, "ao": 40, "edge": "none", "edge_px": 0},
    "sand": {"smooth": [20, 50], "f0": 10, "porosity": 50, "normal": 0.35,
             "depth": 0.06, "ao": 0, "edge": "none", "edge_px": 0},
    # levels: stepped heights from a percentile stretch (see tone); flat brick faces
    # over sunken mortar. Depth raised 2026-12-10: 0.25 on the old stretch was flat.
    "brick": {"smooth": [40, 90], "f0": 10, "porosity": 25, "normal": 0.6,
              "depth": 0.5, "ao": 80, "edge": "none", "edge_px": 0, "invert": "auto",
              "levels": 3, "blur": 0.5},
    # True metal: a high non-metal F0 (51 or 120) lost the metal look in game.
    "casing": {"smooth": [120, 175], "f0": "metal", "porosity": 0, "normal": 0.7,
               "depth": 0.3, "ao": 80, "edge": "groove", "edge_px": 1.5},
    "machine": {"smooth": [140, 190], "f0": "metal", "porosity": 0, "normal": 0.6,
                "depth": 0.2, "ao": 60, "edge": "groove", "edge_px": 1.0},
    # levels: height steps from dark to bright, so screens and vents sink as flat panels
    "overlay": {"smooth": [140, 190], "f0": "metal", "porosity": 0, "normal": 0.5,
                "depth": 0.3, "ao": 60, "edge": "none", "edge_px": 0, "levels": 4},
    # The dark bore of a pipe end sinks; half the usual blur keeps a tiny pipe's bore
    "pipe": {"smooth": [130, 185], "f0": "metal", "porosity": 0, "normal": 0.6,
             "depth": 0.35, "ao": 70, "edge": "none", "edge_px": 0, "blur": 0.5},
    "polished": {"smooth": [170, 215], "f0": 14, "porosity": 0, "normal": 0.4,
                 "depth": 0.3, "ao": 40, "edge": "groove", "edge_px": 1.0, "levels": 5,
                 "blur": 0.5},
    "default": {"smooth": [150, 190], "f0": 16, "porosity": 0, "normal": 0.0,
                "depth": 0.0, "ao": 0, "edge": "none", "edge_px": 0},
    # default's material plus depth: every texture no rule matches, kept hand-made
    # _s maps without an _n, ladders, IC2's insulated cables
    "detail": {"smooth": [150, 190], "f0": 16, "porosity": 0, "normal": 0.45,
               "depth": 0.35, "ao": 40, "edge": "none", "edge_px": 0, "levels": 5,
               "blur": 0.5},
    # Grooves between the windings; the cutout winding layer gets stepped heights
    "coil": {"smooth": [120, 175], "f0": "metal", "porosity": 0, "normal": 0.6,
             "depth": 0.25, "ao": 60, "edge": "none", "edge_px": 0, "blur": 0.5,
             "levels": 4},
    # GT ore chunks, a cutout quad over the stone: see chunk_height. Gem sets use
    # f0_gem. Was normals only until 2026-12-10, too faint to notice.
    "ore": {"smooth": [90, 150], "f0": "metal", "f0_gem": 14, "porosity": 0,
            "normal": 1.2, "depth": 0.45, "ao": 0, "edge": "none", "edge_px": 0},
    # Full ore textures (vanilla and other mods): stone's material, chunks raised
    "ore_block": {"smooth": [30, 120], "f0": 10, "porosity": 20, "normal": 0.9,
                  "depth": 0.5, "ao": 60, "edge": "none", "edge_px": 0},
    # Vanilla ground (sand family) in the separate GROUND_PACK: sand's material, real
    # depth. percentile: brick's stretch without its steps, so grain stays a slope.
    "ground": {"smooth": [20, 50], "f0": 10, "porosity": 50, "normal": 0.6,
               "depth": 0.4, "ao": 40, "edge": "none", "edge_px": 0,
               "percentile": True},
    # Iron Chests' metal frames; their wood panels take wood's material (chest_maps)
    "chest": {"smooth": [120, 175], "f0": "metal", "porosity": 0, "normal": 0.6,
              "depth": 0.5, "ao": 60, "edge": "none", "edge_px": 0, "levels": 4},
}
MAX_STRETCH = 2.0  # cap on each tile's contrast stretch, or noise turns into relief
# Families where a hand-made map wins outright: Neon Horizons' glossy Ztones Lave is
# the pack's usual floor, and its tuning beats a generated polished map.
KEEP_HANDMADE = ("default", "polished")


def classify(key):
    if SKIP.search(key.replace("inactive", "")):
        return None
    for family, rule in RULES:
        if rule.search(key):
            return family
    return "default"


def metal_code(key):
    for rule, code in METALS:
        if rule.search(key):
            return code
    return METAL_FALLBACK

#-- Map maths, on one square tile (a frame, a CTM unit or the whole texture)


def edge_ramp(size, sides, width):
    """0 at a bevelled edge, 1 from `width` px in. sides: l, r, t, b, or c (corners)."""
    if not sides or width <= 0:
        return np.ones((size, size), np.float32)
    idx = np.arange(size, dtype=np.float32) + 0.5
    x, y = np.meshgrid(idx, idx)
    dist = {"l": x, "r": size - x, "t": y, "b": size - y}
    ramp = np.ones((size, size), np.float32)
    for side in sides:
        if side == "c":
            for dx in (x, size - x):
                for dy in (y, size - y):
                    ramp = np.minimum(ramp, np.clip(np.maximum(dx, dy) / width, 0, 1))
        else:
            ramp = np.minimum(ramp, np.clip(dist[side] / width, 0, 1))
    return ramp * ramp * (3 - 2 * ramp)  # smoothstep, so the chamfer has no hard crease


def luma(rgba):
    return rgba[..., :3].astype(np.float32) @ np.array([0.299, 0.587, 0.114], np.float32)


def tone(rgbas, fam):
    """(lo, hi, invert): one brightness range for textures that must tile together.

    Families with levels or percentile stretch the 10th-70th percentile, as
    overlays do, so the height uses its whole range. invert "auto" sinks whichever side is the minority:
    light mortar in red brick, dark mortar in stone brick.
    """
    lum = np.concatenate([luma(a)[a[..., 3] > 0] for a in rgbas])
    if lum.size == 0:
        return 0.0, 255.0, False
    inv = fam.get("invert", False)
    if inv == "auto":
        inv = bool((lum > lum.mean()).mean() < 0.4)
    if inv:
        lum = 255.0 - lum
    if fam.get("levels") or fam.get("percentile"):
        lo, hi = np.percentile(lum, [10, 70])
    else:
        lo, hi = lum.min(), lum.max()
    return float(lo), float(hi), inv


def tile_maps(rgba, fam, metal, sides, norm=None):
    """Return (_s, _n) uint8 RGBA arrays for one square tile.

    norm: a shared tone() for CTM units and their base texture. Without it the tile
    is normalized alone and tiles with itself, so normals wrap round its edges.
    """
    h, t = tile_height(rgba, fam, sides, norm)
    return encode(h, t, fam, metal, wrap=norm is None)


def tile_height(rgba, fam, sides, norm=None):
    """(height, brightness) for one square tile, both 0-1; see tile_maps."""
    size = rgba.shape[0]
    scale = size / 16.0
    lo, hi, inv = norm or tone([rgba], fam)
    lum = luma(rgba)
    if inv:
        lum = 255.0 - lum
    stretched = fam.get("levels") or fam.get("percentile")
    if stretched:
        t = np.clip((lum - lo) / max(hi - lo, 8.0), 0, 1)
        if fam.get("levels"):
            t = np.round(t * (fam["levels"] - 1)) / (fam["levels"] - 1)
    else:
        t = (lum - lo) * min(1.0 / max(hi - lo, 1.0), MAX_STRETCH / 255.0)
    img = Image.fromarray(np.clip(t * 255, 0, 255).astype(np.uint8), "L")
    blur = ImageFilter.GaussianBlur(scale * fam.get("blur", 1.0))
    h = np.asarray(img.filter(blur), np.float32) / 255.0
    if norm is None:
        h += 1.0 - h.max()  # the highest texel sits on the block face, not below it
    else:  # one offset for the whole set, or neighbouring units step at the seam
        top = 1.0 if stretched else min(1.0, (hi - lo) * MAX_STRETCH / 255.0)
        h = np.clip(h + 1.0 - top, 0, 1)

    ramp = edge_ramp(size, sides, fam["edge_px"] * scale)
    if fam["edge"] == "groove":
        h = np.minimum(h, ramp)
    elif fam["edge"] == "rim":
        h = np.maximum(h * 0.8, 1.0 - ramp)
    return h, t


def encode(h, t, fam, metal, wrap=True):
    """(_s, _n) from a height map h (1 = block face) and brightness t, both 0-1."""
    size = h.shape[0]
    if wrap:
        dx = np.roll(h, -1, 1) - np.roll(h, 1, 1)
        dy = np.roll(h, -1, 0) - np.roll(h, 1, 0)
    else:  # a CTM unit's neighbours are other units, so its edge texels carry on
        hp = np.pad(h, 1, mode="edge")
        dx = hp[1:-1, 2:] - hp[1:-1, :-2]
        dy = hp[2:, 1:-1] - hp[:-2, 1:-1]
    # labPBR normals are DirectX style: green points down the image (POM v2 flipped it)
    nx, ny = -dx * fam["normal"] * 2, -dy * fam["normal"] * 2
    ln = np.sqrt(nx * nx + ny * ny + 1)
    cavity = np.clip((0.3 - h) / 0.3, 0, 1)
    n = np.empty((size, size, 4), np.float32)
    n[..., 0] = (nx / ln * 0.5 + 0.5) * 255
    n[..., 1] = (ny / ln * 0.5 + 0.5) * 255
    n[..., 2] = 255 - fam["ao"] * cavity  # labPBR blue is AO, 255 = none
    n[..., 3] = 255 - fam["depth"] * 254 * (1 - h)  # alpha 0 turns POM off in Eclipse

    s = np.empty((size, size, 4), np.float32)
    s[..., 0] = fam["smooth"][0] + (fam["smooth"][1] - fam["smooth"][0]) * (0.5 * t + 0.5 * h)
    s[..., 1] = metal if fam["f0"] == "metal" else fam["f0"]
    s[..., 2] = fam["porosity"]
    s[..., 3] = 255  # no glow
    return (np.clip(s.round(), 0, 255).astype(np.uint8),
            np.clip(n.round(), 0, 255).astype(np.uint8))


def frames(rgba):
    """Square tiles of a texture: animation frames stack vertically."""
    w = rgba.shape[1]
    return [rgba[i:i + w] for i in range(0, rgba.shape[0] - w + 1, w)]


def overlay_height(rgba, levels):
    """Height for one cutout overlay frame: dark parts sink in steps, holes on top."""
    opaque = rgba[..., 3] > 0
    if not opaque.any():
        return None
    lum = rgba[..., :3].astype(np.float32) @ np.array([0.299, 0.587, 0.114], np.float32)
    # Percentiles, not min/max: the bezel is dark grey and the screen black, and a few
    # white highlights would otherwise put both on the bottom level.
    lo, hi = np.percentile(lum[opaque], [10, 70])
    t = np.clip((lum - lo) / max(hi - lo, 8.0), 0, 1)
    t = np.round(t * (levels - 1)) / (levels - 1)  # flat plateaus read as inset panels
    h = np.where(opaque, t, 1.0).astype(np.float32)
    h = np.where(opaque, h + 1.0 - h[opaque].max(), 1.0)
    return h.astype(np.float32)


def chunk_height(rgba, _levels=None):
    """Height for GT ore chunks: chunks on the face, holes at the bottom.

    The opposite of overlays: a ray entering a hole meets the chunk's side, so under
    POM a chunk shows a wall on its far side and reads as standing proud of the stone.
    The holes themselves are discarded, so the stone quad shows through as usual.
    """
    opaque = rgba[..., 3] > 0
    if not opaque.any():
        return None
    lum = luma(rgba)
    lo, hi = np.percentile(lum[opaque], [5, 95])
    t = np.clip((lum - lo) / max(hi - lo, 8.0), 0, 1)
    return np.where(opaque, 0.75 + 0.25 * t, 0.0).astype(np.float32)


def ore_block_height(rgba):
    """Height for a full ore texture: chunks on the face, the stone round them sunk.

    Chunks are the texels furthest in colour from the texture's median, the stone.
    """
    rgb = rgba[..., :3].astype(np.float32)
    dist = np.linalg.norm(rgb - np.median(rgb.reshape(-1, 3), 0), axis=-1)
    chunk = dist > max(float(np.percentile(dist, 70)), 40.0)
    lum = luma(rgba)
    lo, hi = np.percentile(lum, [5, 95])
    t = np.clip((lum - lo) / max(hi - lo, 8.0), 0, 1)
    h = np.where(chunk, 0.85 + 0.15 * t, 0.2 + 0.3 * t)
    img = Image.fromarray(np.clip(h * 255, 0, 255).astype(np.uint8), "L")
    h = np.asarray(img.filter(ImageFilter.GaussianBlur(rgba.shape[1] / 32.0)), np.float32)
    h /= 255.0
    return h + 1.0 - h.max()


def ore_block_maps(rgba, fam, metal):
    out = []
    for f in frames(rgba):
        h = ore_block_height(f)
        out.append(encode(h, h, fam, metal))
    return np.concatenate([s for s, _ in out]), np.concatenate([n for _, n in out])


def overlay_maps(src, path, rgba, fam, metal, heights, base=None, height=overlay_height):
    """Maps for a cutout layer, with the height of its base layer.

    The _ACTIVE, _PAUSED and _GLOW layers of a GT overlay sit where the base does, so
    they take its height (first frame, scaled to fit); otherwise lit parts float off
    the panel under POM. base defaults to that GT naming. Returns (None, None) for a
    glow layer whose base is missing, and for a fully see-through texture.
    """
    base = base or LAYER.sub("", path[:-4]) + ".png"
    if base not in heights:
        b = decode(src.get(base)) if base in src.index else None
        ok = b is not None and b.shape[1] >= 4 and b.shape[0] % b.shape[1] == 0
        heights[base] = height(b[:b.shape[1]], fam.get("levels", 4)) if ok else None
    h = heights[base]
    if h is None and GLOW_LAYER.search(path[:-4]):
        return None, None
    out = []
    for f in frames(rgba):
        fh = h if h is not None else height(f, fam.get("levels", 4))
        if fh is None:
            return None, None
        if fh.shape != f.shape[:2]:
            fh = np.asarray(Image.fromarray(fh, "F").resize(f.shape[1::-1], Image.NEAREST))
        out.append(encode(fh, fh, fam, metal))
    return np.concatenate([s for s, _ in out]), np.concatenate([n for _, n in out])


def twin_maps(src, rgba, fam, metal, heights, base):
    """Maps for a full texture swapped in while a machine runs (GT's _ACTIVE faces).

    It takes the idle texture's height, so the face doesn't change depth when the
    machine starts; only the material follows its own brightness.
    """
    b = decode(src.get(base))
    if b is None or b.shape[1] < 4 or b.shape[0] % b.shape[1]:
        return plain_maps(rgba, fam, metal)
    b = b[:b.shape[1]]
    if base not in heights:
        heights[base] = tile_height(b, fam, "lrtb")[0]
    norm = tone([b], fam)
    out = []
    for f in frames(rgba):
        h = heights[base]
        if h.shape != f.shape[:2]:
            h = np.asarray(Image.fromarray(h, "F").resize(f.shape[1::-1], Image.NEAREST))
        out.append(encode(h, tile_height(f, fam, "lrtb", norm)[1], fam, metal))
    return np.concatenate([s for s, _ in out]), np.concatenate([n for _, n in out])


def chest_maps(rgba, ref, fams, kind, metal):
    """Maps for an Iron Chests model skin: frame on the face, wood panels sunk.

    A UV skin, not a tile: transparent texels are unused, so they aren't holes and
    there are no plate edges. Wood is where the skin matches the iron chest's own
    brown texels, so a copper or gold frame isn't taken for wood.
    """
    fam = dict(fams[CHEST_TRIM.get(kind, "chest")], edge="none")
    opaque = rgba[..., 3] > 0
    solid = rgba.copy()
    solid[..., 3] = 255
    wood = np.zeros(opaque.shape, bool)
    if ref is not None and ref.shape == rgba.shape:
        r, g, b = (ref[..., i].astype(int) for i in range(3))
        brown = (r > g) & (g > b) & (r - b > 30)
        wood = opaque & brown & (rgba[..., :3] == ref[..., :3]).all(-1)
    if not wood.any():  # one material throughout: obsidian, crystal, dirt, dark steel
        # tile_height scales blur to a 16 px face; a 64 px skin has 1 px detail
        fam = dict(fam, blur=0.25 * fam.get("blur", 1.0))
        h, t = tile_height(solid, fam, "", tone([rgba], fam))
        return encode(h, t, fam, metal)
    lum = luma(rgba)
    w = lum[wood]
    grain = np.clip((lum - w.min()) / max(float(np.ptp(w)), 8.0), 0, 1)
    h = np.where(wood, 0.45 + 0.25 * grain, 1.0).astype(np.float32)
    img = Image.fromarray(np.clip(h * 255, 0, 255).astype(np.uint8), "L")
    h = np.asarray(img.filter(ImageFilter.GaussianBlur(0.5)), np.float32) / 255.0
    h = np.where(wood, np.minimum(h, 0.7), np.maximum(h, 0.9))  # keep the frame's step
    s, n = encode(h, h, fam, metal)
    s_wood, _ = encode(h, grain, fams["wood"], metal)
    s[wood] = s_wood[wood]
    return s, n


def plain_maps(rgba, fam, metal, norm=None):
    out = [tile_maps(f, fam, metal, "lrtb", norm) for f in frames(rgba)]
    return np.concatenate([s for s, _ in out]), np.concatenate([n for _, n in out])


# MyCTMLib compact sheet units, per CtmIconManager and Textures.fillCompactIndices:
# fully connected, up/down connected, left/right connected, inner corners.
UNIT_SIDES = ("", "lr", "tb", "c")


def sheet_maps(rgba, fam, metal, stepped=False, norm=None):
    """Maps for a compact sheet, laid out like MyCTMLib's padded 2x2 sprite.

    stepped: a cutout sheet gets overlay_height per unit, like its base texture.
    norm: the tone() shared with the base texture; by default the sheet's own.
    """
    norm = norm or tone([rgba], fam)
    w = rgba.shape[1]
    unit = w // 2
    cell = unit + PADDING * 2
    s_out, n_out = [], []
    for frame in [rgba[i:i + w] for i in range(0, rgba.shape[0] - w + 1, w)]:
        s_sheet = np.zeros((cell * 2, cell * 2, 4), np.uint8)
        n_sheet = np.zeros((cell * 2, cell * 2, 4), np.uint8)
        for u in range(4):
            cx, cy = u % 2, u // 2
            tile = frame[cy * unit:(cy + 1) * unit, cx * unit:(cx + 1) * unit]
            if stepped:
                h = overlay_height(tile, fam.get("levels", 4))
                if h is None:
                    h = np.ones(tile.shape[:2], np.float32)
                s, n = encode(h, h, fam, metal, wrap=False)
            else:
                s, n = tile_maps(tile, fam, metal, UNIT_SIDES[u], norm)
            pad = ((PADDING, PADDING), (PADDING, PADDING), (0, 0))
            y0, x0 = cy * cell, cx * cell
            s_sheet[y0:y0 + cell, x0:x0 + cell] = np.pad(s, pad, mode="edge")
            n_sheet[y0:y0 + cell, x0:x0 + cell] = np.pad(n, pad, mode="edge")
        s_out.append(s_sheet)
        n_out.append(n_sheet)
    return np.concatenate(s_out), np.concatenate(n_out)

#-- Sources


class Sources:
    """Mod jars, then the enabled packs; get() returns the top copy of a path."""

    def __init__(self, mc):
        self.mc = mc
        self.zips = []  # (name, ZipFile, is_pack), lowest priority first
        for jar in sorted((mc / "mods").glob("*.jar")):
            self.open(jar, False)
        opts = (mc / "options.txt").read_text(errors="ignore").splitlines()
        line = next((x for x in opts if x.startswith("resourcePacks:")), "resourcePacks:[]")
        self.enabled = json.loads(line.split(":", 1)[1])
        for name in self.enabled:
            if name in (PACK_NAME, GROUND_PACK, EMISSIVE_PACK) or name.startswith(REPLACED):
                continue
            path = mc / "resourcepacks" / name
            if path.is_file():
                self.open(path, True)
        self.index = {}
        for i, (_, z, _) in enumerate(self.zips):
            for n in z.namelist():
                self.index[n] = i  # later wins

    def open(self, path, is_pack):
        try:
            self.zips.append((path.name, zipfile.ZipFile(path), is_pack))
        except zipfile.BadZipFile:
            pass

    def get(self, path):
        i = self.index.get(path)
        return None if i is None else self.zips[i][1].read(path)

    def from_pack(self, path):
        i = self.index.get(path)
        return i is not None and self.zips[i][2]


def decode(raw):
    try:
        return np.asarray(Image.open(io.BytesIO(raw)).convert("RGBA"))
    except Exception:
        return None


def png(arr):
    buf = io.BytesIO()
    Image.fromarray(arr, "RGBA").save(buf, "PNG", optimize=True)
    return buf.getvalue()


def compact_sheets(src):
    """{sheet path: base texture path}, from the top myctmlib .mcmeta of each texture."""
    sheets = {}
    for path in list(src.index):
        if not path.endswith(".png.mcmeta") or not src.from_pack(path):
            continue
        try:
            meta = json.loads(src.get(path).decode("utf-8", "ignore"))
        except (ValueError, AttributeError):
            continue
        ctm = meta.get("myctmlib") if isinstance(meta, dict) else None
        if not ctm or not ctm.get("connection") or ctm.get("method", "compact") != "compact":
            continue
        domain, _, rel = ctm["connection"].partition(":")
        if not rel:
            domain, rel = "minecraft", domain
        sheets["assets/%s/textures/blocks/%s.png" % (domain.lower(), rel)] = path[:-7]
    return sheets


def ctm_pairs(src, sheets):
    """{texture: its CTM partner}, both ways: MyCTMLib sheets and Chisel's X-ctm.png.

    A connected face draws its outer corners from the base texture and the rest from
    the sheet, so the two need the same material, glow and POM or the corners show.
    """
    pairs = {}
    for sheet, base in sheets.items():
        if base in src.index and sheet in src.index:
            pairs[sheet], pairs[base] = base, sheet
    for path in src.index:
        if path.endswith("-ctm.png") and path[:-8] + ".png" in src.index:
            pairs[path], pairs[path[:-8] + ".png"] = path[:-8] + ".png", path
    return pairs


def glow_level(src, path):
    """The hand-made glow of path as one level, if it covers most of the texture."""
    raw = src.get(path[:-4] + "_s.png")
    arr = decode(raw) if raw else None
    if arr is None:
        return None
    a = arr[..., 3]
    lit = (a > 0) & (a < 255)
    return int(np.median(a[lit])) if lit.mean() > 0.5 else None


def match_material(base_s, sheet_s):
    """base_s with the sheet's average smoothness and its F0, glow kept.

    F0 is copied, not shifted: a shift could land between dielectric and metal codes.
    """
    out = base_s.astype(np.float32)
    out[..., 0] += sheet_s[..., 0].mean() - out[..., 0].mean()
    out[..., 1] = np.median(sheet_s[..., 1])
    return np.clip(out.round(), 0, 255).astype(np.uint8)


def pair_fix(src, base, sheet):
    """A matched _s for a base whose hand-made _s disagrees with its sheet's, or None."""
    b, s = (decode(src.get(p[:-4] + "_s.png")) for p in (base, sheet))
    if b is None or s is None:
        return None
    if (abs(float(b[..., 0].mean()) - float(s[..., 0].mean())) <= 30
            and np.median(b[..., 1]) == np.median(s[..., 1])):
        return None
    return match_material(b, s)


def glow_alpha(src, path, shape, sheet):
    """Glow channel of the hand-made _s for path, resized to shape, or None."""
    raw = src.get(path[:-4] + "_s.png")
    arr = decode(raw) if raw else None
    if arr is None:
        return None
    a = arr[..., 3]
    if not ((a > 0) & (a < 255)).any():
        return None
    if a.shape != shape:
        if sheet:  # a raw-layout sheet map can't be scaled onto the padded layout
            return None
        a = np.asarray(Image.fromarray(a, "L").resize(shape[::-1], Image.NEAREST))
    return a

#-- Build


def build(mc, picks, dry_run, sample_dir):
    fams = {k: dict(v, **picks.get(k, {})) for k, v in DEFAULTS.items()}
    src = Sources(mc)
    sheets = compact_sheets(src)
    counts = Counter()
    entries = {}
    ground = {}  # GROUND_PACK's maps
    samples = []
    heights = {}  # base layer path -> height, shared by its _ACTIVE, _GLOW, _OVERLAY
    twin_heights = {}  # the same for full _ACTIVE textures
    pairs = ctm_pairs(src, sheets)
    for path in sorted(src.index):
        m = TEXTURE.match(path)
        if not m or m.group(2).endswith(MAP_SUFFIX):
            continue
        key = ("%s/%s" % m.groups()).lower()
        chest = CHEST.search(key)
        if chest:
            rgba = decode(src.get(path))
            if rgba is None or rgba.shape[0] != rgba.shape[1]:
                counts["bad-size"] += 1
                continue
            ref = decode(src.get(CHEST_REF)) if CHEST_REF in src.index else None
            s, n = chest_maps(rgba, ref, fams, chest.group(1), metal_code(key))
            counts["chest"] += 1
            if sample_dir and len(samples) < 400 and SAMPLE.search(key):
                samples.append((key, rgba, s, n, False))
            if not dry_run:
                entries[path[:-4] + "_s.png"] = png(s)
                entries[path[:-4] + "_n.png"] = png(n)
            continue
        sheet = path in sheets
        # A CTM sheet follows its base texture's rules, so both get the same maps
        partner = pairs.get(path)
        is_ctm = partner is not None and (sheet or path.endswith("-ctm.png"))
        akey = TEXTURE.match(partner).group(2).lower() if is_ctm else m.group(2).lower()
        akey = "%s/%s" % (m.group(1).lower(), akey)
        layer = None  # a cutout drawn as its own quad: (base path, height function)
        twin = None  # the idle texture an _ACTIVE face takes its height from
        ore = ORE.search(akey)
        if OVERLAY.search(akey):
            family, layer = "overlay", (None, overlay_height)
        elif ore:
            base = re.sub(r"_overlay$", "", path[:-4], flags=re.I) + ".png"
            family, layer = "ore", (base, chunk_height)
        elif COIL.search(akey):
            family = "coil"
        elif PIPE.search(akey) or WIRE.search(akey):
            family = "pipe"
        elif CABLE.search(akey):  # glass fibre stays see-through
            family = None if "glass" in akey else "detail"
        else:
            base = ACTIVE.sub(r"\1", path[:-4]) + ".png"
            if base != path and base in src.index:
                twin = base
            family = classify(ACTIVE.sub(r"\1", akey))
            if family in ("stone", "sand", "default", "polished") and ORE_BLOCK.search(
                    akey.rsplit("/", 1)[-1]):
                family = "ore_block"
        if family is None:
            counts["skip"] += 1
            continue
        overlay = family == "overlay"
        own_hand = src.from_pack(path[:-4] + "_s.png")
        # A pair counts as hand-made only if both halves are; otherwise both generate
        def both(sfx):
            return src.from_pack(path[:-4] + sfx) and (
                partner is None or src.from_pack(partner[:-4] + sfx))
        handmade, hand_n = both("_s.png"), both("_n.png")
        if handmade and partner and not is_ctm and not dry_run:
            fixed = pair_fix(src, path, partner)
            if fixed is not None:  # Neon's own base and sheet disagree; follow the sheet
                entries[path[:-4] + "_s.png"] = png(fixed)
                counts["ctm-matched"] += 1
        # keep_s: the hand-made _s keeps its glow and tuning, only _n is generated
        keep_s = handmade and family in ("overlay", "ore", "coil", "ore_block")
        # Anything without a family of its own gets detail's depth; a hand-made _s stays
        if family in KEEP_HANDMADE and handmade:
            if hand_n or FLAT.search(key):
                counts["kept"] += 1
                continue
            family, keep_s = "detail", True
        elif family == "default":
            family = "detail"
        if keep_s and hand_n:
            counts["kept"] += 1
            continue
        rgba = decode(src.get(path))
        if rgba is None or rgba.shape[0] % rgba.shape[1] or rgba.shape[1] < 4:
            counts["bad-size"] += 1
            continue
        fam = fams[family]
        metal = metal_code(akey)
        if ore and ore.group(1) not in METAL_SETS:
            fam = dict(fam, f0=fam["f0_gem"])
        if partner and not (sheet or partner in sheets):
            fam = dict(fam, edge="none")  # Chisel's sheet holds block edges mid-tile
        if CTM_PIECE.search(akey):
            fam = dict(fam, edge="none")
        cutout = rgba[..., 3].min() < 255
        stepped = layer is None and cutout and (
            family == "coil" or bool(CUTOUT_DEPTH.search(akey)))
        if stepped:
            d = fams["detail"]
            fam = dict(fam, normal=max(fam["normal"], d["normal"]),
                       depth=max(fam["depth"], d["depth"]), levels=d["levels"])
            if not sheet:
                layer = (path, overlay_height)
        if layer:
            s, n = overlay_maps(src, path, rgba, fam, metal, heights, *layer)
            if n is None:
                counts["empty-layer"] += 1  # e.g. GT's fully transparent placeholders
                continue
            if not overlay:
                counts["cutout-" + family] += 1
        elif twin and not (cutout or sheet):
            s, n = twin_maps(src, rgba, fam, metal, twin_heights, twin)
            counts["twin"] += 1
        else:
            if cutout and not stepped:  # cutout: keep the material, no POM via holes
                fam = dict(fam, depth=0.0, edge="none")
                counts["see-through"] += 1
            norm = None  # a CTM pair shares one brightness range, so heights meet
            other = decode(src.get(partner)) if partner else None
            if other is not None and other.shape[1] >= 4:
                norm = tone([rgba[:rgba.shape[1]], other[:other.shape[1]]], fam)
            if sheet:
                s, n = sheet_maps(rgba, fam, metal, stepped, norm)
            elif family == "ore_block" and not cutout:
                s, n = ore_block_maps(rgba, fam, metal)
            else:
                s, n = plain_maps(rgba, fam, metal, norm)
        if not overlay:
            glow = glow_alpha(src, path, s.shape[:2], sheet) if own_hand else None
            if glow is None and is_ctm:  # the base's glow, when it covers the texture
                level = glow_level(src, partner)
                glow = None if level is None else np.full(s.shape[:2], level, np.uint8)
            if glow is not None:
                s[..., 3] = glow
                counts["glow-kept"] += 1
        counts[("ctm-" if sheet else "") + family] += 1
        if sample_dir and len(samples) < 400 and SAMPLE.search(key):
            samples.append((key, rgba, s, n, sheet))
        if family == "sand" and not (cutout or sheet) and GROUND.search(key):
            gs, gn = plain_maps(rgba, fams["ground"], metal)
            counts["ground"] += 1
            if sample_dir and len(samples) < 400 and SAMPLE.search(key):
                samples.append((key + " (ground)", rgba, gs, gn, False))
            if not dry_run:
                ground[path[:-4] + "_s.png"] = png(gs)
                ground[path[:-4] + "_n.png"] = png(gn)
        if dry_run:
            continue
        # Overlay glow layers need only the height
        if not (keep_s or overlay and GLOW_LAYER.search(path[:-4])):
            entries[path[:-4] + "_s.png"] = png(s)
        if fam["normal"] > 0 or fam["depth"] > 0:
            entries[path[:-4] + "_n.png"] = png(n)
        meta = src.get(path + ".mcmeta")
        if meta and b"animation" in meta:
            for suffix in MAP_SUFFIX:
                if path[:-4] + suffix + ".png" in entries:
                    entries[path[:-4] + suffix + ".png.mcmeta"] = meta

    # The fringe drawn over grass_side takes its height, or it floats off the dirt
    base = GRASS_OVERLAY.replace("_overlay", "")
    if not dry_run and base[:-4] + "_n.png" in ground and GRASS_OVERLAY in src.index:
        rgba = decode(src.get(GRASS_OVERLAY))
        fam = fams["ground"]
        s, n = overlay_maps(src, GRASS_OVERLAY, rgba, fam, METAL_FALLBACK, {}, base,
                            lambda b, _levels: tile_height(b, fam, "")[0])
        if n is not None:
            ground[GRASS_OVERLAY[:-4] + "_s.png"] = png(s)
            ground[GRASS_OVERLAY[:-4] + "_n.png"] = png(n)

    emissive = emissives(src, entries, fams, counts, sheets)
    print("counts", dict(sorted(counts.items())))
    gaps(mc, src, entries, dry_run)
    if sample_dir:
        contact_sheet(samples, sample_dir)
    if dry_run:
        return
    write_pack(mc, PACK_NAME, entries,
               "Generated labPBR materials for GTNH (Eclipse, Complementary)")
    write_pack(mc, GROUND_PACK, ground,
               "Deeper vanilla ground POM; above GTNH Materials, off to undo")
    write_pack(mc, EMISSIVE_PACK, emissive,
               "Emission for lit textures; above GTNH Materials, off to undo")


#-- Emission


def unlit_twin(src, path):
    """The unlit version of a lit texture (foo_on -> foo_off), or None."""
    stem = path[:-4]
    for rule, repl in UNLIT:
        for mt in reversed(list(rule.finditer(stem))):  # the last token, by its name
            twin = stem[:mt.start()] + repl + stem[mt.end():] + ".png"
            if twin != path and twin in src.index:
                return twin
    return None


def glow_mask(rgba, twin):
    """Where a lit texture glows: where it differs from its unlit twin, else the whole
    of a cutout layer, else its bright body (a lamp inside a dark frame)."""
    opaque = rgba[..., 3] > 0
    lum = luma(rgba)
    if twin is not None and twin.shape == rgba.shape:
        dist = np.linalg.norm(rgba[..., :3].astype(np.float32) - twin[..., :3], axis=-1)
        return opaque & (dist > 40) & (lum > luma(twin) + 10)
    if not opaque.all():
        return opaque
    return lum >= 0.6 * np.percentile(lum, 90)


def emission_map(src, path, rgba, base_s):
    """base_s with emission in its alpha where path lights up, or None if it doesn't."""
    twin_path = unlit_twin(src, path)
    twin = decode(src.get(twin_path)) if twin_path else None
    mask = glow_mask(rgba, twin)
    if mask.mean() < 0.005:
        return None
    lum = luma(rgba)
    lo, hi = np.percentile(lum[mask], [5, 95])
    if hi - lo < 16:  # one flat lit colour (a panel): all of it glows fully
        t = np.ones(lum.shape, np.float32)
    else:
        t = np.clip((lum - lo) / (hi - lo), 0, 1)
    alpha = np.where(mask, 60 + 180 * t, 255).astype(np.uint8)  # 255: no emission
    if alpha.shape != base_s.shape[:2]:
        alpha = np.asarray(Image.fromarray(alpha, "L").resize(
            base_s.shape[1::-1], Image.NEAREST))
    s = base_s.copy()
    s[..., 3] = np.where(alpha < 255, alpha, s[..., 3])
    return s


def ember_maps(rgba, base_s, sheet):
    """(albedo, _s) with rgba's dark bars repainted ember and glowing, or None.

    A compact sheet's _s is in MyCTMLib's padded 2x2 layout (see sheet_maps), so its
    glow is padded the same way; the albedo stays raw.
    """
    w = rgba.shape[1]
    if rgba.shape[0] != w:
        return None
    lum = luma(rgba)
    bars = (rgba[..., 3] > 0) & (lum <= EMBER_LUMA)
    edge = np.pad(bars, 1)  # a bar pixel has two bar neighbours; frame specks don't
    near = (edge[:-2, 1:-1].astype(int) + edge[2:, 1:-1] + edge[1:-1, :-2]
            + edge[1:-1, 2:])
    bars &= near >= 2
    if not bars.any():
        return None
    t = np.clip(lum / EMBER_LUMA, 0, 1)[..., None]
    ramp = np.array(EMBER[0], np.float32) + t * (np.array(EMBER[1], np.float32)
                                                 - np.array(EMBER[0], np.float32))
    albedo = rgba.copy()
    albedo[..., :3] = np.where(bars[..., None], ramp, rgba[..., :3]).round()
    glow = EMBER_GLOW[0] + (EMBER_GLOW[1] - EMBER_GLOW[0]) * t[..., 0]
    alpha = np.where(bars, glow, 255).astype(np.uint8)
    if sheet:
        unit = w // 2
        cell = unit + PADDING * 2
        padded = np.zeros((cell * 2, cell * 2), np.uint8)
        for u in range(4):
            cy, cx = divmod(u, 2)
            tile = alpha[cy * unit:(cy + 1) * unit, cx * unit:(cx + 1) * unit]
            padded[cy * cell:(cy + 1) * cell, cx * cell:(cx + 1) * cell] = np.pad(
                tile, PADDING, mode="edge")
        alpha = padded
    if alpha.shape != base_s.shape[:2]:
        if sheet:
            return None
        alpha = np.asarray(Image.fromarray(alpha, "L").resize(
            base_s.shape[1::-1], Image.NEAREST))
    s = base_s.copy()
    s[..., 3] = alpha
    return albedo, s


def emissives(src, entries, fams, counts, sheets):
    """{path: png} for lit textures without emission in any map they now have."""
    out = {}
    flat = fams["default"]
    for path in sorted(src.index):
        m = TEXTURE.match(path)
        if not m or m.group(2).endswith(MAP_SUFFIX):
            continue
        key = ("%s/%s" % m.groups()).lower()
        ember = FIREBOX.search(key)
        if not (ember or EMISSIVE.search(key) or unlit_twin(src, path)):
            continue
        rgba = decode(src.get(path))
        if rgba is None or rgba.shape[1] < 4 or rgba.shape[0] % rgba.shape[1]:
            continue
        sp = path[:-4] + "_s.png"
        raw = entries.get(sp) or (src.get(sp) if src.from_pack(sp) else None)
        base = decode(raw) if raw else None
        if ember:
            if base is None:
                continue
            made = ember_maps(rgba, base, path in sheets)
            if made is None:
                continue
            counts["emissive"] += 1
            out[path], out[sp] = png(made[0]), png(made[1])
            continue
        if base is None:  # e.g. GT _GLOW layers, which get no _s of their own
            base = np.empty(rgba.shape, np.uint8)
            base[...] = (flat["smooth"][1], flat["f0"], 0, 255)
        a = base[..., 3]
        if ((a > 0) & (a < 255)).mean() > 0.01:  # a pack already made it glow
            continue
        s = emission_map(src, path, rgba, base)
        if s is None:
            continue
        counts["emissive"] += 1
        out[sp] = png(s)
        meta = src.get(path + ".mcmeta")
        if meta and b"animation" in meta:
            out[sp + ".mcmeta"] = meta
    return out


def write_pack(mc, name, entries, description):
    out = mc / "resourcepacks" / name
    tmp = out.with_suffix(".zip.part")
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("pack.mcmeta", json.dumps({"pack": {
            "pack_format": 1, "description": description}}))
        for path, data in entries.items():
            z.writestr(path, data)
    tmp.replace(out)
    print("wrote", out, len(entries), "files")


def gaps(mc, src, entries, dry_run):
    """Maps the replaced packs had that this pack and the kept packs don't."""
    if dry_run:
        return
    missing = Counter()
    for name in sorted((mc / "resourcepacks").glob("*.zip")):
        if not name.name.startswith(REPLACED) or name.name not in src.enabled:
            continue
        with zipfile.ZipFile(name) as z:
            for n in z.namelist():
                if n.endswith(("_s.png", "_n.png")) and n not in entries and n not in src.index:
                    missing[n.split("/")[1]] += 1
    print("gaps by mod (kept on purpose: glass, glow, see-through)", dict(missing.most_common(15)))


SAMPLE = re.compile(
    r"minecraft/(planks_oak|stonebrick|sand|brick|iron_block)$"
    r"|machine_casing_(solid_steel|gearbox_steel|clean_stainlesssteel)(_ctm)?$"
    r"|chisel/marble/a1-stoneornamental-marblebrick|ztones/.*agon_ \(0\)"
    r"|basicmachines/(circuitassembler|assembler|macerator)/overlay_front(_active)?$"
    r"|materialicons/metallic/pipe(small|large|side)$|iconsets/overlay_(pipe_in|energy_in)$"
    r"|minecraft/(ladder|furnace_front_off|crafting_table_front|iron_ore)$"
    r"|iconsets/machine_coil_cupronickel(_background|_foreground)?$"
    r"|materialicons/(dull|diamond)/ore(_overlay)?$|ztones/sets/(agon|azur)/\w+_ \(1\)$"
    r"|chisel/factory/dots(-ctm)?$|chisel/stonebrick/largebricks$"
    r"|sciencenotleisure/meta_casing02/2(_ctm)?$|minecraft/(coal|diamond|redstone)_ore$"
    r"|iconsets/large_?turbine_new_?(active)?5$|controller/blockcontroller_blue$"
    r"|enderio/alloysmelterfront$|projectred/fabrication/icworkbench/side1$"
    r"|gtsr/critical/(turbine_stator__top|heat_grille__top)$|blockcoppercablei\.red$"
    r"|metallic/wire$|storagedrawers/drawers_spruce_front_1$|ic2/blockalloy$"
    r"|ironchest/model/(iron|gold|diamond|obsidian)chest$"
    r"|minecraft/(grass_top|grass_side|dirt|gravel|clay|soul_sand)$")


def contact_sheet(samples, out_dir):
    """One row per sample: albedo, smoothness, F0, normal, height (POM alpha)."""
    out_dir.mkdir(parents=True, exist_ok=True)
    cell = 128
    rows = []
    for key, rgba, s, n, sheet in samples:
        if sheet:  # show the albedo padded the same way, so the maps line up
            unit = rgba.shape[1] // 2
            rgba = rgba[:rgba.shape[1]]
            padded = np.zeros(s[:s.shape[1]].shape, np.uint8)
            c = unit + PADDING * 2
            for u in range(4):
                cx, cy = u % 2, u // 2
                tile = rgba[cy * unit:(cy + 1) * unit, cx * unit:(cx + 1) * unit]
                padded[cy * c:(cy + 1) * c, cx * c:(cx + 1) * c] = np.pad(
                    tile, ((PADDING, PADDING), (PADDING, PADDING), (0, 0)), mode="edge")
            rgba = padded
        w = rgba.shape[1]
        a, s1, n1 = rgba[:w], s[:s.shape[1]], n[:n.shape[1]]
        grey = lambda ch: np.dstack([ch, ch, ch, np.full_like(ch, 255)])
        tiles = [a, grey(s1[..., 0]), grey(s1[..., 1]),
                 np.dstack([n1[..., :2], np.full_like(n1[..., 0], 255), np.full_like(n1[..., 0], 255)]),
                 grey(n1[..., 3])]
        row = Image.new("RGBA", (cell * 5, cell), (30, 30, 30, 255))
        for i, t in enumerate(tiles):
            row.paste(Image.fromarray(np.ascontiguousarray(t), "RGBA").resize((cell, cell), Image.NEAREST),
                      (i * cell, 0))
        rows.append((key, row))
    sheet = Image.new("RGBA", (cell * 5, cell * len(rows)), (0, 0, 0, 255))
    for i, (_, row) in enumerate(rows):
        sheet.paste(row, (0, i * cell))
    sheet.save(out_dir / "materials-contact.png")
    (out_dir / "materials-contact.txt").write_text("\n".join(k for k, _ in rows) + "\n")
    print("contact sheet", out_dir / "materials-contact.png", len(rows), "rows")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("minecraft", type=Path, help="the instance's .minecraft folder")
    ap.add_argument("-n", "--dry-run", action="store_true", help="count, write nothing")
    ap.add_argument("--sample", type=Path, help="write a contact sheet PNG here")
    ap.add_argument("--picks", type=Path,
                    default=Path(__file__).with_name("materials-picks.json"))
    args = ap.parse_args()
    picks = json.loads(args.picks.read_text()) if args.picks.is_file() else {}
    if not (args.minecraft / "options.txt").is_file():
        sys.exit("%s has no options.txt" % args.minecraft)
    build(args.minecraft, picks, args.dry_run, args.sample)


if __name__ == "__main__":
    main()
