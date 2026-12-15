#=====================================================================#
# LOCAL AI MODELS
#=====================================================================#
#- The models a user's localAi settings can pick, served by llama-swap
#- (home/programs/ai/local/llama-swap.nix). Each file is found by `match` inside
#- `dir` under ~/.lmstudio/models, where LM Studio saves a download of the
#- `dir` repo. `tuned.<profile>` holds offload measured on that GPU
#- (gpu-profiles.nix); lib/local-ai.nix turns it into flags per machine,
#- where a machine's localModels block can add models and change tuning.
#- Omni Settings' labels and download notes are in its descriptions.json.
{
  #--------------------------------------------------------------------#
  #-- Models
  #--------------------------------------------------------------------#
  #--- `args` start the server; `think`, `fast` and the optional `chat` are request
  #--- parameters llama-swap forces on <name> and its <name>-instruct and <name>-chat
  #--- aliases, so all three share one loaded model
  #--- `tuned` fields: gpuLayers (-ngl), loadMode, cpuMoe (--n-cpu-moe), batch (-ub),
  #--- cacheRam, fitTarget, and context or cache in place of the model's own
  #--- loadMode "none": experts in RAM read into memory, not paged in from the file
  #--- `cache`, optional: the KV cache type in place of q8_0
  models = {};

  #--------------------------------------------------------------------#
  #-- Inline Suggestion Models (Zed)
  #--------------------------------------------------------------------#
  #--- CPU only, so the coding model keeps the VRAM; `format` is Zed's prompt_format
  edit = {
    "sweep-next-edit-1.5b" = {
      name = "Sweep Next-Edit 1.5B";
      dir = "sweepai/sweep-next-edit-1.5B";
      match = "*.gguf";
      format = "sweep";
      context = 32768; # Zed's prediction prompts reach ~16K
    };
    #--- Fill-in-the-middle only: completes at the cursor, no edits elsewhere
    "qwen2.5-coder-1.5b" = {
      name = "Qwen2.5 Coder 1.5B";
      dir = "ggml-org/Qwen2.5-Coder-1.5B-Q8_0-GGUF";
      match = "*.gguf";
      format = "qwen";
      context = 8192;
    };
  };
}
