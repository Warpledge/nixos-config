#!/usr/bin/env bash
# Run a DevDrive test and print its results. Exits 0 only on "DONE fails=0".
# run.sh dev <mod project folder> [minutes]      the project's dev client
# run.sh pack <copied instance name> [minutes]   a copy made by clone-instance.sh
set -euo pipefail

usage() {
  sed -n '2,4s/^# //p' "$0" >&2
  exit 1
}
[ $# -ge 2 ] || usage
mode="$1" target="$2" minutes="${3:-9}"
instances="${PRISM_DIR:-$HOME/.local/share/PrismLauncher}/instances"
floor_kb=1800000
case "$mode" in
dev)
  proj="$(realpath "$target")"
  dir="$proj/run"
  if [ -x "$proj/tools/run-client.sh" ]; then
    start=("$proj/tools/run-client.sh" --console=plain)
  else
    start=("$proj/gradlew" -p "$proj" runClient --console=plain)
  fi
  boot=300
  ;;
pack)
  inst="$instances/$target"
  if [ ! -f "$inst/.devdrive-copy" ]; then
    echo "$inst isn't a copy made by clone-instance.sh" >&2
    exit 1
  fi
  dir="$inst/minecraft"
  [ -d "$dir" ] || dir="$inst/.minecraft"
  start=(prismlauncher -l "$target" -o Dev)
  boot=120
  ;;
*) usage ;;
esac

#--- Java processes working in $1 or below: how one game is told from another
java_in() {
  local p cwd
  for p in $(pgrep -f java || true); do
    cwd="$(readlink "/proc/$p/cwd" 2>/dev/null || true)"
    case "$cwd" in
    "$1" | "$1"/*)
      case "$(readlink "/proc/$p/exe" 2>/dev/null || true)" in
      */java) echo "$p" ;;
      esac
      ;;
    esac
  done
}
avail_kb() { awk '/MemAvailable/{print $2}' /proc/meminfo; }

other="$({ java_in "$instances"; java_in "$dir"; } | sort -u | tr '\n' ' ')"
if [ -n "$other" ] && [ -z "${DEVDRIVE_BESIDE:-}" ]; then
  echo "A game is already running (pid $other). Ask before starting another." >&2
  exit 2
fi

#--- niri opens the game on the focused monitor; move it to the main one (at 0,0), or to
#--- $DEVDRIVE_OUTPUT. Its pid is the X11 bridge's, so a new window is told by its id.
games() {
  niri msg --json windows 2>/dev/null |
    jq -r '.[] | select((.app_id // "") + (.title // "") | test("minecraft|gregtech"; "i")) | .id'
}
to_main() {
  local old="$1" main id end=$((SECONDS + minutes * 60)) moved=' '
  main="${DEVDRIVE_OUTPUT:-$(niri msg --json outputs |
    jq -r 'first(.[] | select(.logical.x == 0 and .logical.y == 0)).name')}"
  # A pack's loading window can be replaced by the game's, so it keeps looking.
  while [ "$SECONDS" -lt "$end" ]; do
    for id in $(games || true); do
      case " $old $moved" in *" $id "*) continue ;; esac
      niri msg action move-window-to-monitor --id "$id" "$main" || true
      # Full screen, or a tiled half-width window makes graphics timings look better.
      niri msg action fullscreen-window --id "$id" || true
      moved+="$id "
    done
    sleep 0.2
  done
}
if [ -n "${NIRI_SOCKET:-}" ]; then
  to_main "$(games | tr '\n' ' ')" >/dev/null 2>&1 &
  trap 'kill %1 2>/dev/null || true' EXIT
fi

mkdir -p "$dir/logs"
log="$dir/logs/latest.log"
out="$dir/logs/devdrive-launch.log"
: >"$log"
epoch="$(date +%s)"
JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:-} -Ddevdrive=true" setsid "${start[@]}" >"$out" 2>&1 &
launcher=$!

began=$SECONDS seen='' low="$(avail_kb)" why="timed out"
while [ $((SECONDS - began)) -lt $((minutes * 60)) ]; do
  sleep 3
  pid="$(java_in "$dir" | tr '\n' ' ')"
  now="$(avail_kb)"
  if [ "$now" -lt "$low" ]; then low="$now"; fi
  if [ -n "$pid" ]; then
    seen=1
    if [ "$now" -lt "$floor_kb" ]; then why="stopped, low memory" && break; fi
  elif [ -n "$seen" ] || grep -aq 'DEVDRIVE DONE' "$log"; then
    why=exited && break
  elif [ $((SECONDS - began)) -gt "$boot" ] ||
    { [ "$mode" = dev ] && ! kill -0 "$launcher" 2>/dev/null; }; then
    why="never started" && break
  fi
done
#--- Only the game in $dir, and only when it didn't quit by itself
if [ "$why" != exited ]; then
  for p in $(java_in "$dir"); do kill "$p" || true; done
fi

echo "ended: $why after $((SECONDS - began))s, lowest available memory $((low / 1024)) MiB"
grep -a DEVDRIVE "$log" | sed 's/^.*DEVDRIVE //' | cut -c1-400 || true
find "$dir" -maxdepth 2 -newermt "@$epoch" \
  \( -name 'hs_err*.log' -o -path '*/crash-reports/*' -o -name 'devdrive-*.png' \) -printf 'file: %p\n'
if [ "$why" = "never started" ]; then tail -20 "$out"; fi
grep -aq 'DEVDRIVE DONE fails=0' "$log"
