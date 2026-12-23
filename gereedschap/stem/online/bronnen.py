#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt de opnames op waar de klanken van het spel uit geknipt zijn (staan in recept.json), en maakt er mono wav van. Wat er al staat slaat hij over.
  bronnen.py recept.json <map buiten git>       daarna: knip.py recept.json <map> spel/stem/ar
De tijden in het recept horen bij precies deze omzetting (ffmpeg, eigen snelheid van het bestand)."""
import json, os, subprocess, sys, time, urllib.request
KOP = {"User-Agent": "word-audio-bot/1.0 (small slow fetch of freely licensed pronunciation files) python-urllib/3"}
if len(sys.argv) != 3: sys.exit(__doc__)
doel = sys.argv[2]; os.makedirs(doel + "/ruw", exist_ok=True)
for naam, b in json.load(open(sys.argv[1], encoding="utf-8"))["bronnen"].items():
    wav, ruw = f"{doel}/{naam}.wav", f"{doel}/ruw/{naam}{os.path.splitext(b['geluid'])[1]}"
    if os.path.exists(wav): continue
    if not os.path.exists(ruw):
        g = urllib.request.urlopen(urllib.request.Request(b["geluid"], headers=KOP), timeout=300).read(); open(ruw, "wb").write(g); time.sleep(5)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", ruw, "-ac", "1", "-c:a", "pcm_s16le", wav], check=True); print(naam, "uit", b["adres"])
