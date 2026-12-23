#!/usr/bin/env python3
"""Build the natural spawn fix add-on and install its jar.

Usage:
    python3 -I <this file> <mods folder>

Compiles spawnfix/src/main/java against the instance's Forge and Minecraft jars
plus Forge's eventbus and language libraries from Prism's libraries, then writes
natural-spawn-fix-1.0.0.jar into <mods folder>. GTO's 1/10 ServerChunkCache cycle
leaves the other nine ticks with no natural or custom spawners; this jar runs
them on the skipped ticks only. GTOCore and the pack jars stay unchanged.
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
JAR = "natural-spawn-fix-1.0.0.jar"
MANIFEST = """\
Manifest-Version: 1.0
Specification-Title: Natural Spawn Fix
Specification-Version: 1.0.0
Implementation-Title: Natural Spawn Fix
Implementation-Version: 1.0.0
"""


def library(pattern):
    jars = sorted(LIBS.glob(pattern))
    if not jars:
        sys.exit(f"missing Prism library: {pattern}")
    return [str(j) for j in jars]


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
    cp += library("net/minecraftforge/eventbus/*/*.jar")
    cp += library("net/minecraftforge/forgespi/*/*.jar")
    cp += library(f"net/minecraftforge/javafmllanguage/{mc}-{forge}/*.jar")
    with tempfile.TemporaryDirectory() as out:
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
