#!/usr/bin/env python3
"""Build the Youkai region fix add-on and install its jar.

Usage:
    python3 -I <this file> <mods folder>

Compiles youkaifix/src/main/java against the instance's Forge and Minecraft
jars plus the TerraBlender jar nested in Youkai's jar, then writes
youkai-region-fix-1.0.0.jar into <mods folder>. At server start the add-on
replaces Youkai's TerraBlender overworld region with its Sakura swaps only,
so plains stays plains instead of becoming Animal Path. Youkai's jar stays
unchanged.
"""

import json
import os
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE / "src" / "main" / "java"
RESOURCES = HERE / "src" / "main" / "resources"
LIBS = Path.home() / ".local/share/PrismLauncher/libraries"
JAR = "youkai-region-fix-1.0.0.jar"
MANIFEST = """\
Manifest-Version: 1.0
Specification-Title: Youkai Region Fix
Specification-Version: 1.0.0
Implementation-Title: Youkai Region Fix
Implementation-Version: 1.0.0
"""


def library(pattern):
    jars = sorted(LIBS.glob(pattern))
    if not jars:
        sys.exit(f"missing Prism library: {pattern}")
    return [str(j) for j in jars]


def nested_jar(mods, needle, out):
    for jar in sorted(mods.glob("*.jar")):
        with zipfile.ZipFile(jar) as z:
            for name in z.namelist():
                if (name.startswith("META-INF/jarjar/")
                        and name.endswith(".jar") and needle in name):
                    path = Path(out) / Path(name).name
                    path.write_bytes(z.read(name))
                    return str(path)
    sys.exit(f"no nested {needle} jar found in {mods}")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    mods = Path(sys.argv[1]).expanduser().resolve()
    if not mods.is_dir():
        sys.exit(f"no mods folder: {mods}")
    sys.path.insert(0, str(HERE.parent))
    import classpatch

    pack = mods.parent.parent / "mmc-pack.json"
    components = json.loads(pack.read_text())["components"]
    versions = {c["uid"]: c.get("version") for c in components}
    mc, forge = versions["net.minecraft"], versions["net.minecraftforge"]
    cp = [classpatch.classpath(mods)]
    cp += library("com/mojang/brigadier/*/*.jar")
    cp += library("com/mojang/datafixerupper/*/*.jar")
    cp += library("net/minecraftforge/eventbus/*/*.jar")
    cp += library("net/minecraftforge/forgespi/*/*.jar")
    cp += library(f"net/minecraftforge/fmlcore/{mc}-{forge}/*.jar")
    cp += library(f"net/minecraftforge/javafmllanguage/{mc}-{forge}/*.jar")
    with tempfile.TemporaryDirectory() as out:
        cp.append(nested_jar(mods, "TerraBlender-", out))
        files = [str(f) for f in sorted(SRC.rglob("*.java"))]
        subprocess.run(classpatch.javac() + [
            "--release", "17", "-encoding", "UTF-8", "-nowarn",
            "-cp", os.pathsep.join(cp), "-d", out] + files, check=True)
        fd, tmp = tempfile.mkstemp(dir=mods, suffix=".tmp")
        os.close(fd)
        try:
            with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
                z.writestr("META-INF/MANIFEST.MF", MANIFEST)
                for path in sorted(RESOURCES.rglob("*")):
                    if path.is_file():
                        z.write(path, path.relative_to(RESOURCES).as_posix())
                for path in sorted(Path(out).rglob("*.class")):
                    z.write(path, path.relative_to(out).as_posix())
            os.chmod(tmp, 0o644)
            os.replace(tmp, mods / JAR)
        finally:
            if os.path.exists(tmp):
                os.unlink(tmp)
    print(f"wrote {mods / JAR}")


if __name__ == "__main__":
    main()
