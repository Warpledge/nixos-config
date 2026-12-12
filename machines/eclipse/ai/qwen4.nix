#=====================================================================#
# QWEN4 35B A3B (EXL3 / TABBYAPI)
#=====================================================================#
#- The exl3-rdna4 recipe's container on the RX 9070 XT: ExLlamaV3 with its
#- RDNA4 patch and DFlash2 drafting, served by TabbyAPI. Podman runs it
#- rootless; the 39.6 GB EXL3 weights live in ~/.cache/exl3-rdna4/models,
#- outside the repo, and download on the first start.
#- `qwen4 start` is the 256k profile sized for the desktop; `qwen4 start 1m`
#- is the native 1M preset, which needs the card nearly free.
#- Omni Settings' Tuning page is llama.cpp only; this server's knobs are
#- CTX, SPLIT, BATCH, DRAFT and VISION on the wrapper.
{
  lib,
  pkgs,
  user,
  ...
}: let
  image = "ghcr.io/parth-thakre/exl3-rdna4@sha256:62c37e3bc610578c5d79ec632f0b1c49c30d88ee523744aadfc7b69accce416d";
  qwen4 = pkgs.writeShellApplication {
    name = "qwen4";
    runtimeInputs = [pkgs.podman pkgs.curl pkgs.coreutils];
    text = ''
      image=${lib.escapeShellArg image}
      name=exl3-rdna4
      port=''${PORT:-8096}
      models=''${MODELS:-''${XDG_CACHE_HOME:-$HOME/.cache}/exl3-rdna4/models}
      action=''${1:-start}
      mode=''${2:-}
      if [ "$action" = 1m ]; then
        mode=1m
        action=start
      fi

      case "$action" in
        start) ;;
        stop)
          if podman container exists "$name"; then podman rm -f "$name" >/dev/null; fi
          echo "qwen4 stopped"
          exit 0
          ;;
        logs)
          podman logs -f "$name"
          exit 0
          ;;
        status)
          if podman container exists "$name"; then
            podman ps --filter "name=$name" --format '{{.Status}}'
            if curl -fsS "http://127.0.0.1:$port/v1/models" >/dev/null 2>&1; then
              echo "serving http://127.0.0.1:$port/v1"
            else
              echo "container is running but the API is not ready yet"
            fi
          else
            echo "qwen4 is not running"
          fi
          exit 0
          ;;
        *)
          echo "usage: qwen4 [start [1m] | stop | logs | status]" >&2
          exit 2
          ;;
      esac

      ctx=''${CTX:-256k}
      if [ "$mode" = 1m ]; then ctx=1m; fi
      run_env=(-e "CTX=$ctx")
      if [ "$ctx" = 1m ] || [ "$ctx" = 1M ]; then
        if [ -n "''${SPLIT:-}" ]; then run_env+=(-e "SPLIT=$SPLIT"); fi
        if [ -n "''${BATCH:-}" ]; then run_env+=(-e "BATCH=$BATCH"); fi
        if [ -n "''${VISION:-}" ]; then run_env+=(-e "VISION=$VISION"); fi
      else
        run_env+=(-e "SPLIT=''${SPLIT:-160}" -e "BATCH=''${BATCH:-4}")
        if [ -n "''${VISION:-}" ]; then run_env+=(-e "VISION=$VISION"); fi
      fi
      if [ -n "''${DRAFT:-}" ]; then run_env+=(-e "DRAFT=$DRAFT"); fi

      if [ ! -f "$models/Qwen4-35B-A3B-EXL3-3.65bpw/.download-complete" ]; then
        echo "Downloading the Qwen4 EXL3 weights (~39.6 GB) into $models"
        mkdir -p "$models"
        podman run --rm -v "$models:/models" "$image" download qwen4
      fi

      if podman container exists "$name"; then podman rm -f "$name" >/dev/null; fi
      podman run -d --name "$name" \
        --device /dev/kfd --device /dev/dri \
        --group-add keep-groups --security-opt label=disable \
        --shm-size 8g -p "127.0.0.1:$port:8096" \
        -v "$models:/models:ro" "''${run_env[@]}" "$image" >/dev/null

      echo "Waiting for TabbyAPI to load (about a minute on the first run)"
      for _ in $(seq 1 180); do
        if curl -fsS "http://127.0.0.1:$port/v1/models" >/dev/null 2>&1; then
          echo "Qwen4 is ready on http://127.0.0.1:$port/v1"
          echo "In opencode, pick Qwen4 35B A3B (EXL3) under the TabbyAPI provider."
          echo "TabbyAPI's own UI: http://127.0.0.1:$port/ui/"
          exit 0
        fi
        sleep 2
      done
      echo "qwen4 did not answer within 6 minutes; run 'qwen4 logs'." >&2
      exit 1
    '';
  };
in {
  home.packages = [pkgs.podman qwen4];

  #--- Podman reads this before any image, including the pinned recipe image
  home.file.".config/containers/policy.json".text = ''
    {"default":[{"type":"insecureAcceptAnything"}]}
  '';

  #--- Qwen4 appears beside the llama-swap models; the server must be running
  programs.opencode.settings = lib.mkIf user.opencode.enable {
    provider.tabby = {
      npm = "@ai-sdk/openai-compatible";
      name = "TabbyAPI (Qwen4 EXL3)";
      options.baseURL = "http://127.0.0.1:8096/v1";
      models."Qwen4-35B-A3B-EXL3-3.65bpw" = {
        name = "Qwen4 35B A3B (EXL3)";
        limit = {
          context = 261888;
          output = 32768;
        };
      };
    };
  };
}
