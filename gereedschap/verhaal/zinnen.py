#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Toetst spel/verhaal/zinnen.json:  python3 zinnen.py
Elke zin hoogstens negen woorden, en letterlijk zo in docs/VERHAAL.md (behalve wat hieronder bij ERBIJ staat). Zegt ook welke opname er nog mist."""
import json, re, sys
from pathlib import Path
W = Path(__file__).resolve().parents[2]
z = json.loads((W / "spel/verhaal/zinnen.json").read_text())["zinnen"]
verhaal = set(re.findall(r"«([^»]*)»", (W / "docs/VERHAAL.md").read_text()))
ERBIJ = {"Hoi Alif! Kom je kijken?", "Hoi Baa! Kom je kijken?", "Dit bord wacht nog op Baa.", "Dit bord wacht nog op Alif."}
fout = 0
for i, r in z.items():
    if not re.fullmatch(r"[a-z0-9_]+", i): print("FOUT  id:", i); fout += 1
    if len(r["tekst"].split()) > 9: print("FOUT  meer dan negen woorden:", i, r["tekst"]); fout += 1
    if r["tekst"] not in verhaal | ERBIJ and not r.get("eigen"): print("FOUT  staat niet in VERHAAL.md:", i, r["tekst"]); fout += 1
mist = [i for i, r in z.items() if r.get("stem", True) and not (W / f"spel/stem/nl/{i}.ogg").exists()]
print(f"{len(z)} zinnen, {fout} fout; nog geen opname van {len(mist)}" + (": " + " ".join(mist[:8]) + (" ..." if len(mist) > 8 else "") if mist else ""))
sys.exit(1 if fout else 0)
