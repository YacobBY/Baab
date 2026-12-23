#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet klaar wat maak.py nodig heeft: een Python-omgeving, het stemprogramma VoxCPM2, de luisteraars en de meetmodellen. Ongeveer 18 GB in de werkmap, buiten git. Mag je opnieuw draaien.
#   STEM_WERK=<map> gereedschap/stem/inrichten.sh [amd]        (gewoonlijk tmp/stem-werk)       nodig: uv, ffmpeg, node, en een kaart van NVIDIA met 12 GB vrij, of `amd` voor een Strix Halo (ROCm)
# Staan de modellen er al voor Leesspel, dan is een verwijzing genoeg: ln -s <werkmap van Leesspel>/{venv,hf,torchhub,campplus.onnx} "$STEM_WERK"/
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WERK="${STEM_WERK:-$HIER/../../tmp/stem-werk}"; mkdir -p "$WERK/tinyasr"; WERK="$(cd "$WERK" && pwd)"; PY="$WERK/venv/bin/python"
[ -x "$PY" ] || uv venv --python 3.11 "$WERK/venv"
if [ "${1:-}" = amd ]; then uv pip install --python "$PY" --index-url https://repo.amd.com/rocm/whl/gfx1151/ --prerelease=allow torch torchaudio
else uv pip install --python "$PY" --index-url https://download.pytorch.org/whl/cu128 torch==2.9.1 torchaudio==2.9.1; fi
uv pip install --python "$PY" voxcpm==2.0.3 faster-whisper==1.2.1 librosa==0.11.0 pyloudnorm==0.2.0 soundfile==0.14.0 onnxruntime==1.32.0
export HF_HOME="$WERK/hf" HF_HUB_DISABLE_TELEMETRY=1
"$PY" - "$WERK" <<'PY'
import sys, os, torch
from huggingface_hub import snapshot_download, hf_hub_download
w = sys.argv[1]
snapshot_download("openbmb/VoxCPM2"); snapshot_download("Systran/faster-whisper-large-v3")
snapshot_download("jonatasgrosman/wav2vec2-large-xlsr-53-dutch", allow_patterns=["*.json", "pytorch_model.bin"], ignore_patterns=["language_model/*"])      # legt de tekst op het geluid
torch.hub.set_dir(w + "/torchhub"); torch.hub.load("tarepan/SpeechMOS:v1.2.0", "utmos22_strong", trust_repo=True)                                            # natuurlijkheid
if not os.path.exists(w + "/campplus.onnx"): os.symlink(hf_hub_download("FunAudioLLM/CosyVoice2-0.5B", "campplus.onnx"), w + "/campplus.onnx")               # stemafdruk
PY
# het oor van het spel: de rekenkern en de modellen van tinyasr
for f in tinyasr-relaxed.wasm nl-sv-no-da-is-af.tzf.gz silero_vad.onnx.gz ar.tzf.gz; do [ -e "$WERK/tinyasr/$f" ] || echo "zet nog in $WERK/tinyasr/: $f (zie oor/; het Nederlandse model komt uit Leesspel)"; done
echo "KLAAR: $WERK"
