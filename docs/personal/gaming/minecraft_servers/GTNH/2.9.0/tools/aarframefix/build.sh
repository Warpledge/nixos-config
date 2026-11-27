#!/usr/bin/env bash
# Build gtnhpp-<ver>-aarfix.jar from a GT:NH Processing+ jar and the pack's GregTech jar.
# Usage: build.sh <gtnhpp.jar> <gregtech.jar> <out.jar>
set -euo pipefail
src_jar=$(realpath "$1") gt_jar=$(realpath "$2") out=$(realpath -m "$3")
here=$(cd "$(dirname "$0")" && pwd)
asm=~/.local/share/PrismLauncher/libraries/org/ow2/asm
cp_asm="$asm/asm/9.9.1/asm-9.9.1.jar:$asm/asm-tree/9.9.1/asm-tree-9.9.1.jar"
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT

cls=com/gtnh/processingplus/machines
javac --release 8 -nowarn -d "$work/stub" "$here/stub/net/minecraft/item/ItemStack.java"
javac --release 8 -nowarn -cp "$gt_jar:$work/stub" -d "$work/out" \
  "$here/src/$cls/AARFrameFix.java"
(cd "$work" && unzip -q "$src_jar" "$cls/MTE_AAR.class")
java -cp "$cp_asm" "$here/Patch.java" "$work/$cls/MTE_AAR.class" "$work/out/$cls/MTE_AAR.class"
cp "$src_jar" "$out"
(cd "$work/out" && zip -q "$out" "$cls/AARFrameFix.class" "$cls/MTE_AAR.class")
echo "Wrote $out"
