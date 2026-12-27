#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De Arabische stem van verhaal 4: laat Fish Audio Drama 3 (Fish Audio Community License 1.0, "Built with Fish Audio") op je eigen computer een letter, woord of groet een aantal keer zeggen. Er gaat niets naar buiten.
  BAAB_DRAMA=<map> python3 drama.py <uitmap> <rondes> <voorbeeld> <ding>=<tekst>...      bijvoorbeeld: drama.py tmp/nieuw 12 stip-E "woord_sjaaj=[excited] شَايْ!"
In <map>: audiocpp_cli (https://github.com/0xShug0/audio.cpp, gebouwd met Vulkan en alleen fish_drama3), en het model drama-3-light-Q4_K_S.gguf (25 GB, met LICENSE en NOTICE ernaast).
<voorbeeld>: voorbeeld/drama/<voorbeeld>.flac, onze eigen stem die eerst Arabisch zegt en dan Nederlands. Alleen Nederlands geeft slecht Arabisch. stip-E is stip-M met hardere hoge tonen: helderder.
Geeft <uitmap>/<ding>__<voorbeeld>-<ronde>.wav, 44,1 kHz. Een poging duurt twee tellen. Welke goed is zeggen de oren (../oren.py, ../online/naluisteren.py) en de metingen in LEESMIJ.md; daarna gaat hij naar bron/ en keus.json."""
import sys, os, json, subprocess; HIER = os.path.dirname(os.path.abspath(__file__)); V = HIER + "/voorbeeld/drama"
def zaad(ronde, vorm=""): return 1000 * ronde + sum(map(ord, vorm)) % 97       # in keus.json staat het zaad erbij
def main():
    if len(sys.argv) < 5: sys.exit(__doc__)
    uit, rondes, wie = sys.argv[1], int(sys.argv[2]), sys.argv[3]; os.makedirs(uit, exist_ok=True); D = os.environ["BAAB_DRAMA"]; w = os.path.abspath(f"{uit}/{wie}.wav")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{V}/{wie}.flac", w], check=True); zegt = json.load(open(V + "/tekst.json", encoding="utf-8"))[wie]
    R = [dict(id=f"{d}__{wie}-{r:03d}", text=t, seed=zaad(r), voice_ref=w, reference_text=zegt) for r in range(1, rondes + 1) for d, t in (a.split("=", 1) for a in sys.argv[4:])]
    q = uit + "/vraag.json"; json.dump(dict(requests=R), open(q, "w", encoding="utf-8"), ensure_ascii=False)
    opties = [x for o in ("cpu_expert_layers=0", "fused_moe=true", "device_sampling=true", "kv_cache_alignment=256") for x in ("--session-option", "fish_drama3." + o)]
    sys.exit(subprocess.run([D + "/audiocpp_cli", "--task", "clon", "--family", "fish_drama3", "--model", D + "/drama-3-light-Q4_K_S.gguf", "--backend", "vulkan", "--threads", "6", "--request-sequence", q, "--out-dir", uit, *opties]).returncode)
if __name__ == "__main__": main()
