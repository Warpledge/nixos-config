#!/usr/bin/env bash
# Patch an OmniOcular Unofficial jar (client or -server) so its config merge
# doesn't stall. Drop once a release includes upstream fcecf96.
# Usage: build.sh <OmniOcularUnofficial.jar> <out.jar>
set -euo pipefail
src_jar=$(realpath "$1") out=$(realpath -m "$2")
here=$(cd "$(dirname "$0")" && pwd)
asm=$(find ~/.local/share/PrismLauncher/libraries/org/ow2/asm/asm -name 'asm-9.*.jar' \
  | sort -V | tail -1)
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT

cls=me/exz/omniocular/handler/XMLConfigHandler.class
(cd "$work" && unzip -q "$src_jar" "$cls")
mkdir -p "$work/out/$(dirname "$cls")"
java -cp "$asm" "$here/Patch.java" "$work/$cls" "$work/out/$cls"
cp "$src_jar" "$out"
(cd "$work/out" && zip -q "$out" "$cls")
echo "Wrote $out"
