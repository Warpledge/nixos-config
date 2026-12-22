# legion

warpledge's laptop, a Legion Slim 5: Ryzen 7 7735HS, hybrid AMD 680M and RTX 4070, a
1600p 165Hz panel. It doubles as the Minecraft server host.

## Hardware

TLP power management; conservation mode comes from `battery.chargeLimit` in `settings.nix`,
not TLP. The hybrid GPU defaults to the 680M; route an app to the RTX 4070
with `nvidia-offload <app>`. As the server host, sleep, suspend and hibernate are off, the
lid and power key are ignored, and DMS auto-lock is off under niri.

## Where its config lives

- `hardware/gpu.nix` and `wm/niri.nix` — PRIME offload and the WM's GPU variables
- `default.nix` — `nixpkgs.config.cudaCapabilities = ["8.9"]`, so the CUDA llama.cpp
  (`localModels.backend = "cuda"` and the `rtx-4070-laptop` profile in `settings.nix`)
  compiles for the 4070 alone; CUDA reaches the card without `nvidia-offload`
- `hardware/swapfile.nix`
- `hardware/storage.nix` — the second NVMe (SK Hynix) as LUKS storage on `/mnt/storage`,
  unlocked after boot from a key file on the encrypted root (crypttab). Not imported yet:
  the drive still holds an old EFI and ext4 `root`, with no `storage` partition
- `minecraft-servers/` — GTNH, GregTech Odyssey and TerraFirmaGreg server definitions
  (the GTO folder is built on the desktop by `gto server`), plus `mcservers.nix`,
  an fzf picker over them. These terminal commands are a fallback: warpledge runs the
  servers from Omni Server (below). It's a **home-manager** module injected from `default.nix`
  through `home-manager.users.${machine.mainUser}.imports`, not a NixOS module, since the
  servers live in the main user's `~/Documents`. Their notes are in
  `docs/personal/gaming/minecraft_servers/`.

## Reaching it from the desktop

`ssh legion` on eclipse (warpledge's request, 2026-12-21), and `ssh legion '<command>'`,
`scp` or `rsync` for agents. LAN only: the firewall rule in `default.nix` and `from=` on the
key in `settings.nix` both accept eclipse's address alone, and eclipse's `default.nix` holds
this laptop's. If one moves, change it in all three places. The addresses come from DHCP with
no reservation: turning on the router's Manual Assignment cut the internet
on 2026-12-21, cause unknown. Both have kept theirs since; on cable the MAC stays the same.

- For warpledge, Moonlight on eclipse shows this laptop's desktop through Sunshine, limited
  to eclipse's address in `default.nix` too. It needs someone logged in here, and its web page
  (login, pairing PIN) opens only on the laptop, at `https://localhost:47990`.
- The live servers are here, in `~/Documents/Minecraft_Servers/`. The folders of the same name
  on eclipse are copies.
- Reading files, logs and status needs no permission. Ask before stopping or restarting a
  server, and before changing a world, player data or a server's configs or mods; back up
  what the change touches first, and check who's online before a stop.
- **Omni Server launches and manages the servers** (warpledge, 2026-12-22), not the tmux
  commands (`gtoserver`, `gtnh`, `tfg`, `mcservers`), whose servers it can't control. Over ssh,
  use what its buttons do: `systemctl --user start|stop|status omni-server@<id>`, the id being
  the file name in `~/.config/omni-server/servers/`. Read the server folder's `logs/latest.log`
  or `~/.local/state/omni-server/<id>/console.log`.
- Rebuilds here stay with warpledge, as on eclipse.

## Troubleshooting the GPU

`lspci | grep -i vga`, `env | grep -E 'DRI|VDPAU|LIBVA|VK'`. Verify offload with
`nvidia-offload glxinfo | grep "OpenGL renderer"`.
