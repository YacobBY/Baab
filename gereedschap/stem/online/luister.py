#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet opnames achter elkaar in een mp3, met een tel stilte ertussen, zodat een mens in een halve minuut kan horen of ze kloppen.
  luister.py uit.mp3 spel/stem/ar naam_baa klank_baa naam_alif ...       een cijfer ertussen (0.4) is een eigen pauze in tellen
  luister.py uit.mp3 spel/stem/ar hoofdstukje1                            alles van hoofdstukje 1, in de volgorde van het verhaal"""
import subprocess, sys, os, numpy as np, soundfile as sf
RIJ = {"hoofdstukje1": "naam_baa klank_baa  naam_alif klank_alif  naam_baa 0.5 naam_alif 0.5 naam_baa  stuk_baa 0.5 klank_baa  woord_baab  naam_taa naam_thaa".split()}
if len(sys.argv) < 4: sys.exit(__doc__)
uit, bron, rij = sys.argv[1], sys.argv[2], RIJ.get(sys.argv[3], sys.argv[3:]); a, sr, tijd, wacht = [np.zeros(12000)], 24000, .5, None
for i, n in enumerate(rij):
    try: float(n); continue
    except ValueError: pass
    x, s = sf.read(n if os.path.exists(n) else os.path.join(bron, n + ".ogg")); assert s == sr, n
    p = 1.0
    if i + 1 < len(rij):
        try: p = float(rij[i + 1])
        except ValueError: pass
    print(f"{tijd:5.1f} s  {n}"); a += [x, np.zeros(int(p * sr))]; tijd += len(x) / sr + p
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-c:a", "libmp3lame", "-q:a", "2", uit], input=np.concatenate(a).astype("<f4").tobytes(), check=True)
print(f"{tijd:5.1f} s in totaal -> {uit}")
