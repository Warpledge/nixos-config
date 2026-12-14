# Server — TerraFirmaGreg-Modern

## Setup

- **Server path:** `~/Documents/Minecraft_Servers/TerraFirmaGreg-Modern-0.13.21/`
- **Pack:** TFG 0.13.21 server pack, edited 2026-12-14 (`~/Downloads/TerraFirmaGreg-Modern-0.13.21-serverpack-lan.zip`)
- **Port:** 25566
- **Loader:** Forge 1.20.1-47.4.13
- **Java:** JDK 21
- **Script:** `machines/legion/minecraft-servers/tfg-server.nix` — defines `tfg` CLI

## tfg Command

```bash
tfg           # Start server (or attach to running tmux session)
tfg log       # Tail latest.log
tfg stop      # Send /stop to the running server
tfg status    # Check if session is running
```

Runs in a persistent tmux session named `terrafirmagreg-modern`. Auto-restarts on crash with a 12-second countdown. Clean shutdown (exit 0) stops the restart loop. Crashes are logged to `server_crashes.log`.

## One-Time Setup (first launch)

```bash
cd ~/Documents/Minecraft_Servers/TerraFirmaGreg-Modern-0.13.21
java -jar minecraft_server.jar nogui   # installs Forge, then exits
```

`eula.txt` is already set to `true` in the pack. Copy the client's `saves/World3` to `world/` before the first boot, or let a new one generate.

## JVM Args

```
-Xms12288M -Xmx12288M
--add-modules=jdk.incubator.vector
-XX:+UseG1GC
-XX:+ParallelRefProcEnabled
-XX:MaxGCPauseMillis=200
-XX:+UnlockExperimentalVMOptions
-XX:+DisableExplicitGC
-XX:+AlwaysPreTouch
-XX:G1NewSizePercent=40
-XX:G1MaxNewSizePercent=50
-XX:G1HeapRegionSize=16M
-XX:G1ReservePercent=15
-XX:G1HeapWastePercent=5
-XX:G1MixedGCCountTarget=4
-XX:InitiatingHeapOccupancyPercent=15
-XX:G1MixedGCLiveThresholdPercent=90
-XX:G1RSetUpdatingPauseTimePercent=5
-XX:SurvivorRatio=32
-XX:+PerfDisableSharedMem
-XX:MaxTenuringThreshold=1
-Dusing.aikars.flags=https://mcflags.emc.gs
-Daikars.new.flags=true
@libraries/net/minecraftforge/forge/1.20.1-47.4.13/unix_args.txt
nogui
```

Aikar's G1GC flags tuned for modded Forge servers (12 GB heap).

## server.properties

```properties
online-mode=false
enforce-secure-profile=false
difficulty=normal
max-players=10
server-port=25566
level-type=tfc\:overworld
```

The pack's other server.properties values are kept. The client joins on the laptop's LAN address, port 25566.

## Server-Side Mods

Added from the client so both sides match: Touhou Little Maid and its eight addons,
Omni Utilities, BetterBlockZ, Better Climbing, Via Romana with MidnightLib and Data
Anchor, Create: Extra Gauges, Create: Sound of Steam (the `pipeorgans` jar), Chimes,
and Create: Railways Navigator with Dragonlib, and Yes Steve Model (optional on the server, included for model sync).

Removed from the stock pack: Chunky and Wakes. The client runs neither: Chunky blocks
Distant Horizons LODs, and Wakes turns YSM/TLM models black on some GPUs; Wakes also
made the client's join fail (`wakes:main` channel required by the server).

Carried over from the client: `config/touhou_little_maid-common.toml` (fairy spawns 0,
`#tfc:foods` taming), `kubejs/server_scripts/touhou_little_maid/recipes.js` (early maid
spawn egg) and `kubejs/data/touhou_little_maid/tags/blocks/altar_torii.json` (red
alabaster altar pillars).
