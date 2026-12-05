#!/usr/bin/env bash
# Patch a WTCT jar so its mixins load (narrows WtctCore's transformer exclusion).
# Usage: build.sh <wtct.jar> <out.jar>
set -euo pipefail
src_jar=$(realpath "$1") out=$(realpath -m "$2")
here=$(cd "$(dirname "$0")" && pwd)
asm=$(find ~/.local/share/PrismLauncher/libraries/org/ow2/asm/asm -name 'asm-9.*.jar' \
  | sort -V | tail -1)
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT

cls=com/asdflj/wtct/coremod/WtctCore.class
(cd "$work" && unzip -q "$src_jar" "$cls")
mkdir -p "$work/out/$(dirname "$cls")"
java -cp "$asm" "$here/Patch.java" "$work/$cls" "$work/out/$cls"
cp "$src_jar" "$out"
(cd "$work/out" && zip -q "$out" "$cls")
echo "Wrote $out"
