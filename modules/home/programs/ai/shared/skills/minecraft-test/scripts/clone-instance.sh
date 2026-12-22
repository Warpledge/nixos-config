#!/usr/bin/env bash
# Copy a PrismLauncher instance for a scripted test, leaving out worlds and backups.
# clone-instance.sh <source instance folder> <new name> [max heap MB, default 8192]
set -euo pipefail

root="${PRISM_DIR:-$HOME/.local/share/PrismLauncher}/instances"
src="$root/${1:?source instance}" name="${2:?name for the copy}" heap="${3:-8192}"
final="$root/$name"
# Built outside instances/: an open Prism reads a new folder there once, at once
dst="${root%/*}/.devdrive-$name"

[[ "$name" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "Use letters, digits, . _ - in the name" >&2; exit 1; }
[ -f "$src/instance.cfg" ] || { echo "No instance at $src" >&2; exit 1; }
for d in "$final" "$dst"; do
  [ ! -e "$d" ] || { echo "$d already exists" >&2; exit 1; }
done
game=minecraft
[ -d "$src/$game" ] || game=.minecraft

#--- Links are followed (-h), so nothing in the copy can write to the original
skip=()
for d in saves backups screenshots logs crash-reports shaderpacks 'mods.bak*' 'hs_err*' \
  'servers.dat*' 'Distant_Horizons*' journeymap xaero 'XaeroW*' maid_storage_manager_extension; do
  skip+=("--exclude=./$game/$d")
done
mkdir "$dst"
touch "$dst/.devdrive-copy"
tar -C "$src" -h "${skip[@]}" -cf - . | tar -C "$dst" -xf -

#--- The test switch, less memory, and Prism's own name for it
python3 -I - "$dst/instance.cfg" "$name" "$heap" <<'PY'
import re, sys
path, name, heap = sys.argv[1:]
text = open(path).read()
text = re.sub(r"(?m)^(uuid|ManagedPack\w*|linkedInstances)=.*\n", "", text)
old = re.search(r"(?m)^JvmArgs=(.*)$", text)
args = old.group(1).strip().strip('"') if old else ""
args = re.sub(r"-XX:SoftMaxHeapSize=\S+|-Xm[sx]\S+", "", args)
want = {
    "name": name,
    "JvmArgs": '"' + " ".join(args.split() + ["-Ddevdrive=true"]) + '"',
    "OverrideJavaArgs": "true",
    "OverrideMemory": "true",
    "MaxMemAlloc": heap,
    "MinMemAlloc": "1024",
}
for key in want:
    text = re.sub(rf"(?m)^{key}=.*\n?", "", text)
lines = "".join(f"{k}={v}\n" for k, v in want.items())
if "[General]\n" in text:
    text = text.replace("[General]\n", "[General]\n" + lines, 1)
else:
    text = lines + text
open(path, "w").write(text)
PY

#--- Quiet, light on the GPU, and running on while another window has focus
opts="$dst/$game/options.txt"
touch "$opts"
for kv in pauseOnLostFocus:false soundCategory_master:0.0 renderDistance:6 simulationDistance:5; do
  if grep -q "^${kv%%:*}:" "$opts"; then
    sed -i "s/^${kv%%:*}:.*/$kv/" "$opts"
  else
    echo "$kv" >>"$opts"
  fi
done
for f in "$dst/$game"/config/{oculus,iris}.properties; do
  if [ -f "$f" ]; then sed -i 's/^enableShaders=.*/enableShaders=false/' "$f"; fi
done

mv "$dst" "$final"
dst="$final"
du -sh "$dst"
grep -E '^(name|JvmArgs|MaxMemAlloc)=' "$dst/instance.cfg"
echo "Mods: $dst/$game/mods"
