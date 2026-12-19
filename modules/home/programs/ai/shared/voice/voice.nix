#=====================================================================#
# KOKORO VOICE - SHARED LOCAL SPEECH FOR OPENCODE AND CLAUDE CODE
#=====================================================================#
# Loaded when opencode's voice plugin or Claude's voice mod is on. Clients
# reach the daemon through socketPath below; ai/AGENTS.md has the contract.
{
  config,
  lib,
  pkgs,
  user,
  ...
}: let
  voices = ["af_heart" "af_bella" "af_sarah" "af_aoede" "bf_emma"];

  #--- Kokoro-82M pinned to one Hugging Face commit; nothing downloads at runtime
  rev = "f3ff3571791e39611d31c381e3a41a3af07b4987";
  hf = file: hash:
    pkgs.fetchurl {
      url = "https://huggingface.co/hexgrad/Kokoro-82M/resolve/${rev}/${file}";
      inherit hash;
    };
  weights = pkgs.runCommandLocal "kokoro-82m-weights" {} ''
    mkdir -p $out/voices
    ln -s ${hf "config.json" "sha256-WrsB4kA7ByvwPQT94WBEPiCdeg2tSaQjvhUZa5tDwX8="} $out/config.json
    ln -s ${hf "kokoro-v1_0.pth" "sha256-SW26EY0aWPXz2y78iNvcIW4Eg/yJ/m5H7h8sU/GK0eQ="} $out/kokoro-v1_0.pth
    ln -s ${hf "voices/af_heart.pt" "sha256-CrVwm4/6sZv9hJzRHZj3W2CvdzMlOtDWexI4KhAstP8="} $out/voices/af_heart.pt
    ln -s ${hf "voices/af_bella.pt" "sha256-jLZOAvzI3gMnqOE4F+ScdslF7PAFLOrJfTCBSA6OSNY="} $out/voices/af_bella.pt
    ln -s ${hf "voices/af_sarah.pt" "sha256-Sb02TqO+nrPpaF6PmhVEjEiDESp8D/erE5+kCIsIzvk="} $out/voices/af_sarah.pt
    ln -s ${hf "voices/af_aoede.pt" "sha256-wDvRpMNxbC2Oqj1QAi9i1cMc+9bhWTOgCxf+/hOEHMQ="} $out/voices/af_aoede.pt
    ln -s ${hf "voices/bf_emma.pt" "sha256-0KQj3qv0pStPSTGMUXQsVOIbuJu76aEhQed1jdtdpwE="} $out/voices/bf_emma.pt
  '';

  #--- en_core_web_sm: misaki's English G2P otherwise tries to pip-install it
  python = pkgs.python3.withPackages (p: [
    p.kokoro
    p.soundfile
    p.numpy
    p.spacy-models.en_core_web_sm
  ]);

  stateDir = "${config.xdg.stateHome}/kokoro-voice";
in {
  #--- Clients read these; the Claude mod and opencode plugin get them substituted
  options.ai.voice = {
    socketPath = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = "${stateDir}/voice.sock";
      description = "Unix socket of the shared Kokoro voice daemon.";
    };
    instruction = lib.mkOption {
      type = lib.types.path;
      readOnly = true;
      default = ./speak-instruction.md;
      description = "Instruction that makes agents end a reply with a speak line.";
    };
  };

  config = {
    systemd.user.services.kokoro-voice = {
      Unit = {
        Description = "Kokoro speech for opencode and Claude Code";
        After = ["graphical-session.target" "pipewire.service"];
        PartOf = ["graphical-session.target"];
      };
      Service = {
        ExecStart = "${python}/bin/python -I ${./server.py}";
        Environment = [
          "KOKORO_WEIGHTS=${weights}"
          "KOKORO_SOCKET=${config.ai.voice.socketPath}"
          "KOKORO_STATE=${stateDir}/settings.json"
          "KOKORO_PW_PLAY=${lib.getExe' pkgs.pipewire "pw-play"}"
          "KOKORO_VOICES=${lib.concatStringsSep "," voices}"
          "KOKORO_VOICE=${user.ai.voice.voice}"
          "KOKORO_SPEED=${user.ai.voice.speed}"
          "KOKORO_VOLUME=${user.ai.voice.volume}"
          "PATH=${lib.makeBinPath [pkgs.espeak-ng]}"
          "HF_HUB_OFFLINE=1"
          "HF_HUB_DISABLE_TELEMETRY=1"
        ];
        # Owner-only, so the socket and settings stay private
        ExecStartPre = "${pkgs.coreutils}/bin/install -d -m 700 ${stateDir}";
        Restart = "on-failure";
        RestartSec = 5;
        Nice = 5;
      };
      Install.WantedBy = ["graphical-session.target"];
    };
  };
}
