# GTO 0.6.0 Server

A dedicated server on the laptop (legion), LAN only, with its own world created there.
The desktop instance stays the source of mods and configs.

- **Folder:** `~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev34-server/` on
  the laptop, built 2026-12-17 for Dev 34; its world is created on the first start
  there. The Dev 33 and dev27 folders stay beside it, no longer used
- **Archive:** `GregTech-Odyssey-0.6.0-dev34-server.tar.zst` in
  `~/Downloads/` on the desktop, also beside the server folder as
  `GregTech.Odyssey-0.6.0-dev34-server.tar.zst`, 624 MB. It leaves out `world/`,
  `backups/`, `logs/`, `crash-reports/` and GTO's resource cache
- **Runs in:** `gtoserver` (`machines/legion/minecraft-servers/gto-server.nix`,
  updated 2026-12-17 to the Dev 34 folder): persistent tmux session
  `gregtech-odyssey`, Java 25 with 12 GB heap and the client's ZGC flags, restart on
  crash. The old Omni Server entry `gregtech-odyssey-0-6-0-dev27` still points at the
  dev27 folder; add a Dev 34 entry there if using Omni Server instead
- **Port:** 25566, already open in `machines/legion/default.nix`. One server runs at a
  time, since the GTNH and TFG servers use it too
- **Loader:** Forge 1.20.1-47.4.29, read from the instance's `mmc-pack.json`
- **Java:** `pkgs.jdk25`, 12 GB heap, ZGC with compact object headers like the client
  ([java-and-launch.md](./java-and-launch.md))

## Building the folder

Each GTO release has a `GregTech-Odyssey-server.zip` beside the client zip. The Dev 34
zip from 2026-12-17 is 103 MB: its packwiz files name 111 server-side jars, its `mods/`
holds 9 more, and `gto-installer/tools/` has the Forge installer. `gto server` copies
the 111 jars from the client instead of downloading them.

On the desktop, with the game closed:

```bash
python3 -I /etc/nixos-config/docs/personal/gaming/minecraft_servers/GregTech-Odyssey/tools/gto.py \
  server GregTech.Odyssey-0.6.0-dev34 \
  --zip ~/Downloads/GregTech-Odyssey-server.zip
```

It writes `~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev34-server/`:

- The zip unpacked, with `mods/` replaced on each run.
- The pack's server jars, copied from the instance once each hash matches the index.
- Your 52 non-`clientOnly` jars from [overlay.json](../tools/overlay.json), including
  Yes Steve Model and Cool Rain; the Dev 34 server has 172 jars in all.
- `config/` and `defaultconfigs/` from the instance, so the server gets
  `gtocore-rules.txt`, the worldgen configs and the recipe datapack in
  `config/openloader/data/warpledge-gto/`.
- Forge 1.20.1-47.4.29, installed with the zip's installer.
- `server.properties` when missing: port 25566, `online-mode=true`, whitelist on,
  2 players; the Dev 34 copy has `motd=GregTech Odyssey 0.6.0-dev34`.

After the build, the folder was adjusted before archiving:

- **Yes Steve Model:** kept `config/yes_steve_model/custom/` (45 `.ysm` models) and
  `blacklist.txt`. Moved out the client-only `cache/` (213 MB), `builtin/` (64 MB,
  regenerates on launch), `auth/`, `export/`, `custom/starred.txt` and
  `yes_steve_model-client.toml`. The server config
  `world/serverconfig/yes_steve_model-server.toml` is created on the first world load.
  YSM 2.6.5 syncs the custom models to joining clients.
- **Cool Rain:** `coolrain-1.20.1-Forge-1.0.3.jar` runs on the server; it has no config.
- **Distant Horizons:** `config/DistantHorizons.toml` is 3.4.1 with the server values
  below. `overlay.json` now names the 3.4.1 jar so `gto server` copies it.
- **GTCEu:** original 26.12.5 jar; the 2026-12-17 explosion classpatch was reverted
  after it broke client login ([mods.md](./mods.md#dev-34-overlay-carry-2026-12-17)).
- **World rules:** `config/gtocore-rules.txt` carries the Custom set in
  [difficulty-rules.md](./difficulty-rules.md), so the first world is locked to it.

The archive was made with:

```bash
tar --zstd -cf GregTech.Odyssey-0.6.0-dev34-server.tar.zst \
  --exclude=./world --exclude=./backups --exclude=./logs \
  --exclude=./crash-reports --exclude=./gtocore/cache --exclude=./gtocore/hash \
  -C ~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev34-server .
```

A rebuild never touches `world/`. A smoke test from a copy of the Dev 34 archive on
2026-12-17 loaded 186 mods including Yes Steve Model and Cool Rain, created a fresh
world and reached `Done (19.210s)!`; the test copy then shut down. The desktop server
folder itself has no world.

## First start on the laptop

1. Copy `GregTech-Odyssey-0.6.0-dev34-server.tar.zst` to the laptop and unpack it:
   `mkdir -p ~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev34-server && tar --zstd -xf GregTech-Odyssey-0.6.0-dev34-server.tar.zst -C ~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev34-server`.
2. `nixm rebuild` there, so `gtoserver` points at the Dev 34 folder.
3. Accept the EULA: `echo "eula=true" > ~/Documents/Minecraft_Servers/GregTech.Odyssey-0.6.0-dev34-server/eula.txt`.
4. Run `gtoserver`.
5. In the server console: `whitelist add warpledge` and `op warpledge`.
6. Connect from the desktop Dev 34 client to `<laptop LAN IP>:25566`.

The first start creates the world from the carried rules file, so it locks in the
Custom set and the in-game View Rules screen shows 12 changes from Normal. The desktop
client already has the same 15 lines in `config/gtocore-rules.txt`, so it does not need
a new local world to connect.

## Distant Horizons

DH 3.4.1 runs on both sides and reads the same `config/DistantHorizons.toml`
([mods.md](./mods.md)). In multiplayer the laptop generates distant chunks and sends the
LODs to the desktop; `limitIfServerUnhealthy` pauses it when ticks fall behind.

The server's copy differs from the desktop client's in six values, kept for the laptop
server:

- `numberOfThreads = 4` (client 16) and `threadRunTimeRatio = "0.5"` (client 1.0),
  leaving CPU for ticks
- `pauseIfMovingQuickly = false` (client true), so generation continues while flying
- `chunkGeneratorMode = "INTERNAL_SERVER"` (client FEATURES), so generated chunks use
  the real generator and save to the region files
- `playerBandwidthLimit = 0` (client 500) and `enableAdaptiveTransferSpeed = true`
  (client false), no LAN cap and adaptive pacing

`gto server` copies the client's file, so reapply these six values after a rebuild and
repack the archive.

Dev 34 has no FastChunkGen, Tectonic or Lithostitched; all three are in `overlay.json`'s
removed list. Dev 27 carried FastChunkGen, Tectonic and Lithostitched with
`config/fastchunkgen.toml` and `config/tectonic.json`; Tectonic only shaped chunks
generated after it was added, so old worlds show seams at the edge of old terrain.

## Client-only jars

The zip decides which of the pack's own mods run on a server, so `clientOnly` only
covers hand-added ones: AmbientSounds, Better Controls, Cave Dust, Chroma Patch,
Durability Tooltip, EMF, ETF, Entity Culling, Fusion, Highlighter, Iceberg, Keep
Stepping, More Overlays Updated, Ok Zoomer, Omni Crafter, Presence Footsteps,
Resourcify, Shoulder Surfing Reloaded, Smooth Swapping, Sound Physics Remastered,
Supermartijn642 Config Lib and Drip Sounds. The Dev 34 server has 172 jars; the Dev 33
server had 175. Cool Rain and Yes Steve Model run on the server too. A hand-added mod
that crashes the server names a client class (`net.minecraft.client...`) in the crash
report; add its modId and rebuild the folder. The client keeps every jar, so the list
only changes the server.

## A new dev build

After `gto carry` into the new instance, download that release's server zip, run
`gto server <new instance> --zip <zip> --out <old folder> --tar` and move the archive
over the laptop's folder. Reapply the YSM clean-up, DH server values and check the
rules file before repacking. The world stays; back it up first, since dev builds warn
of corrupted saves. A new Forge version also changes the `unix_args.txt` path in
`gto-server.nix`.
