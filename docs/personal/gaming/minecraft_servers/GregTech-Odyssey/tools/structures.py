#!/usr/bin/env python3
"""List the pack's structure sets and structures, and write Structurify's config.

Usage:
    python3 -I <this file> sets <instance>         every structure set and its spread
    python3 -I <this file> structures <instance>   every structure and its terrain fit
    python3 -I <this file> write <instance>        config/structurify.json (Prism closed)

An instance is a folder name under Prism's instances/ or a path, as for gto.py. The
scan reads the mods' jars, then the Open Loader packs (the Integrated reskins win
there), so it shows each set as the game loads it, before Structurify. `write` builds
the whole config from the tables below; rerun it after adding or updating a structure
mod, then test in staging. Structurify's in-game screen didn't save (2026-11-08), so
the tables here are the source. 0.6.0/structure-spacing.md explains the choices.
"""

import argparse
import json
import re
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import gto  # noqa: E402

#-- Tables

# Sets thinned by hand: (spacing, separation) in chunks. These win over the tiers.
SPREAD = {
    # 6x rarer than their own 32/8 and 32/12, like the most common tier
    "ae2:meteorite": (78, 20),
    "dungeoncrawl:dungeons": (78, 29),
    # Vanilla's bastions: Incendium overrides the set at 16/8; held at Jaden's old 27/4
    "minecraft:nether_complexes": (27, 4),
    # Nullscape already thins End cities from vanilla's 20/11; the tier would add 6x
    "minecraft:end_cities": (26, 18),
}
# How many times rarer a set gets than its own spread, by set id first, then by mod
# namespace; 1 keeps it. These win over the tiers.
RARITY = {
    # End Remastered's Old and Rogue eyes come from these temples' chest loot
    "betterdeserttemples:desert_temples": 1,
    "betterjungletemples:jungle_temples": 1,
    # Bosses and progression: findable at their own spread
    "dungeons_arise:major_structures": 1,
    # Filler that crowded biomes
    "dungeons_arise:minor_structures": 6,
    # Sunken Spires already spaces its ocean sets 64 to 250 chunks apart
    "joshie": 1,
}
# Tiers for every unlisted set by its own spacing: (below this spacing, rarity). 40
# and up stay. Dungeons Enhanced's grid sets use spacing with their offset as
# separation, so the low-spacing grids thin here too.
TIERS = [(30, 6), (40, 3)]
# Chunks a structure must keep from another before overlap prevention drops it
OVERLAP_PADDING = 1
# Sets that keep their own spread: small dungeons, mineshafts, the Nether fortress
# (blaze rods), and Ad Astra's planets (prefix).
KEEP = {
    "betterdungeons:small_dungeons", "betterdungeons:small_nether_dungeons",
    "bettermineshafts:mineshafts", "betterfortresses:fortress",
}
KEEP_PREFIX = ("ad_astra:",)
# Small or common structures left out of overlap prevention so they never cancel a
# large or rare one: everything in the KEEP sets above except the fortress, plus
# these vanilla ones. The stronghold is here so Eyes of Ender always resolve.
NO_OVERLAP_SETS = KEEP - {"betterfortresses:fortress"}
NO_OVERLAP = [
    "minecraft:mineshaft", "minecraft:mineshaft_mesa", "minecraft:stronghold",
    "minecraft:buried_treasure", "minecraft:nether_fossil",
] + [f"minecraft:ruined_portal{s}" for s in
     ("", "_desert", "_jungle", "_swamp", "_mountain", "_ocean", "_nether")]
# Mods whose structures never generate. Maid Spell's loot and mobs name Iron's Spells
# items, so they're off whenever Iron's isn't installed.
DISABLED_NAMESPACES = ["touhou_little_maid_spell"]
# Small Blimp's start piece is a 48-block ladder column (small_blimp_ladders_0) that
# Distant Horizons draws as a solid pillar. Disable it alone; other airships stay.
DISABLED_STRUCTURES = {"dungeons_arise:small_blimp"}
# Luki's Grand Capitals replaces the vanilla village and pillager outpost structures
# with land jigsaw builds. Enable Structurify's flatness check only for these, with
# AUTO tolerance; oceans, swamp huts, underground, ships, airships, spires and the
# rest stay exempt. A global check would cancel intended water and floating builds.
CLEAN_GROUND = {
    "minecraft:village_desert", "minecraft:village_plains",
    "minecraft:village_savanna", "minecraft:village_snowy",
    "minecraft:village_taiga", "minecraft:pillager_outpost",
}

#-- Scan

SET_RX = re.compile(r"data/([^/]+)/worldgen/structure_set/(.+)\.json$")
STRUCT_RX = re.compile(r"data/([^/]+)/worldgen/structure/(.+)\.json$")


def scan(mc, rx):
    """{id: (json, source)} for every file rx matches; Open Loader packs win."""
    found = {}

    def add(name, raw, src):
        m = rx.search(name)
        if not m:
            return
        # Minecraft's lenient reader takes raw tabs and // comment lines.
        text = re.sub(r"^\s*//.*$", "", raw.decode(), flags=re.M)
        try:
            found[f"{m[1]}:{m[2]}"] = (json.loads(text, strict=False), src)
        except ValueError:
            pass

    for jar in sorted((mc / "mods").glob("*.jar")):
        try:
            z = zipfile.ZipFile(jar)
        except zipfile.BadZipFile:
            continue
        for n in z.namelist():
            add(n, z.read(n) if rx.search(n) else b"", jar.name)
    ol = mc / "config" / "openloader" / "data"
    for p in sorted(ol.rglob("*.json")) if ol.is_dir() else []:
        add(str(p), p.read_bytes(), "openloader:" + p.relative_to(ol).parts[0])
    return found


def sets(mc):
    out = []
    for k, (d, src) in sorted(scan(mc, SET_RX).items()):
        pl = d.get("placement", {})
        raw_sep = pl.get("separation")
        if raw_sep is None and str(pl.get("type", "")).endswith("grid_placement"):
            raw_sep = pl.get("offset", 0)
        out.append({
            "set": k, "src": src, "type": pl.get("type", "?").split(":")[-1],
            "spacing": pl.get("spacing"), "separation": raw_sep,
            "frequency": pl.get("frequency"),
            "structures": [s.get("structure") if isinstance(s, dict) else s
                           for s in d.get("structures", [])],
        })
    return out

#-- Config


def rarity(k, sp):
    """How many times rarer set k gets: RARITY, else its spacing's tier, else 1."""
    if k in RARITY:
        return RARITY[k]
    if k.split(":")[0] in RARITY:
        return RARITY[k.split(":")[0]]
    return next((r for below, r in TIERS if sp < below), 1)


def spread(s):
    """(spacing, separation) Structurify should set for one set, or None to keep it."""
    k, sp, se = s["set"], s["spacing"], s["separation"]
    if k in SPREAD:
        return SPREAD[k]
    if (k in KEEP or k.startswith(KEEP_PREFIX) or not sp
            or s["type"] == "concentric_rings"):
        return None
    r = rarity(k, sp)
    if r == 1:
        return None
    # Rarity goes with spacing squared, so 6x rarer is x2.45 and 3x is x1.73.
    f = r ** 0.5
    new = round(sp * f)
    return new, min(round((se or 0) * f), new - 1)


def config(all_sets, all_structures):
    by = {s["set"]: s for s in all_sets}
    names = {k.split(":")[0] for k in by}
    missing = [k for k in list(SPREAD) + sorted(NO_OVERLAP_SETS) if k not in by]
    missing += [k for k in RARITY if k not in by and k not in names]
    missing += [k for k in sorted(DISABLED_STRUCTURES) if k not in all_structures]
    if missing:
        sys.exit(f"not in the pack any more, update the tables: {', '.join(missing)}")
    no_overlap = set(NO_OVERLAP)
    for k in NO_OVERLAP_SETS:
        no_overlap.update(by[k]["structures"])
    spreads = [(s["set"], r) for s in all_sets
               if s["set"].split(":")[0] not in DISABLED_NAMESPACES and (r := spread(s))]
    per_structure = {}
    for n in sorted(no_overlap):
        entry = per_structure.setdefault(n, {"name": n})
        entry["exclude_from_overlap_prevention"] = True
    for n in sorted(CLEAN_GROUND):
        entry = per_structure.setdefault(n, {"name": n})
        entry["override_global_flatness_check"] = True
        entry["enable_flatness_check"] = True
    for n in sorted(DISABLED_STRUCTURES):
        entry = per_structure.setdefault(n, {"name": n})
        entry["is_disabled"] = True
    return {
        "general": {
            "prevent_structure_overlap": True,
            "overlap_padding": OVERLAP_PADDING,
        },
        "structure_namespaces": [{"name": n, "is_disabled": True}
                                 for n in DISABLED_NAMESPACES],
        "structures": [per_structure[n] for n in sorted(per_structure)],
        "structure_sets": [
            {
                "name": k,
                "override_global_spacing_and_separation_modifier": True,
                "spacing": sp,
                "separation": se,
            }
            for k, (sp, se) in spreads
        ],
        "structure_template_pools": [],
    }

#-- Commands


def cmd_sets(mc):
    for s in sets(mc):
        new = spread(s)
        to = f"-> {new[0]}/{new[1]}" if new else ""
        print(f'{s["set"][:52]:52} {s["type"][:14]:14} {s["spacing"]}/{s["separation"]} '
              f'{to:10} n={len(s["structures"]):<3} [{s["src"][:30]}]')


def cmd_structures(mc):
    for k, (d, src) in sorted(scan(mc, STRUCT_RX).items()):
        b = d.get("biomes")
        b = b if isinstance(b, str) else ",".join(b) if isinstance(b, list) else "?"
        adapt = d.get("terrain_adaptation", "none")
        # No terrain adaptation on a surface structure is what can leave it floating;
        # Integrated API types check terrain height themselves.
        no_fit = (adapt == "none" and d.get("step") == "surface_structures"
                  and not d.get("type", "").startswith("integrated_api:"))
        flag = "  <- no terrain fit" if no_fit else ""
        flag += "  <- clean ground check" if k in CLEAN_GROUND else ""
        print(f'{k[:50]:50} {d.get("type", "").split(":")[-1][:18]:18} '
              f'{d.get("step", "")[:22]:22} {adapt[:10]:10} {b[:50]}{flag}')


def cmd_write(mc):
    cfg = config(sets(mc), scan(mc, STRUCT_RX))
    out = mc / "config" / "structurify.json"
    out.write_text(json.dumps(cfg, indent=2) + "\n")
    print(f"wrote {out}: {len(cfg['structure_sets'])} sets respaced, "
          f"{len(cfg['structures'])} structures configured, "
          f"{len(CLEAN_GROUND)} with clean ground checks")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("command", choices=["sets", "structures", "write"])
    ap.add_argument("instance")
    a = ap.parse_args()
    mc = gto.game_dir(gto.instance(a.instance))
    {"sets": cmd_sets, "structures": cmd_structures, "write": cmd_write}[a.command](mc)


if __name__ == "__main__":
    main()
