#!/usr/bin/env python3
"""Generate split LabPBR specular (_s) and PBR (_n) packs for GTO blocks.

Usage:
    nix-shell -p 'python3.withPackages(p: [p.pillow p.numpy])' --run \\
        "python3 -I <this file> <mods folder> [-n] [--replace] [-o <resourcepacks>]"

Reads every block texture under assets/*/textures/blocks?/ in the enabled mod jars
and resource packs (later wins), and writes three packs beside <mods folder>:
  Warpledge GT Specular.zip            _s maps: smoothness, F0, porosity, emission
  Warpledge GT PBR.zip                 _n maps: normals, AO, POM height (CTM has POM)
  Warpledge GT PBR (No CTM POM).zip    the _n maps with flat height on CTM pieces

Nothing from the jars or packs is copied, only generated maps and animation metadata.
Values are tuned for Complementary Unbound + Euphoria Patches + Supplemental Patches
in labPBR mode (RP_MODE=3), with POM active. Rerun after a GTO or mod update; tune the
tables below rather than the maps. 0.6.0/shaders.md explains the values.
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

PACK_FORMAT = 15
SPEC_PACK = "Warpledge GT Specular.zip"
PBR_PACK = "Warpledge GT PBR.zip"
FLAT_PACK = "Warpledge GT PBR (No CTM POM).zip"
GENERATED = (SPEC_PACK, PBR_PACK, FLAT_PACK)
TEXTURE = re.compile(r"^assets/([^/]+)/textures/(blocks?)/(.+)\.png$")
GT_NS = {"gtceu", "gtocore", "gtmthings", "ldlib"}

#-- Rules, matched against the path under textures/block/ (lower case)

EMISSIVE = re.compile(r"(?<![a-z])(emissive|bloom)(?![a-z])")
SKIP = re.compile(
    r"(?<![a-z])(sapling|saplings|leaves|leaf|flower|flowers|crop|crops|plant|plants"
    r"|vine|vines|fern|kelp|seagrass|mushroom|mushrooms|bush|petal|petals|sprout"
    r"|sprouts|coral|roots?|stems?|seeds?|torches?|flames?|portals?|liquids?|fluids?"
    r"|water|lava|gases?|molten|plasma|particles?|gui|screens?|monitors?|display|hud"
    r"|icons?|items?|bags?|bowls?|dishes|utensils?|obj|game)(?![a-z])"
)
STRUCTURAL = {
    "casing", "casings", "machine", "machines", "multiblock", "hatch", "hatches",
    "gearbox", "controller", "hull", "frame", "frames", "plated", "cover", "covers",
    "pipe", "pipes", "duct", "coil", "coils", "turbine", "rotor", "gear", "gears",
    "cable", "cables", "wire", "wires", "engine", "reactor", "generator", "generators",
    "boiler", "tank", "drum", "drums", "crate", "crates", "safe", "cell", "cells",
    "battery", "batteries", "capacitor", "core", "shell", "mechanical", "ceramic",
    "raw", "steelframe", "scaffold", "grating",
}
METAL_WORDS = {
    "iron", "gold", "copper", "bronze", "brass", "steel", "stainless", "aluminium",
    "aluminum", "titanium", "tungsten", "tungstensteel", "chrome", "chromium",
    "invar", "tin", "silver", "lead", "platinum", "nickel", "cobalt", "zinc",
    "osmium", "iridium", "naquadah", "neutronium", "tritanium", "durasteel",
    "manasteel", "terrasteel", "elementium", "enderium", "electrum", "constantan",
    "kanthal", "nichrome", "hssg", "hsse", "hsss", "ultimet", "stellite",
    "hastelloy", "inconel", "maraging", "infinity", "eternity", "bedrockium",
}
GLASS_RE = re.compile(r"(?<![a-z])(glass|panes?|window)(?![a-z])")
POLISHED_RE = re.compile(
    r"(?<![a-z])(polished|smooth|marble|quartz|purpur|prismarine|amethyst|crystals?"
    r"|gems?|ruby|sapphire|emerald|diamond|topaz|opal|jade|lapis|redstone|glowstone"
    r"|ice)(?![a-z])"
)
BRICK_RE = re.compile(r"bricks?|tiles?|tiled|mosaic")
CASING_RE = re.compile(r"steel|metal")
WOOD_RE = re.compile(r"wood|planks?|bark|timber")
WOOD_WORDS = {"log", "logs", "stripped", "bamboo"}
SAND_RE = re.compile(r"(?<![a-z])(sand(?!stone)|gravel|dirt|soil|clay|mud|snow|farmland|ground|grit)(?![a-z])")
MATTE_WORDS = {
    "wool", "wools", "carpet", "carpets", "cloth", "leather", "paper", "sponge",
    "cake", "food", "bed", "bale", "hay", "straw", "thatch", "moss", "padding",
    "foam",
}
STONE_RE = re.compile(
    r"(?<![a-z])(stone|cobble|cobblestone|rock|granite|diorite|andesite|basalt"
    r"|netherrack|obsidian|bedrock|concrete|sandstone|asphalt|blackstone|deepslate"
    r"|tuff|calcite|dripstone|terracotta|slate|limestone|coal|charcoal|claystone"
    r"|scoria)(?![a-z])"
)
LAMP_RE = re.compile(r"(?<![a-z])lamps?(?![a-z])")
PIPE_RE = re.compile(r"(?<![a-z])(pipes?|ducts?|wires?)(?![a-z])")
COIL_RE = re.compile(r"(?<![a-z])coils?(?![a-z])|coil_block")
CABLE_RE = re.compile(r"(?<![a-z])cables?(?![a-z])")
ORE_CHUNK = re.compile(r"^material_sets/[^/]+/ore(?:_small)?(?:_layer\d+)?$")
ORE_BLOCK = re.compile(r"(?<![a-z])ores?(?![a-z])|_ores?(?![a-z])|(?<![cmbt])ores?$")
# Dark frames or lattice over bright infill: darkness is height, not depth.
INVERT = re.compile(r"shoji|framed_sikkui")
LAYER = re.compile(r"(_active|_paused)?(_glow)?$", re.IGNORECASE)
CTM_PIECE = re.compile(r"/ctm/|-ctm(?:[_./]|$)|_ctm(?:[_./]|$)|-2x2(?:[_./]|$)")
GEM_SETS = {"diamond", "emerald", "lapis", "quartz", "opal", "netherstar", "flint",
            "lignite", "paper", "powder", "wood", "sand"}
METAL_SETS = {"dull", "metallic", "shiny", "rough", "radioactive", "spinel"}
# GT material icons, pipes and wires that are metal rather than their name's family.
METALS = (
    (re.compile(r"gold"), 231), (re.compile(r"alumin"), 232),
    (re.compile(r"chrome"), 233), (re.compile(r"copper|bronze|brass"), 234),
    (re.compile(r"lead"), 235), (re.compile(r"platinum"), 236),
    (re.compile(r"silver"), 237), (re.compile(r"(?<!wrought)iron(?!wood)"), 230),
)
METAL_FALLBACK = 230

#-- Family values; tune here, never the maps
# smooth: labPBR R range, dark pixels get the low end. f0: 0-229 dielectric, or "metal".
# porosity: B 0-64. normal: bump strength. depth: POM band as a share of the alpha
# range. ao: cavity darkening in _n blue. edge: groove/rim/none. invert: height from
# inverted brightness. levels/percentile/blur: stepped or stretched height shaping.
DEFAULTS = {
    "wood": {"smooth": [40, 80], "f0": 10, "porosity": 40, "normal": 0.35,
             "depth": 0.08, "ao": 0, "edge": "none", "edge_px": 0},
    "stone": {"smooth": [30, 70], "f0": 10, "porosity": 30, "normal": 0.45,
              "depth": 0.12, "ao": 40, "edge": "none", "edge_px": 0},
    "sand": {"smooth": [20, 50], "f0": 10, "porosity": 50, "normal": 0.35,
             "depth": 0.06, "ao": 0, "edge": "none", "edge_px": 0},
    "matte": {"smooth": [30, 80], "f0": 10, "porosity": 45, "normal": 0.35,
              "depth": 0.12, "ao": 30, "edge": "none", "edge_px": 0},
    "glass": {"smooth": [180, 220], "f0": 14, "porosity": 0, "normal": 0.25,
              "depth": 0.0, "ao": 30, "edge": "none", "edge_px": 0},
    "lamp": {"smooth": [170, 210], "f0": 14, "porosity": 0, "normal": 0.15,
             "depth": 0.0, "ao": 20, "edge": "none", "edge_px": 0},
    "brick": {"smooth": [40, 90], "f0": 10, "porosity": 25, "normal": 0.6,
              "depth": 0.5, "ao": 80, "edge": "none", "edge_px": 0, "invert": "auto",
              "levels": 3, "blur": 0.5},
    "casing": {"smooth": [120, 175], "f0": "metal", "porosity": 0, "normal": 0.7,
               "depth": 0.3, "ao": 80, "edge": "groove", "edge_px": 1.5},
    "overlay": {"smooth": [140, 190], "f0": "metal", "porosity": 0, "normal": 0.5,
                "depth": 0.3, "ao": 60, "edge": "none", "edge_px": 0, "levels": 4},
    "pipe": {"smooth": [130, 185], "f0": "metal", "porosity": 0, "normal": 0.6,
             "depth": 0.35, "ao": 70, "edge": "none", "edge_px": 0, "blur": 0.5},
    "polished": {"smooth": [170, 215], "f0": 14, "porosity": 0, "normal": 0.4,
                 "depth": 0.3, "ao": 40, "edge": "groove", "edge_px": 1.0,
                 "levels": 5, "blur": 0.5},
    "detail": {"smooth": [150, 190], "f0": 16, "porosity": 0, "normal": 0.45,
               "depth": 0.35, "ao": 40, "edge": "none", "edge_px": 0, "levels": 5,
               "blur": 0.5},
    "coil": {"smooth": [120, 175], "f0": "metal", "porosity": 0, "normal": 0.6,
             "depth": 0.25, "ao": 60, "edge": "none", "edge_px": 0, "blur": 0.5,
             "levels": 4},
    "ore": {"smooth": [90, 150], "f0": "metal", "f0_gem": 14, "porosity": 0,
            "normal": 1.2, "depth": 0.45, "ao": 0, "edge": "none", "edge_px": 0},
    "ore_block": {"smooth": [30, 120], "f0": 10, "porosity": 20, "normal": 0.9,
                  "depth": 0.5, "ao": 60, "edge": "none", "edge_px": 0},
}
MAX_STRETCH = 2.0


def metal_code(key):
    for rule, code in METALS:
        if rule.search(key):
            return code
    return METAL_FALLBACK


def words_of(rel):
    return set(re.split(r"[/_.\-]+", rel))


def is_emissive(rel):
    return bool(EMISSIVE.search(rel.lower()))


def is_structural(rel, words):
    return bool(words & STRUCTURAL) or rel.startswith(
        ("casings/", "machines/", "multiblock/", "coil/", "overlay/", "cover/",
         "generators/", "pipe/")
    )


def classify_family(ns, rel, words, structural):
    """Family for a base texture, or None to skip it."""
    rel = rel.lower()
    if SKIP.search(rel) and not structural:
        return None
    if GLASS_RE.search(rel):
        return "glass"
    if LAMP_RE.search(rel):
        return "lamp"
    if POLISHED_RE.search(rel):
        return "polished"
    if BRICK_RE.search(rel):
        return "brick"
    if (words & METAL_WORDS or words & STRUCTURAL or CASING_RE.search(rel)):
        return "casing"
    if WOOD_RE.search(rel) or words & WOOD_WORDS:
        return "wood"
    if SAND_RE.search(rel):
        return "sand"
    if words & MATTE_WORDS:
        return "matte"
    if STONE_RE.search(rel):
        return "stone"
    return "detail"


def family_for(ns, rel, words, structural):
    """GT metal/coil/pipe/material-set rules before the generic families."""
    rel_l = rel.lower()
    is_gt = ns.lower() in GT_NS
    if is_gt and (COIL_RE.search(rel_l) or rel_l.startswith(("coil/", "casings/coils/"))):
        return "coil"
    if (PIPE_RE.search(rel_l) or (is_gt and rel_l.startswith("pipe/"))
            or (is_gt and "wire" in words)):
        return "pipe"
    if CABLE_RE.search(rel_l):
        return "detail"
    if rel_l.startswith("material_sets/"):
        parts = rel_l.split("/")
        if len(parts) >= 3:
            setn, stem = parts[1], parts[-1]
            if stem.startswith(("block", "frame_gt", "raw_ore_block")):
                if setn == "glass":
                    return "glass"
                if setn == "wood":
                    return "wood"
                if setn in ("sand", "powder"):
                    return "sand"
                if setn == "paper":
                    return "matte"
                if setn in ("flint", "lignite"):
                    return "stone"
                if setn in GEM_SETS:
                    return "polished"
                return "casing"
    if rel_l.startswith("decoration/"):
        return "casing"
    return classify_family(ns, rel_l, words, structural)


#-- Sources


class Sources:
    """Mod jars, then enabled resource packs; get() returns the top copy of a path."""

    def __init__(self, mods):
        self.mods = mods
        self.zips = []  # (name, ZipFile, is_pack)
        for jar in sorted(mods.glob("*.jar")):
            self.open(jar, False)
        opts_path = mods.parent / "options.txt"
        self.enabled = []
        if opts_path.is_file():
            lines = opts_path.read_text(errors="ignore").splitlines()
            line = next((x for x in lines if x.startswith("resourcePacks:")),
                        "resourcePacks:[]")
            try:
                self.enabled = json.loads(line.split(":", 1)[1])
            except ValueError:
                self.enabled = []
            for name in self.enabled:
                if not name.startswith("file/"):
                    continue  # builtin/virtual packs (mod_resources, supplemental, etc.)
                base = name[5:]
                if base in GENERATED or base.startswith(("Warpledge GT PBR",
                                                          "Warpledge GT Specular")):
                    continue
                path = mods.parent / "resourcepacks" / base
                if path.is_file():
                    self.open(path, True)
        self.index = {}
        for i, (_, z, _) in enumerate(self.zips):
            for n in z.namelist():
                if not n.endswith("/"):
                    self.index[n] = i
        self.base_paths = sorted({
            n for name, z, is_pack in self.zips if not is_pack
            for n in z.namelist()
            if TEXTURE.match(n) and not re.search(r"_[sn]\.png$", n)
        })

    def open(self, path, is_pack):
        try:
            self.zips.append((path.name, zipfile.ZipFile(path), is_pack))
        except (OSError, zipfile.BadZipFile):
            pass

    def get(self, path):
        i = self.index.get(path)
        return None if i is None else self.zips[i][1].read(path)

    def meta(self, path):
        raw = self.get(path + ".mcmeta")
        if not raw:
            return None
        try:
            meta = json.loads(raw)
        except (ValueError, UnicodeDecodeError):
            return None
        return meta if isinstance(meta, dict) else None


def connection_path(conn):
    ns, path = conn.split(":", 1)
    for prefix, folder in (("block/", "block"), ("blocks/", "blocks")):
        if path.startswith(prefix):
            return f"assets/{ns}/textures/{folder}/{path[len(prefix):]}.png"
    if path.startswith("textures/"):
        return f"assets/{ns}/{path}.png"
    return f"assets/{ns}/textures/block/{path}.png"


def decode(raw):
    if not raw:
        return None
    try:
        im = Image.open(io.BytesIO(raw))
        im.load()
        return np.asarray(im.convert("RGBA"))
    except (OSError, ValueError, SyntaxError, Image.DecompressionBombError):
        return None


def png(arr):
    buf = io.BytesIO()
    Image.fromarray(np.ascontiguousarray(arr[:, :, :4]), "RGBA").save(
        buf, "PNG", optimize=True
    )
    return buf.getvalue()


#-- Map maths, on one square tile (a frame, a CTM tile or the whole texture)


def edge_ramp(size, sides, width):
    """0 at a bevelled edge, 1 from `width` px in. sides: l, r, t, b, or c."""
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
                    ramp = np.minimum(
                        ramp, np.clip(np.maximum(dx, dy) / width, 0, 1)
                    )
        else:
            ramp = np.minimum(ramp, np.clip(dist[side] / width, 0, 1))
    return ramp * ramp * (3 - 2 * ramp)


def luma(rgba):
    return rgba[..., :3].astype(np.float32) @ np.array([0.299, 0.587, 0.114], np.float32)


def tone(rgbas, fam):
    lum = np.concatenate([luma(a)[a[..., 3] > 0] for a in rgbas if a.size])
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


def tile_height(rgba, fam, sides, norm=None, wrap=True):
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
    if wrap:
        h += 1.0 - h.max()
    else:
        top = 1.0 if stretched else min(1.0, (hi - lo) * MAX_STRETCH / 255.0)
        h = np.clip(h + 1.0 - top, 0, 1)

    ramp = edge_ramp(size, sides, fam["edge_px"] * scale)
    if fam["edge"] == "groove":
        h = np.minimum(h, ramp)
    elif fam["edge"] == "rim":
        h = np.maximum(h * 0.8, 1.0 - ramp)
    return h, t


def encode(h, t, fam, metal, wrap=True, flat=False):
    size = h.shape[0]
    if wrap:
        dx = np.roll(h, -1, 1) - np.roll(h, 1, 1)
        dy = np.roll(h, -1, 0) - np.roll(h, 1, 0)
    else:
        hp = np.pad(h, 1, mode="edge")
        dx = hp[1:-1, 2:] - hp[1:-1, :-2]
        dy = hp[2:, 1:-1] - hp[:-2, 1:-1]
    # labPBR normals are DirectX style: green points down the image.
    nx, ny = -dx * fam["normal"] * 2, -dy * fam["normal"] * 2
    ln = np.sqrt(nx * nx + ny * ny + 1)
    cavity = np.clip((0.3 - h) / 0.3, 0, 1)
    n = np.empty((size, size, 4), np.float32)
    n[..., 0] = (nx / ln * 0.5 + 0.5) * 255
    n[..., 1] = (ny / ln * 0.5 + 0.5) * 255
    n[..., 2] = 255 - fam["ao"] * cavity  # labPBR blue is AO, 255 = none
    if flat or fam["depth"] <= 0:
        n[..., 3] = 255  # no POM
    else:
        n[..., 3] = 255 - fam["depth"] * 254 * (1 - h)

    s = np.empty((size, size, 4), np.float32)
    s[..., 0] = fam["smooth"][0] + (fam["smooth"][1] - fam["smooth"][0]) * (
        0.5 * t + 0.5 * h
    )
    s[..., 1] = metal if fam["f0"] == "metal" else fam["f0"]
    s[..., 2] = fam["porosity"]
    s[..., 3] = 255  # no glow
    return (np.clip(s.round(), 0, 255).astype(np.uint8),
            np.clip(n.round(), 0, 255).astype(np.uint8))


def frames(rgba):
    w = rgba.shape[1]
    return [rgba[i:i + w] for i in range(0, rgba.shape[0] - w + 1, w)]


def tile_maps(rgba, fam, metal, sides="lrtb", norm=None, wrap=True, flat=False):
    h, t = tile_height(rgba, fam, sides, norm, wrap)
    return encode(h, t, fam, metal, wrap=wrap, flat=flat)


def plain_maps(rgba, fam, metal, norm=None, wrap=True, flat=False):
    fs = frames(rgba)
    if norm is None and len(fs) > 1:
        norm = tone(fs, fam)
    out = [tile_maps(f, fam, metal, "lrtb", norm, wrap, flat) for f in fs]
    return np.concatenate([s for s, _ in out]), np.concatenate([n for _, n in out])


def overlay_height(rgba, levels):
    opaque = rgba[..., 3] > 0
    if not opaque.any():
        return None
    lum = luma(rgba)
    lo, hi = np.percentile(lum[opaque], [10, 70])
    t = np.clip((lum - lo) / max(hi - lo, 8.0), 0, 1)
    t = np.round(t * (levels - 1)) / (levels - 1)
    h = np.where(opaque, t, 1.0).astype(np.float32)
    h = np.where(opaque, h + 1.0 - h[opaque].max(), 1.0)
    return h.astype(np.float32)


def chunk_height(rgba, _levels=None):
    opaque = rgba[..., 3] > 0
    if not opaque.any():
        return None
    lum = luma(rgba)
    lo, hi = np.percentile(lum[opaque], [5, 95])
    t = np.clip((lum - lo) / max(hi - lo, 8.0), 0, 1)
    return np.where(opaque, 0.75 + 0.25 * t, 0.0).astype(np.float32)


def ore_block_height(rgba):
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


def overlay_maps(src, path, rgba, fam, metal, heights, base=None,
                 height=overlay_height, flat=True):
    base = base or LAYER.sub("", path[:-4]) + ".png"
    if base not in heights:
        b = decode(src.get(base)) if base in src.index else None
        ok = b is not None and b.shape[1] >= 4 and b.shape[0] % b.shape[1] == 0
        heights[base] = height(b[:b.shape[1]], fam.get("levels", 4)) if ok else None
    h = heights[base]
    out = []
    for f in frames(rgba):
        fh = h if h is not None else height(f, fam.get("levels", 4))
        if fh is None:
            return None, None
        if fh.shape != f.shape[:2]:
            fh = np.asarray(Image.fromarray(fh, "F").resize(f.shape[1::-1], Image.NEAREST))
        out.append(encode(fh, fh, fam, metal, flat=flat))
    return np.concatenate([s for s, _ in out]), np.concatenate([n for _, n in out])


def emission_map(rgba):
    a = rgba[..., 3].astype(np.uint16)
    vmax = rgba[..., :3].max(axis=2).astype(np.float32) / 255.0
    emit = 100 + (254 - 100) * vmax
    e = np.where(a > 0, np.maximum(1, (emit * a / 255.0).astype(np.uint16)), 0)
    out = np.zeros_like(rgba)
    out[..., 3] = e.astype(np.uint8)
    return out


def sheet_maps_ldlib(rgba, fam, metal, norm=None, flat=False):
    """Maps for an LDLib CTM sheet: 32x32, 4x4 grid of 8x8 pieces, no padding."""
    if rgba.shape[0] != rgba.shape[1] or rgba.shape[1] % 4:
        return plain_maps(rgba, fam, metal, norm=norm, wrap=False, flat=flat)
    w = rgba.shape[1]
    unit = w // 4
    norm = norm or tone(frames(rgba), fam)
    s_out, n_out = [], []
    for frame in frames(rgba):
        s_sheet = np.zeros((w, w, 4), np.uint8)
        n_sheet = np.zeros((w, w, 4), np.uint8)
        for row in range(4):
            for col in range(4):
                y0, x0 = row * unit, col * unit
                tile = frame[y0:y0 + unit, x0:x0 + unit]
                s, n = tile_maps(tile, fam, metal, "", norm, wrap=False, flat=flat)
                s_sheet[y0:y0 + unit, x0:x0 + unit] = s
                n_sheet[y0:y0 + unit, x0:x0 + unit] = n
        s_out.append(s_sheet)
        n_out.append(n_sheet)
    return np.concatenate(s_out), np.concatenate(n_out)


#-- Build


def size_ok(rgba):
    h, w = rgba.shape[:2]
    return (w >= 4 and w <= 512 and h >= w and h % w == 0 and h <= w * 256)


def anim_of(meta):
    if isinstance(meta, dict) and "animation" in meta:
        return meta["animation"]
    return None


def build(mods, dry_run, sample_dir):
    src = Sources(mods)
    fams = {k: dict(v) for k, v in DEFAULTS.items()}
    counts = Counter()
    files_s, files_n = {}, {}
    ctm_bases = set()  # paths without .png whose _n maps are flat in FLAT_PACK
    heights = {}
    samples_gt, samples_other = [], []
    sample_re = re.compile(
        r"(casing|machine|coil|ore|pipe|planks|stone|bricks|glass|lamp|tile)"
    )

    # LDLib connected textures: base .mcmeta points at a 32x32 sheet.
    ldl = {}
    sheets = set()
    for path in src.base_paths:
        meta = src.meta(path)
        if not meta:
            continue
        conn = meta.get("ldlib", {}).get("connection") if isinstance(
            meta.get("ldlib"), dict) else None
        if not conn:
            continue
        try:
            sheet = connection_path(conn)
        except ValueError:
            continue
        if sheet in src.index:
            ldl[path] = sheet
            sheets.add(sheet)

    def add_map(files, base, suffix, arr, anim):
        if dry_run:
            return
        files[base + suffix + ".png"] = png(arr)
        if anim is not None:
            files[base + suffix + ".png.mcmeta"] = json.dumps({"animation": anim})

    def note_sample(key, rgba, s, n, sheet=False):
        if not sample_dir or not sample_re.search(key):
            return
        target = samples_gt if key.startswith(("gtceu/", "gtocore/")) else samples_other
        if len(target) < (300 if target is samples_gt else 100):
            target.append((key, frames(rgba)[0], frames(s)[0], frames(n)[0], sheet))

    handled = set()

    #-- Connected textures (base and sheet share one tone/height scale)
    for base in sorted(ldl):
        sheet = ldl[base]
        m = TEXTURE.match(base)
        if not m:
            continue
        ns, _, rel = m.groups()
        rel_l = rel.lower()
        key = f"{ns.lower()}/{rel_l}"
        meta_b, meta_s = src.meta(base), src.meta(sheet)
        anim_b, anim_s = anim_of(meta_b), anim_of(meta_s)
        handled.add(base)
        handled.add(sheet)
        if is_emissive(rel_l):
            for p, anim in ((base, anim_b), (sheet, anim_s)):
                rgba = decode(src.get(p))
                if rgba is None or not rgba[..., 3].any():
                    counts["skipped, blank"] += 1
                    continue
                add_map(files_s, p[:-4], "_s", emission_map(rgba), anim)
                counts["emissive"] += 1
            continue

        rgba = decode(src.get(base))
        rgba_sheet = decode(src.get(sheet))
        if (rgba is None or rgba_sheet is None or not rgba[..., 3].any()
                or not size_ok(rgba) or not size_ok(rgba_sheet)):
            counts["skipped, bad-size"] += 1
            continue
        words = words_of(rel_l)
        structural = is_structural(rel_l, words)
        family = family_for(ns, rel, words, structural)
        if family is None:
            counts["skipped, rule"] += 1
            continue
        fam = dict(fams[family])
        if INVERT.search(rel_l):
            fam["invert"] = True
        metal = metal_code(key)
        norm = tone(frames(rgba) + frames(rgba_sheet), fam)
        base_cutout = rgba[..., 3].min() < 255
        base_fam = dict(fam)
        if base_cutout:
            base_fam.update(depth=0.0, edge="none")
        sheet_fam = dict(fam, edge="none")
        if rgba_sheet[..., 3].min() < 255:
            sheet_fam["depth"] = 0.0
        s_b, n_b = plain_maps(rgba, base_fam, metal, norm=norm, wrap=False)
        s_s, n_s = sheet_maps_ldlib(rgba_sheet, sheet_fam, metal, norm=norm)
        add_map(files_s, base[:-4], "_s", s_b, anim_b)
        add_map(files_n, base[:-4], "_n", n_b, anim_b)
        add_map(files_s, sheet[:-4], "_s", s_s, anim_s)
        add_map(files_n, sheet[:-4], "_n", n_s, anim_s)
        ctm_bases.update((base[:-4], sheet[:-4]))
        counts["ctm-" + family] += 1
        note_sample(key, rgba, s_b, n_b)

    #-- Every other base texture
    for path in src.base_paths:
        if path in handled or path in sheets:
            continue
        m = TEXTURE.match(path)
        if not m:
            continue
        ns, _, rel = m.groups()
        rel_l = rel.lower()
        key = f"{ns.lower()}/{rel_l}"
        is_gt = ns.lower() in GT_NS
        words = words_of(rel_l)
        structural = is_structural(rel_l, words)
        if re.search(r"(^|/)(obj|game|dim_markers)/", rel_l):
            counts["skipped, rule"] += 1
            continue
        meta = src.meta(path)
        anim = anim_of(meta)
        raw = src.get(path)
        rgba = decode(raw)
        if rgba is None:
            counts["skipped, bad-image"] += 1
            continue
        if not rgba[..., 3].any():
            counts["skipped, blank"] += 1
            continue
        if not size_ok(rgba):
            counts["skipped, bad-size"] += 1
            continue
        cutout = rgba[..., 3].min() < 255

        if is_emissive(rel_l):
            add_map(files_s, path[:-4], "_s", emission_map(rgba), anim)
            counts["emissive"] += 1
            continue

        # GT/GTO machine and lamp overlays: no POM height on cutout layers.
        gt_overlay = is_gt and (
            "overlay" in words or rel_l.startswith(("overlay/", "cover/", "generators/"))
            or any(p.startswith("overlay_") for p in rel_l.split("/"))
        )
        if gt_overlay:
            fam = dict(fams["overlay"])
            metal = metal_code(key)
            s, n = overlay_maps(src, path, rgba, fam, metal, heights, flat=True)
            if n is None:
                counts["skipped, empty-layer"] += 1
                continue
            add_map(files_s, path[:-4], "_s", s, anim)
            add_map(files_n, path[:-4], "_n", n, anim)
            counts["overlay"] += 1
            continue

        # GT ore chunks (cutout layers over stone) and their translucent extras.
        ore_m = ORE_CHUNK.match(rel_l) if is_gt else None
        if ore_m:
            ore_layer = bool(re.search(r"_layer\d+$", rel_l))
            family = "ore"
            fam = dict(fams[family])
            metal = metal_code(key)
            if rel_l.split("/")[1] in GEM_SETS:
                fam = dict(fam, f0=fam["f0_gem"])
            base = None
            if ore_layer:
                base = re.sub(r"_layer\d+", "", path[:-4]) + ".png"
            s, n = overlay_maps(src, path, rgba, fam, metal, heights, base=base,
                                height=chunk_height, flat=ore_layer)
            if n is None:
                counts["skipped, empty-layer"] += 1
                continue
            add_map(files_s, path[:-4], "_s", s, anim)
            add_map(files_n, path[:-4], "_n", n, anim)
            counts["ore-layer" if ore_layer else "ore"] += 1
            continue

        family = family_for(ns, rel_l, words, structural)
        if family is None:
            counts["skipped, rule"] += 1
            continue

        # Secondary cube-layer overlays follow their base's material, no POM.
        if rel_l.endswith("_secondary"):
            base_path = path[:-len("_secondary.png")] + ".png"
            if base_path in src.index:
                bm = TEXTURE.match(base_path)
                if bm:
                    bns, _, brel = bm.groups()
                    bwords = words_of(brel.lower())
                    bstruct = is_structural(brel.lower(), bwords)
                    bfam = family_for(bns, brel, bwords, bstruct)
                    if bfam:
                        family = bfam
            fam = dict(fams[family])
            metal = metal_code(key)
            s, n = overlay_maps(src, path, rgba, fam, metal, heights,
                                base=base_path, flat=True)
            if n is None:
                counts["skipped, empty-layer"] += 1
                continue
            add_map(files_s, path[:-4], "_s", s, anim)
            add_map(files_n, path[:-4], "_n", n, anim)
            counts["secondary"] += 1
            continue

        fam = dict(fams[family])
        if INVERT.search(rel_l):
            fam["invert"] = True
        metal = metal_code(key)
        stem = rel_l.rsplit("/", 1)[-1]
        if (family in ("stone", "sand", "polished")
                and ORE_BLOCK.search(stem) and "raw_ore" not in stem):
            family = "ore_block"
            fam = dict(fams[family])
            s, n = ore_block_maps(rgba, fam, metal)
            add_map(files_s, path[:-4], "_s", s, anim)
            add_map(files_n, path[:-4], "_n", n, anim)
            counts[family] += 1
            note_sample(key, rgba, s, n)
            continue

        if cutout and family not in ("glass", "lamp"):
            fam.update(depth=0.0, edge="none")
            counts["cutout"] += 1

        if cutout and rgba[..., 3].mean() / 255.0 < 0.12 and family == "detail":
            counts["skipped, sparse-cutout"] += 1
            continue

        s, n = plain_maps(rgba, fam, metal)
        add_map(files_s, path[:-4], "_s", s, anim)
        add_map(files_n, path[:-4], "_n", n, anim)
        counts[family] += 1
        note_sample(key, rgba, s, n)

    print("counts:", dict(sorted(counts.items())))
    if sample_dir:
        contact_sheet(samples_gt + samples_other, sample_dir)
    if dry_run:
        print(f"would write {SPEC_PACK}, {PBR_PACK} and {FLAT_PACK} in the resourcepacks folder")
        return counts, files_s, files_n, ctm_bases, dry_run
    return counts, files_s, files_n, ctm_bases, dry_run


def is_ctm_map(name, ctm_bases):
    if not name.endswith("_n.png"):
        return False
    base = name[:-len("_n.png")]
    return base in ctm_bases or bool(CTM_PIECE.search(name))


def write_zip(out, name, description, files):
    tmp = out / (name + ".part")
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("pack.mcmeta", json.dumps({"pack": {
            "pack_format": PACK_FORMAT, "description": description}}, indent=2))
        for path in sorted(files):
            z.writestr(path, files[path])
    tmp.replace(out / name)
    print(f"wrote {out / name} ({len(files)} files, "
          f"{(out / name).stat().st_size / 1048576:.1f} MiB)")


def write_packs(out, files_s, files_n, ctm_bases):
    out.mkdir(parents=True, exist_ok=True)
    write_zip(out, SPEC_PACK, "warpledge GT labPBR specular (_s)", files_s)
    write_zip(out, PBR_PACK, "warpledge GT labPBR PBR (_n, POM on CTM)", files_n)
    flat = {}
    changed = 0
    for name, data in files_n.items():
        if is_ctm_map(name, ctm_bases):
            arr = decode(data)
            if arr is not None:
                arr = arr.copy()
                arr[..., 3] = 255
                data = png(arr)
                changed += 1
        flat[name] = data
    write_zip(out, FLAT_PACK, "warpledge GT labPBR PBR (_n, no POM on CTM)", flat)
    print(f"flat CTM maps: {changed}")


def contact_sheet(samples, out_dir):
    if not samples:
        return
    out_dir.mkdir(parents=True, exist_ok=True)
    cell = 128
    rows = []
    for key, rgba, s, n, _sheet in samples:
        w = rgba.shape[0]
        a = rgba[:w]
        s1 = s[:s.shape[0]]
        n1 = n[:n.shape[0]]
        grey = lambda ch: np.dstack([ch, ch, ch, np.full_like(ch, 255)])
        tiles = [a, grey(s1[..., 0]), grey(s1[..., 1]),
                 np.dstack([n1[..., :2], np.full_like(n1[..., 0], 255),
                            np.full_like(n1[..., 0], 255)]),
                 grey(n1[..., 3])]
        row = Image.new("RGBA", (cell * 5, cell), (30, 30, 30, 255))
        for i, t in enumerate(tiles):
            row.paste(
                Image.fromarray(np.ascontiguousarray(t), "RGBA").resize(
                    (cell, cell), Image.NEAREST),
                (i * cell, 0),
            )
        rows.append((key, row))
    sheet = Image.new("RGBA", (cell * 5, cell * len(rows)), (0, 0, 0, 255))
    for i, (_, row) in enumerate(rows):
        sheet.paste(row, (0, i * cell))
    sheet.save(out_dir / "materials-contact.png")
    (out_dir / "materials-contact.txt").write_text(
        "\n".join(k for k, _ in rows) + "\n"
    )
    print("contact sheet", out_dir / "materials-contact.png", len(rows), "rows")


def main():
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("mods", type=Path, help="the instance's mods folder")
    p.add_argument("-n", "--dry-run", action="store_true", help="count, write nothing")
    p.add_argument("-o", "--out", type=Path,
                   help="resourcepacks folder (default: ../resourcepacks beside mods)")
    p.add_argument("--replace", action="store_true", help="overwrite existing packs")
    p.add_argument("--sample", type=Path, help="write a contact sheet PNG here")
    args = p.parse_args()
    mods = args.mods.expanduser().resolve()
    if not mods.is_dir():
        sys.exit(f"{mods} is not a folder")
    if not (mods.parent / "options.txt").is_file():
        sys.exit(f"{mods.parent} has no options.txt")
    out = args.out or (mods.parent / "resourcepacks")
    for name in GENERATED:
        if not args.dry_run and (out / name).exists() and not args.replace:
            sys.exit(f"{out / name} exists; pass --replace")
    _, files_s, files_n, ctm_bases, dry_run = build(mods, args.dry_run, args.sample)
    if dry_run:
        return
    write_packs(out, files_s, files_n, ctm_bases)


if __name__ == "__main__":
    main()
