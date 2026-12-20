#!/usr/bin/env python3
"""Build Eclipse-Shader Warpledge Edit.zip from the ChromaPatch-built KuraEdit pack.

Usage, from .minecraft with the game closed:
    python3 -I <this file> "shaderpacks/Eclipse-Shader KuraEdit [OBS07-Chroma Patch].zip"

Writes "Eclipse-Shader Warpledge Edit.zip" beside the input and refuses to overwrite it.
Eclipse is "All rights reserved", so this file holds only short anchors to find each
spot and the lines it adds; shaders.md explains each edit.
"""

import os
import re
import sys
import zipfile

OUT_NAME = "Eclipse-Shader Warpledge Edit.zip"
MARKER = "Warpledge:"


def line_index(lines, fragment, start=0):
    """Index of the only line at or after start that contains fragment."""
    hits = [i for i in range(start, len(lines)) if fragment in lines[i]]
    if len(hits) != 1:
        sys.exit(f"anchor {fragment!r} matched {len(hits)} lines, expected 1")
    return hits[0]


def emission_fix(text):
    """all_solid.fsh: only glow where the full-size glow map glows."""
    lines = text.split("\n")
    i = line_index(lines, "SpecularTex = texture_POMSwitch(specular")
    add = [
        "",
        "\t\t\t// Warpledge: labPBR alpha 255 means no glow, so mipmaps averaging it with a"
        " glowing texel",
        "\t\t\t// read as nearly full glow. Only glow where the full size texture does,"
        " as Complementary does.",
        "\t\t\tfloat warpledgeEmissionL0 = textureLod(specular, adjustedTexCoord.xy,"
        " 0.0).a;",
        "\t\t\tif(warpledgeEmissionL0 >= 254.5/255.0 || SpecularTex.a >= 254.5/255.0)"
        " SpecularTex.a = 1.0;",
        "\t\t\telse SpecularTex.a = min(SpecularTex.a, warpledgeEmissionL0);",
    ]
    return "\n".join(lines[: i + 1] + add + lines[i + 1 :])


POM_BOX = "warpledgePomAM"
POM_START = "warpledgePomStart"

POM_HELPER = f"""\t// Warpledge: the POM box, grown to the whole face for part quads.
\tvec4 {POM_BOX};
\tvec3 warpledgeSnapAxis(vec3 a) {{
\t\tvec3 m = abs(a);
\t\tif (m.x >= m.y && m.x >= m.z) return vec3(sign(a.x), 0.0, 0.0);
\t\tif (m.y >= m.z) return vec3(0.0, sign(a.y), 0.0);
\t\treturn vec3(0.0, 0.0, sign(a.z));
\t}}"""

# Runs before Eclipse's `if (falloff > 0.0)`: derivatives need uniform control flow.
POM_PARTS = f"""
\t// Warpledge: MyCTMLib draws each CTM face as four quarter quads, and slabs and
\t// stairs use half quads. POM wrapped inside each part and drew seams through
\t// the block, so find the part's size and place on the face and trace the face.
\t{POM_BOX} = data_in.texcoordam;
\tvec2 {POM_START} = data_in.texcoord.st;
\t{{
\t\tvec2 partCoord = data_in.texcoord.st;
\t\tvec2 dtx = dFdx(partCoord);
\t\tvec2 dty = dFdy(partCoord);
\t\tvec3 dpx = dFdx(playerpos);
\t\tvec3 dpy = dFdy(playerpos);
\t\tfloat det = dtx.x * dty.y - dtx.y * dty.x;
\t\tif (det != 0.0) {{
\t\t\t// world distance per unit of the part's own 0-1 coordinate
\t\t\tvec3 dPds = (dpx * dty.y - dpy * dtx.y) / det;
\t\t\tvec3 dPdt = (dpy * dtx.x - dpx * dty.x) / det;
\t\t\tvec2 size = vec2(length(dPds), length(dPdt));
\t\t\tvec2 snapSize = clamp(round(size * 2.0) * 0.5, 0.5, 1.0);
\t\t\tvec3 axisS = warpledgeSnapAxis(dPds);
\t\t\tvec3 axisT = warpledgeSnapAxis(dPdt);
\t\t\t// the part's centre is inside the block, so fract() is safe there
\t\t\tvec2 centre = vec2(dot(worldpos, axisS), dot(worldpos, axisT))
\t\t\t\t+ snapSize * (0.5 - partCoord);
\t\t\tvec2 offset = fract(centre) - 0.5 * snapSize;
\t\t\tvec2 snapOffset = clamp(round(offset * 2.0) * 0.5, vec2(0.0), 1.0 - snapSize);
\t\t\t// only axis-aligned half and quarter parts; other models keep Eclipse's box
\t\t\tbool aligned = dot(dPds, axisS) > 0.98 * size.x
\t\t\t\t&& dot(dPdt, axisT) > 0.98 * size.y;
\t\t\tbool onGrid = all(lessThan(abs(size - snapSize), vec2(0.06)))
\t\t\t\t&& all(lessThan(abs(offset - snapOffset), vec2(0.06)));
\t\t\tif (aligned && onGrid && snapSize.x * snapSize.y < 1.0) {{
\t\t\t\t{POM_BOX}.pq = data_in.texcoordam.pq / snapSize;
\t\t\t\t{POM_BOX}.st = data_in.texcoordam.st - {POM_BOX}.pq * snapOffset;
\t\t\t\t{POM_START} = snapOffset + snapSize * partCoord;
\t\t\t}}
\t\t}}
\t}}"""


def pom_parts(text):
    """all_solid.fsh: trace POM over the whole block face, not each part quad."""
    lines = text.split("\n")
    i = line_index(lines, "vec4 readNormal(in vec2 coord)")
    lines[i:i] = POM_HELPER.split("\n")
    for name in ("vec4 readNormal(in vec2 coord)", "vec4 readTexture(in vec2 coord)"):
        j = line_index(lines, name) + 2
        if "data_in.texcoordam" not in lines[j]:
            sys.exit(f"{name} no longer reads data_in.texcoordam on its second line")
        lines[j] = lines[j].replace("data_in.texcoordam", POM_BOX)
    k = line_index(lines, "if(!ifPOM) maxdist = 0.0;")
    lines[k + 1 : k + 1] = POM_PARTS.split("\n")
    swaps = [
        ("float depthmap = readNormal(data_in.texcoord.st).a;", "data_in.texcoord.st"),
        ("vec3 coord = vec3(data_in.texcoord.st , 1.0);", "data_in.texcoord.st "),
        ("= mix(fract(coord.st)*data_in.texcoordam", "data_in.texcoordam"),
    ]
    for anchor, old in swaps:
        m = line_index(lines, anchor, k)
        new = POM_BOX if "texcoordam" in old else POM_START
        lines[m] = lines[m].replace(old, new)
    return "\n".join(lines)


def all_solid(text):
    return pom_parts(emission_fix(text))


def lod_taa(text):
    """composite6.fsh: steadier anti-aliasing on Distant Horizons LOD pixels."""
    lines = text.split("\n")
    lod = "depthCheck && texture(dhVoxyDepthTex, adjTC).x < 1.0"
    before = [
        "\t\t#if defined DISTANT_HORIZONS || defined VOXY",
        "\t\t// Warpledge: LOD pixels keep the full 3x3 range, so thin bright detail keeps"
        " its history.",
        f"\t\tif(!({lod}))",
        "\t\t{",
        "\t\t#endif",
    ]
    after = ["\t\t#if defined DISTANT_HORIZONS || defined VOXY", "\t\t}", "\t\t#endif"]
    # ChromaPatch 1.2.0 has the clamp in both the OPT_TAA_FAST and #else branches.
    starts = [
        i for i in range(len(lines)) if "colMin = 0.5 * (colMin" in lines[i]
    ]
    if not starts:
        sys.exit("no colMin anchor")
    for a in reversed(starts):
        b = a + 1
        if "colMax = 0.5 * (colMax" not in lines[b]:
            sys.exit("colMin and colMax lines are no longer next to each other")
        lines[a : b + 1] = before + lines[a : b + 1] + after
    c = line_index(lines, "blendingFactor = clamp(blendingFactor + luma(")
    blend = [
        "\t#if defined DISTANT_HORIZONS || defined VOXY",
        "\t// Warpledge: LOD pixels use a steady blend; the ratio below drops history on"
        " dark, high contrast detail.",
        f"\tif({lod}) blendingFactor = 0.1;",
        "\telse",
        "\t#endif",
    ]
    return "\n".join(lines[:c] + blend + lines[c:])


def menu_row(text):
    """shaders.properties: drop the blank row below ChromaPatch's Atmosphere row.

    ChromaPatch 1.1.0 removed the Atmosphere preset, so the row is gone there.
    """
    lines = text.split("\n")
    hits = [i for i in range(len(lines)) if "[Atmosphere] <empty>" in lines[i]]
    if not hits:
        return text
    if len(hits) != 1:
        sys.exit(f"anchor '[Atmosphere] <empty>' matched {len(hits)} lines, expected 1")
    i = hits[0]
    if lines[i + 1].split() != ["<empty>", "<empty>", "\\"]:
        sys.exit("the row after [Atmosphere] is not the blank row any more")
    return "\n".join(lines[: i + 1] + lines[i + 2 :])


def lamp_ids(text):
    """block.properties: give GTCEu's bordered lamps their borderless lamp's colour."""
    tokens = set(text.split())

    def add(match):
        lamp = f"gtceu:{match.group(1)}_lamp"
        return match.group(0) if lamp in tokens else f"{match.group(0)} {lamp}"

    # ChromaPatch lists only the borderless lamps; GTNH ignores the unknown ids.
    return re.sub(r"gtceu:([a-z_]+?)_borderless_lamp(?=\s)", add, text)


def unlit_hives(text):
    """block.properties: Forestry beehives join ChromaPatch's solid, unlit Lave id."""
    lines = text.split("\n")
    i = line_index(lines, "block.1=Ztones:tile.laveBlock")
    # Forestry gives beehives vanilla light 12, which Eclipse turns into a lamp
    lines[i:i] = ["# Warpledge: Forestry beehives are solid without light too"]
    lines[i + 1] = lines[i + 1].rstrip() + " Forestry:beehives"
    return "\n".join(lines)


def block_ids(text):
    return unlit_hives(lamp_ids(text))


SPREAD = "ROUGH_REFLECTION_SPREAD"
SPREAD_ROUGHNESS = "warpledgeReflectRoughness"
DENOISER = "REFLECTION_DENOISER"
RADIUS = "REFLECTION_DENOISE_RADIUS"
HISTORY = "REFLECTION_DENOISE_HISTORY"


def spread_option(text):
    """settings.glsl: declare the spread slider and the denoiser options."""
    lines = text.split("\n")
    i = line_index(lines, "#define ROUGHNESS_THRESHOLD ")
    steps = " ".join(str(v) for v in range(10, 101, 5))
    lines[i + 1 : i + 1] = [
        "// Warpledge: scales the roughness rough reflections spread by, so rough",
        "// surfaces keep a blurred reflection instead of averaging to a flat colour.",
        f"#define {SPREAD} 100 // [{steps}]",
        "// Warpledge: 0 = Eclipse's long temporal denoiser, 1 = a spatial blur plus",
        "// a short history (composite2.fsh), for less smear and grain when moving.",
        f"#define {DENOISER} 1 // [0 1]",
        f"#define {RADIUS} 8 // [0 2 4 6 8 10 12 16 20 24 32]",
        f"#define {HISTORY} 80 // [0 25 50 60 70 75 80 85 90 95]",
    ]
    return "\n".join(lines)


def metal_diffuse_steps(text):
    """settings.glsl: let Metal Base Color go past ChromaPatch's 0.4 cap."""
    lines = text.split("\n")
    i = line_index(lines, "#define OBS07_METAL_DIFFUSE ")
    if not lines[i].rstrip().endswith("0.3 0.4]"):
        sys.exit("OBS07_METAL_DIFFUSE's steps no longer end at 0.4")
    # Warpledge: labPBR metals have no diffuse, so generated GT casings need about half
    lines[i] = lines[i].rstrip()[:-1] + " 0.5 0.6 0.7 0.8]"
    return "\n".join(lines)


def settings(text):
    return metal_diffuse_steps(spread_option(text))


# Bilateral disk blur of the rough reflection buffer (colortex0), weighted by
# depth and normal so it stays on one surface, then a short reprojected history
# clipped to the blurred neighbourhood's mean and spread.
DENOISE_FN = """
// Warpledge: rough reflection denoiser. A depth and normal aware disk blur
// cleans each frame on its own; a short history clipped to that blur's
// spread steadies it without the stock pass's long accumulation.
vec3 warpledgeDenoise(vec3 playerPosIn, float referenceDepth, vec3 centerNormal,
\tvec3 currentFrame, float roughness) {
\tfloat spreadRoughness = roughness * (float(ROUGH_REFLECTION_SPREAD) / 100.0);
\tfloat radius = float(REFLECTION_DENOISE_RADIUS)
\t\t* clamp(sqrt(spreadRoughness) * 2.0, 0.0, 1.0);
\tvec3 sum = currentFrame;
\tvec3 sumSq = currentFrame * currentFrame;
\tfloat weightSum = 1.0;
\tif (radius > 0.5) {
\t\tfloat rotation = blueNoise() * 6.2831853;
\t\tivec2 maxPixel = ivec2(viewWidth, viewHeight) - 1;
\t\tfor (int i = 0; i < 12; i++) {
\t\t\tfloat angle = float(i) * 2.3999632 + rotation;
\t\t\tvec2 offset = vec2(cos(angle), sin(angle))
\t\t\t\t* sqrt((float(i) + 0.5) / 12.0) * radius;
\t\t\tivec2 pixel = clamp(ivec2(gl_FragCoord.xy + offset), ivec2(0), maxPixel);
\t\t\tfloat sampleDepth = linearize(texelFetch(depthtex1, pixel, 0).x);
\t\t\tvec3 sampleNormal = normalize(decode(texelFetch(colortex8, pixel, 0).xy));
\t\t\tfloat weight = exp(-abs(sampleDepth - referenceDepth)
\t\t\t\t/ max(referenceDepth * 0.02, 0.001));
\t\t\tweight *= pow(max(dot(sampleNormal, centerNormal), 0.0), 16.0);
\t\t\tvec3 sampleColor = texelFetch(colortex0, pixel, 0).rgb;
\t\t\tsum += sampleColor * weight;
\t\t\tsumSq += sampleColor * sampleColor * weight;
\t\t\tweightSum += weight;
\t\t}
\t}
\tvec3 mean = sum / weightSum;
\tvec3 sigma = sqrt(max(sumSq / weightSum - mean * mean, 0.0));

\tvec3 playerPos = playerPosIn + (cameraPosition - previousCameraPosition);
\tvec3 previousPosition = mat3(gbufferPreviousModelView) * playerPos
\t\t+ gbufferPreviousModelView[3].xyz;
\tpreviousPosition = toClipSpace3Prev(previousPosition);
\tif (previousPosition.x < 0.0 || previousPosition.y < 0.0
\t\t|| previousPosition.x > 1.0 || previousPosition.y > 1.0) return mean;

\tvec4 history = texture(colortex12, previousPosition.xy * RENDER_SCALE);
\tfloat linPrevDepth = linearize(previousPosition.z);
\tbool emptyHistory = history.r == 0.0 && history.g == 0.0 && history.b == 0.0;
\tif (emptyHistory || abs(history.a - linPrevDepth) >= max(linPrevDepth * 0.02, 0.001))
\t\treturn mean;

\tvec3 clipped = clamp(history.rgb, mean - sigma * 1.5, mean + sigma * 1.5);
\treturn mix(mean, clipped, float(REFLECTION_DENOISE_HISTORY) / 100.0);
}
"""


def denoiser(text):
    """composite2.fsh: add the Warpledge denoiser and pick it by option."""
    lines = text.split("\n")
    i = line_index(lines, "/* RENDERTARGETS:12,3 */")
    lines[i:i] = DENOISE_FN.split("\n")
    call = "denoisedReflections = VLTemporalFiltering2("
    j = line_index(lines, call)
    indent = lines[j][: len(lines[j]) - len(lines[j].lstrip())]
    lines[j : j + 1] = [
        f"{indent}#if {DENOISER} == 1",
        f"{indent}denoisedReflections = warpledgeDenoise(playerPos, frDepth, normal,"
        " currentFrame.rgb, roughness);",
        f"{indent}#else",
        lines[j],
        f"{indent}#endif",
    ]
    return "\n".join(lines)


def spread_use(text):
    """specular.glsl: aim and blur reflections with the scaled roughness."""
    lines = text.split("\n")
    i = line_index(lines, "bool isMetal = f0 > 229.5/255.0;")
    lines[i + 1 : i + 1] = [
        "",
        "\t// Warpledge: the sun highlight and Fresnel keep the full roughness.",
        f"\tfloat {SPREAD_ROUGHNESS} = roughness * (float({SPREAD}) / 100.0);",
    ]
    # ChromaPatch 1.2.0 also has the GGX sample in the OPT_DEAD_SPECULAR fallback.
    hits = [
        k
        for k in range(len(lines))
        if "SampleVNDFGGX(viewDir, roughness, noise.xy)" in lines[k]
    ]
    if not hits:
        sys.exit("no GGX anchor")
    for k in hits:
        if not lines[k - 1].strip().startswith("#if defined FORWARD_ROUGH_REFLECTION"):
            sys.exit("the GGX sample is no longer the first line of the rough block")
        lines[k] = lines[k].replace("roughness", SPREAD_ROUGHNESS)
    calls = [
        k
        for k in range(len(lines))
        if "getEnvironmentReflections(reflectedVector_L," in lines[k]
    ]
    if not calls:
        sys.exit("no environment reflection call")
    for j in calls:
        lines[j] = lines[j].replace("isHand, roughness,", f"isHand, {SPREAD_ROUGHNESS},")
        if SPREAD_ROUGHNESS not in lines[j]:
            sys.exit("getEnvironmentReflections no longer takes isHand, roughness")
    return "\n".join(lines)


def water_sky(text):
    """specular.glsl: water reflects the sky at the player's sky light at least."""
    lines = text.split("\n")
    i = line_index(lines, "float backgroundReflectMask = lightmap;")
    lines[i + 1 : i + 1] = [
        "\t#ifdef FORWARD_SPECULAR",
        "\t\t// Warpledge: Photonics leaves some water faces at sky light 0, which",
        "\t\t// drops their sky reflection; caves stay dark as the player's is low too",
        "\t\tif (isWater) backgroundReflectMask = max(backgroundReflectMask,"
        " eyeBrightnessSmooth.y / 240.0);",
        "\t#endif",
    ]
    return "\n".join(lines)


def properties(text):
    """shaders.properties: the menu row fix and the spread slider."""
    lines = menu_row(text).split("\n")
    i = line_index(lines, "sliders = ")
    lines[i] = lines[i].rstrip() + f" {SPREAD} {RADIUS} {HISTORY}"
    j = line_index(lines, "DEFERRED_ROUGH_REFLECTION DENOISED_REFLECTIONS <empty>")
    lines[j] = lines[j].replace(
        "DENOISED_REFLECTIONS <empty>",
        f"DENOISED_REFLECTIONS {SPREAD} {DENOISER} {RADIUS} {HISTORY} <empty>",
    )
    return "\n".join(lines)


def spread_lang(text):
    """en_us.lang: the slider's name and tooltip."""
    lines = text.split("\n")
    i = line_index(lines, "option.DENOISED_REFLECTIONS =")
    indent = lines[i][: len(lines[i]) - len(lines[i].lstrip())]
    lines[i + 1 : i + 1] = [
        f"{indent}option.{SPREAD} =^ Rough reflection spread",
        f"{indent}    suffix.{SPREAD} = %",
        f"{indent}option.{DENOISER} =^ Rough reflection denoiser",
        f"{indent}    value.{DENOISER}.0 = Eclipse",
        f"{indent}    value.{DENOISER}.1 = Warpledge",
        f"{indent}option.{RADIUS} =^ Denoiser blur radius",
        f"{indent}    suffix.{RADIUS} = px",
        f"{indent}option.{HISTORY} =^ Denoiser history",
        f"{indent}    suffix.{HISTORY} = %",
    ]
    j = line_index(lines, "option.FORWARD_ROUGH_REFLECTION.comment =")
    lines[j + 1 : j + 1] = [
        f"{indent}option.{SPREAD}.comment = How far rough reflections spread, as a share"
        " of the material's roughness. §bWhat is this?§r 100% is the material's own"
        " roughness; lower keeps a blurred but recognisable reflection on rough stone"
        " and metal. Only applies with Rough reflections on. §aPERFORMANCE COST:§r none",
        f"{indent}option.{DENOISER}.comment = Which denoiser cleans rough reflections"
        " when Denoised rough reflections is on. §bWhat is this?§r Eclipse averages"
        " many frames, so it smears and goes grainy while moving. Warpledge blurs"
        " each frame across the same surface and keeps a short history."
        " §aPERFORMANCE COST:§r Warpledge is medium",
        f"{indent}option.{RADIUS}.comment = How far the Warpledge denoiser blurs, in"
        " pixels, at full roughness; smoother surfaces blur less. Higher is cleaner"
        " but softer. 0 = history only. §aPERFORMANCE COST:§r none, it uses 12 samples",
        f"{indent}option.{HISTORY}.comment = How much of the last frame the Warpledge"
        " denoiser keeps. Higher is steadier but trails more when moving.",
    ]
    return "\n".join(lines)


EDITS = {
    "shaders/dimensions/all_solid.fsh": all_solid,
    "shaders/dimensions/composite6.fsh": lod_taa,
    "shaders/dimensions/composite2.fsh": denoiser,
    "shaders/shaders.properties": properties,
    "shaders/block.properties": block_ids,
    "shaders/lib/settings.glsl": settings,
    "shaders/lib/specular.glsl": lambda text: water_sky(spread_use(text)),
    "shaders/lang/en_us.lang": spread_lang,
}


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    src = sys.argv[1]
    dst = os.path.join(os.path.dirname(os.path.abspath(src)), OUT_NAME)
    if os.path.exists(dst):
        sys.exit(f"{dst} exists; move it aside first")
    with zipfile.ZipFile(src) as zin:
        names = zin.namelist()
        for name in EDITS:
            if name not in names:
                sys.exit(f"{name} missing from {src}")
            if MARKER in zin.read(name).decode():
                sys.exit(f"{name} is already edited; start from the KuraEdit pack")
        with zipfile.ZipFile(dst + ".part", "w", zipfile.ZIP_DEFLATED) as zout:
            for info in zin.infolist():
                data = zin.read(info)
                if info.filename in EDITS:
                    data = EDITS[info.filename](data.decode()).encode()
                zout.writestr(info, data)
    with zipfile.ZipFile(dst + ".part") as check:
        if check.testzip() is not None:
            sys.exit("the written zip failed its check")
    os.replace(dst + ".part", dst)
    print(f"wrote {dst}")


if __name__ == "__main__":
    main()
