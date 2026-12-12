# Qwen4 35B A3B through EXL3 and TabbyAPI

Qwen4 35B A3B on eclipse runs through the
[exl3-rdna4 recipe's](https://github.com/parth-thakre/exl3-rdna4-recipes)
container. The recipe wraps ExLlamaV3 with its RDNA4 patch and DFlash2
drafting, and TabbyAPI serves it on `http://127.0.0.1:8096/v1`.

The model is an EXL3 quant (`3.65bpw_h5_ng8`), a different format from the GGUF
files in LM Studio. llama.cpp cannot load it, and this server cannot load a
GGUF; the 30 GB Qwen4 GGUF has been removed.

## Files and the model

- The machine module is `machines/eclipse/ai/qwen4.nix`. It installs rootless
  Podman and the `qwen4` wrapper, pins the image by digest, and adds the opencode
  provider.
- The weights live in `~/.cache/exl3-rdna4/models`, outside the repo. They are
  about 39.6 GB. The main model is turboderp's
  `Qwen4-35B-A3B-exl3` at `4e07bf6`; the drafter is `RadixArk/Qwen4-35B-A3B-Dflash2`
  at `cb9d9b2`.
- The image is `ghcr.io/parth-thakre/exl3-rdna4` pinned to
  `sha256:62c37e3bc610578c5d79ec632f0b1c49c30d88ee523744aadfc7b69accce416d`.
  A newer recipe tag means updating that digest by hand.
- Rootless Podman talks to `/dev/kfd` and `/dev/dri`; no Docker daemon and no
  host ROCm are needed.

## Commands

```bash
qwen4 start        # 256k context, SPLIT=160, BATCH=4, DFlash2, vision on
qwen4 start 1m     # native 1M context, one slot, no vision, almost the whole card
qwen4 status
qwen4 logs
qwen4 stop
```

`qwen4 start` downloads the weights if they are missing, starts the container,
and waits for the API. It takes about a minute to load.

Environment variables override the defaults: `CTX` (for example `128k`),
`SPLIT`, `BATCH`, `VISION=0`, and `DRAFT=mtp` or `DRAFT=none`. `SPLIT` is the
number of routed experts per layer kept on the CPU. 160 is sized for the desktop
holding about 2.5 GB of VRAM; if the model runs out of memory, 176 frees more.
The 1M preset sets `BATCH=1`, `SPLIT=240`, `VISION=0` and needs the graphical
desktop logged out, because the card has to be nearly free.

The server and the desktop together hold about 14.5 GiB of VRAM; the server
alone is about 12 GiB. It does not start on boot, so games get the card back
after `qwen4 stop`.

## opencode

The provider `TabbyAPI (Qwen4 EXL3)` is in opencode's settings, with the model
id `Qwen4-35B-A3B-EXL3-3.65bpw` and a 261,888-token context. Start `qwen4`
before selecting it; TabbyAPI does not load on the first request. TabbyAPI's
own chat page is at `http://127.0.0.1:8096/ui/`.

## Why it is not in Omni Settings

The Tuning page builds llama.cpp flags, reads GGUF metadata and measures
llama-server. This server is ExLlamaV3, so the page cannot test or tune it. Its
settings are the wrapper's environment variables and the pinned container
config. llama-swap is off on eclipse, so the page is not shown there.

## Measured on eclipse

RX 9070 XT, Ryzen 7 5800X3D and 31 GiB RAM, with Niri, DMS and Zed open and the
browser closed. All runs use the 256k profile and the default seven CPU expert
threads.

- First response after a load: 26 tok/s.
- Warm, 512-token code responses: 56 to 60 tok/s.
- The same with the browser also open: 46 to 66 tok/s, depending on how many
  draft tokens the model accepts.
- `SPLIT=160` used 14.44 GiB of the card in total, including the desktop,
  leaving about 1.5 GiB.
- `SPLIT=144` was similar (58 tok/s) but used 14.92 GiB, so 160 keeps the
  headroom for 256k.
- Six or eight CPU expert threads dropped to 23 or 24 tok/s, so the default
  seven stays.

The recipe's [README](https://github.com/parth-thakre/exl3-rdna4-recipes) (read
2026-12-12) reports 158 to 180 tok/s on a Ryzen 7 9700X with AVX-512 and DDR5.
The 5800X3D is AVX2 and DDR4, and the recipe's notes say the AVX2 CPU expert
kernels are untested.
