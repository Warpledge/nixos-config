#=====================================================================#
# MUSE GLIMMER 1.5 30B (EXL3 / TABBYAPI)
#=====================================================================#
#- The same exl3-rdna4 recipe container as Qwen4, serving Muse
#- Glimmer 1.5 30B (3.0 bpw) with DFlash2 drafting and vision. The
#- image is built locally from recipe commit 613b4d2f (the published
#- ghcr image predates Muse-Glimmer support); weights live in
#- ~/.cache/exl3-rdna4/models and download on first start.
#- `glimmer start` defaults to 256k (128k for QUANT=3.5) and takes a
#- context like 512k; CTX, BATCH, DRAFT, VISION and QUANT=3.5 override
#- the defaults. Only
#- one EXL3 model runs at a time: starting this replaces Qwen4's
#- container (same name, port).
{
  lib,
  pkgs,
  user,
  ...
}: let
  image = "localhost/exl3-rdna4:glimmer";
  glimmer = pkgs.writeShellApplication {
    name = "glimmer";
    runtimeInputs = [pkgs.podman pkgs.curl pkgs.coreutils];
    text = ''
      image=${lib.escapeShellArg image}
      name=exl3-rdna4
      port=''${PORT:-8096}
      models=''${MODELS:-''${XDG_CACHE_HOME:-$HOME/.cache}/exl3-rdna4/models}
      action=''${1:-start}
      ctx_arg=''${2:-}
      quant=''${QUANT:-3.0}
      case "$quant" in
        3.0|3|3.0bpw) quant=3.0; model=glimmer ;;
        3.5|3.5bpw) quant=3.5; model=glimmer35 ;;
        *) echo "QUANT should be 3.0 or 3.5, not $quant" >&2; exit 2 ;;
      esac

      case "$action" in
        start) ;;
        stop)
          if podman container exists "$name"; then podman rm -f "$name" >/dev/null; fi
          echo "glimmer stopped"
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
            echo "glimmer is not running"
          fi
          exit 0
          ;;
        *)
          echo "usage: glimmer [start [CTX] | stop | logs | status]" >&2
          exit 2
          ;;
      esac

      if ! podman image inspect "$image" >/dev/null 2>&1; then
        echo "image $image is missing; build it from ~/.local/share/exl3-rdna4-recipe:" >&2
        echo "  podman build --security-opt label=disable -v \"\$PWD:/src:ro\" \\" >&2
        echo "    --build-arg RECIPE_URL=/src --build-arg RECIPE_COMMIT=613b4d2fbfc71c7fd1b5017ae96f32e8e5471fdf \\" >&2
        echo "    --build-arg MAX_JOBS=6 -f container/Dockerfile -t $image container" >&2
        exit 1
      fi

      if [ "$quant" = 3.5 ] && [ -z "$ctx_arg" ] && [ -z "''${CTX:-}" ]; then
        ctx=128k
      else
        ctx=''${ctx_arg:-''${CTX:-256k}}
      fi
      batch=''${BATCH:-1}
      draft=''${DRAFT:-dflash2}
      vision=''${VISION:-1}
      if [ "$draft" != dflash2 ] && [ "$draft" != none ]; then
        echo "DRAFT should be dflash2 or none, not $draft" >&2
        exit 2
      fi
      if [ "$vision" != 0 ] && [ "$vision" != 1 ]; then
        echo "VISION should be 0 or 1, not $vision" >&2
        exit 2
      fi

      if [ "$quant" = 3.5 ]; then
        main=Muse-Glimmer-1.5-30B-EXL3-3.5bpw
        dl=glimmer35
      else
        main=Muse-Glimmer-1.5-30B-EXL3-3.0bpw
        dl=glimmer
      fi
      if [ "$draft" = none ]; then
        dl="$dl-main"
      fi
      draft_dir="$models/draft/Muse-Glimmer-1.5-30B-assistant-EXL3-4.0bpw-mixed"
      if [ ! -f "$models/$main/.download-complete" ] ||
         { [ "$draft" != none ] && [ ! -f "$draft_dir/.download-complete" ]; }; then
        echo "Downloading Muse-Glimmer-1.5-30B ($quant bpw) weights into $models"
        mkdir -p "$models"
        podman run --rm -v "$models:/models" "$image" download "$dl"
      fi

      if podman container exists "$name"; then podman rm -f "$name" >/dev/null; fi
      podman run -d --name "$name" \
        --device /dev/kfd --device /dev/dri \
        --group-add keep-groups --security-opt label=disable \
        --shm-size 8g -p "127.0.0.1:$port:8096" \
        -v "$models:/models:ro" \
        -e "MODEL=$model" -e "CTX=$ctx" -e "BATCH=$batch" \
        -e "DRAFT=$draft" -e "VISION=$vision" \
        "$image" >/dev/null

      echo "Waiting for Muse Glimmer to load (about a minute on the first run)"
      for _ in $(seq 1 180); do
        if curl -fsS "http://127.0.0.1:$port/v1/models" >/dev/null 2>&1; then
          echo "Muse Glimmer is ready on http://127.0.0.1:$port/v1"
          echo "In opencode, pick Muse Glimmer 1.5 30B (EXL3) under the TabbyAPI provider."
          echo "TabbyAPI's own UI: http://127.0.0.1:$port/ui/"
          exit 0
        fi
        if [ "$(podman inspect --format '{{.State.Running}}' "$name" 2>/dev/null)" = false ]; then
          echo "glimmer stopped before it was ready; last log lines:" >&2
          podman logs --tail 30 "$name" >&2 || true
          exit 1
        fi
        sleep 2
      done
      echo "glimmer did not answer within 6 minutes; run 'glimmer logs'." >&2
      exit 1
    '';
  };
in {
  home.packages = [glimmer];

  #--- Muse Glimmer appears beside Qwen4 under the same TabbyAPI provider
  programs.opencode.settings = lib.mkIf user.opencode.enable {
    provider.tabby.models."Muse-Glimmer-1.5-30B-EXL3-3.0bpw" = {
      name = "Muse Glimmer 1.5 30B (EXL3)";
      limit = {
        context = 261888;
        output = 32768;
      };
    };
  };
}
