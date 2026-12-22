# eclipse

warpledge's desktop: Ryzen 7 5800X3D, RX 9070 XT, a 280Hz OLED and a 144Hz monitor.

## Hardware

AMD-only (RX 9070 XT direct rendering), performance governor. Suspend is disabled because
the RX 9070 XT doesn't resume cleanly. LACT runs with amdgpu overdrive on (`ppfeaturemask`
is the kernel default plus the overdrive bit), set in `hardware/gpu.nix`. GameMode has no
`gpu` section: its `amd_performance_level = "high"` pinned the card to the 2400 MHz game
clock (about 20% slower in Superposition), so don't add it back.

The laptop, which hosts the Minecraft servers, is reachable from here with `ssh legion`. Read
"Reaching it from the desktop" in `machines/legion/CLAUDE.md` before using it.

## Where its config lives

- `default.nix` — the governor, suspend off, DDC/CI brightness (`i2c`), and the
  desktop-only home-manager modules in `games/` (xsystem4, Tobira)
- `ai/qwen4.nix` — Qwen4 35B A3B through EXL3/TabbyAPI (`qwen4 start`) and its
  opencode provider; Omni Settings' Tuning page does not manage it
- `ai/glimmer.nix` — Muse Glimmer 1.5 30B through the same EXL3/TabbyAPI
  container (`glimmer start`), built locally from recipe commit `613b4d2f`;
  shares the container and port with Qwen4, so one runs at a time
- `hardware/gpu.nix` — LACT, overdrive and the DMS GPU widget
- `hardware/storage.nix` — unlocks the LUKS game drives after boot from key files on the
  encrypted root (crypttab)
- `wm/niri.nix` — monitors and the DMS bars
