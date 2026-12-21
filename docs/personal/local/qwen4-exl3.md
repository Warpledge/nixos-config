# Qwen4 35B A3B and Muse Glimmer 1.5 30B through EXL3 and TabbyAPI

Qwen4 35B A3B and Muse Glimmer 1.5 30B on eclipse run through the
[exl3-rdna4 recipe's](https://github.com/parth-thakre/exl3-rdna4-recipes)
container. The recipe wraps ExLlamaV3 with its RDNA4 patch and DFlash2 drafting,
and TabbyAPI serves one model at a time on `http://127.0.0.1:8096/v1`.

The models are EXL3 quants, a different format from the GGUF files in LM Studio.
llama.cpp cannot load them, and this server cannot load a GGUF; the 30 GB Qwen4
GGUF has been removed. The two wrappers share the container name `exl3-rdna4`
and port 8096, so starting one replaces the running one.

## Files and the models

- The machine modules are `machines/eclipse/ai/qwen4.nix` and
  `machines/eclipse/ai/glimmer.nix`. They install rootless Podman and the
  `qwen4` and `glimmer` wrappers, and add the opencode providers.
- The weights live in `~/.cache/exl3-rdna4/models`, outside the repo. The Qwen4
  weights are about 39.6 GB: turboderp's `Qwen4-35B-A3B-exl3` at `4e07bf6` and
  the drafter `RadixArk/Qwen4-35B-A3B-Dflash2` at `cb9d9b2`.
- Muse Glimmer 1.5 3.0 bpw (256k capable) is about 16.3 GB with its drafter:
  Honkware's `Muse-Glimmer-1.5-30B-exl3-3.0bpw` at `ab2610e` and
  aktor-lab's `Muse-Glimmer-1.5-30B-assistant-EXL3-4.0bpw-mixed` at `8412b27`.
  The 3.5 bpw 128k variant is about 17.9 GB (`QUANT=3.5`).
- The Qwen4 image is `ghcr.io/parth-thakre/exl3-rdna4` pinned to
  `sha256:62c37e3bc610578c5d79ec632f0b1c49c30d88ee523744aadfc7b69accce416d`.
  Muse Glimmer needs the recipe's 2026-12-20 commit `613b4d2f`, newer than that
  published image, so it is built locally as `localhost/exl3-rdna4:glimmer`
  from the recipe clone in `~/.local/share/exl3-rdna4-recipe`:

  ```bash
  cd ~/.local/share/exl3-rdna4-recipe
  podman build --security-opt label=disable -v "$PWD:/src:ro" \
    --build-arg RECIPE_URL=/src \
    --build-arg RECIPE_COMMIT=613b4d2fbfc71c7fd1b5017ae96f32e8e5471fdf \
    --build-arg MAX_JOBS=6 -f container/Dockerfile \
    -t localhost/exl3-rdna4:glimmer container
  ```

- Rootless Podman talks to `/dev/kfd` and `/dev/dri`; no Docker daemon and no
  host ROCm are needed.

## Commands

```bash
qwen4 start          # 256k context, SPLIT=160, BATCH=4, DFlash2, vision on
qwen4 start 1m       # native 1M context, one slot, no vision, almost the whole card

glimmer start        # Muse Glimmer 3.0 bpw, 256k context, one slot, DFlash2, vision on
glimmer start 512k   # another context size
DRAFT=none glimmer start 256k  # no drafter, frees about 1.7 GiB of VRAM
DRAFT=none glimmer start 512k  # 512k without drafting, about 0.6 GiB free
QUANT=3.5 glimmer start        # 3.5 bpw preset at 128k

qwen4 status
qwen4 logs
qwen4 stop
glimmer status
glimmer logs
glimmer stop
```

Each `start` downloads the weights if they are missing, starts the container,
and waits for the API. Qwen4 takes about a minute to load.

Environment variables override the defaults: `CTX`, `BATCH`, `DRAFT`
(`dflash2`, `none`, or for Qwen4 `mtp`), `VISION`, `QUANT` (`3.0` or `3.5`),
`PORT` and `MODELS`. For Qwen4, `SPLIT` is the number of routed experts per
layer kept on the CPU (160 is sized for the desktop holding about 2.5 GB of
VRAM; 176 frees more). Qwen4's 1M preset sets `BATCH=1`, `SPLIT=240`,
`VISION=0` and needs the graphical desktop logged out, because the card has to
be nearly free.

The Qwen4 server and desktop together hold about 14.5 GiB of VRAM; the server
alone is about 12 GiB. Neither server starts on boot, so games get the card
back after `qwen4 stop` or `glimmer stop`.

## opencode

The provider `TabbyAPI (Qwen4 EXL3)` is in opencode's settings. Start `qwen4`
before picking `Qwen4 35B A3B (EXL3)` (`Qwen4-35B-A3B-EXL3-3.65bpw`, 261,888
token context); start `glimmer` before picking `Muse Glimmer 1.5 30B (EXL3)`
(`Muse-Glimmer-1.5-30B-EXL3-3.0bpw`, 261,888 token context). TabbyAPI does not
load on the first request. TabbyAPI's own chat page is at
`http://127.0.0.1:8096/ui/`.

## Omni Settings

The AI tab has two control pages on eclipse, Qwen4 and Glimmer. Each shows the
container state, the card's VRAM, the model and context settings, and calls the
wrapper for Start, Stop and Logs. Glimmer offers Start 256K, Start 256K without
drafting and Start 512K without drafting. They have no settings of their own:
the wrapper is the source of truth.

## Why they are not in Tuning

The Tuning page builds llama.cpp flags, reads GGUF metadata and measures
llama-server. This server is ExLlamaV3, so the page cannot test or tune it. Its
settings are the wrapper's environment variables and the recipe's config
profiles. llama-swap is off on eclipse, so the page is not shown there.

## Measured on eclipse

RX 9070 XT, Ryzen 7 5800X3D and 31 GiB RAM, with Niri, DMS and Zed open and the
browser closed. All Qwen4 runs use the 256k profile and the default seven CPU
expert threads.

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

Muse Glimmer 1.5, measured 2026-12-20 on the same desktop with Niri and DMS
open:

- `glimmer start` (3.0 bpw, 256k, one slot, DFlash2, vision on) loaded in
  about 20 s. The card held 15.2 GiB of its 15.9 GiB after load and 15.7 GiB
  after two short replies, leaving about 0.25 GiB for other apps.
- A warm Python code prompt (175 prompt tokens, 300 output tokens, reasoning
  effort low) decoded at 132 tok/s, with prefill at 1,029 tok/s. The first
  reply after loading compiled kernels ran at 44 tok/s.
- `DRAFT=none` at 256k held 13.9 GiB after the same warm prompt and decoded at
  45 tok/s, with prefill at 1,094 tok/s.
- `DRAFT=none` at 512k loaded and held 15.3 GiB, leaving about 0.6 GiB free.
  1024k (1M) failed with `Insufficient VRAM in split for model and cache`.
- The recipe's host benchmarks report 128.2 tok/s solo coding at xhigh on a
  dedicated card (3.0 bpw, 256k), and 43.6 tok/s with drafting off.
