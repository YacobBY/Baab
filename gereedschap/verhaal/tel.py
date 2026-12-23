#!/usr/bin/env python3
"""Telt wat er in docs/VERHAAL.md staat, zodat de tabellen achterin kloppen:  python3 tel.py
Per hoofdstukje: hoe vaak het kind iets hardop zegt (naar soort) en schrijft (per letter, vorm en hulp), en hoeveel Nederlandse zinnen er klinken en van wie.
Meldt ook elke zin van meer dan negen woorden, en of de aantallen in de koppen van de lijsten kloppen."""
import re, sys
from collections import Counter
from pathlib import Path
tekst = (Path(__file__).resolve().parents[2] / "docs" / "VERHAAL.md").read_text()
delen = re.split(r"^## ", tekst, flags=re.M)
SOORT = ["nazeggen", "roepen na schrijven", "roepen", "lezen"]
hardop = {}; geschreven = Counter(); zelf = Counter(); zinnen = Counter(); wie = Counter(); lang = []
def tel_zinnen(stuk, waar):
    spreker = "Stip"                                   # hints en vaste zinnen zijn van Stip; elke regel begint weer bij haar
    for m in re.finditer(r"(\n)|\*\*([A-Z][a-z]+)(?::\*\*|\*\*(?: \([^)]*\))?:)|«([^»]*)»", stuk):
        if m.group(1): spreker = "Stip"; continue
        if m.group(2): spreker = m.group(2); continue
        zinnen[waar] += 1; wie[spreker] += 1
        if len(m.group(3).split()) > 9: lang.append(m.group(3))
for d in delen:
    kop = d.split("\n", 1)[0]
    if kop.startswith("Hoofdstukje"):
        nr = kop.split(".")[0].split()[1]; hardop[nr] = Counter(re.findall(r"\*\*\[(nazeggen|roepen na schrijven|roepen|lezen)\]\*\*", d))
        zelf.update(re.findall(r"\*\*\[roepen\]\*\* \"(\w+)\"", d))
        for l, v, h in re.findall(r"\*\*\[schrijven\]\*\* (?:het )?([\w-]+), (\w+), \*(\w+)\*", d): geschreven[(l, v)] += 1; geschreven[(l, h)] += 1; geschreven[(l, "samen")] += 1
        assert len(re.findall(r"\*\*\[schrijven\]\*\*", d)) == len(re.findall(r"\*\*\[schrijven\]\*\* (?:het )?[\w-]+, \w+, \*\w+\*", d)), "een [schrijven] zonder letter, vorm en hulp in hoofdstukje " + nr
        verhaal = re.split(r"^### (?:Waar alles is|Als het anders loopt|Hints)", d, flags=re.M)[0]
        tik = re.search(r"^### Waar je op kunt tikken.*?(?=^### )", verhaal, flags=re.M | re.S)
        tel_zinnen(verhaal.replace(tik.group(0), "") if tik else verhaal, "verhaal " + nr); tel_zinnen(d.replace(verhaal, "") + (tik.group(0) if tik else ""), "tikken, hints en anders " + nr)
    elif kop.startswith("Zo lees je dit"): tel_zinnen(re.sub(r"«Zo»", "", d), "vaste zinnen")
print("HARDOP    " + "  ".join(f"{s:>20}" for s in SOORT))
for nr, c in hardop.items(): print(f"  {nr}       " + "  ".join(f"{c[s]:>20}" for s in SOORT))
print("  samen   " + "  ".join(f"{sum(c[s] for c in hardop.values()):>20}" for s in SOORT))
alles = sum(sum(c.values()) for c in hardop.values()); woord = sum(c["lezen"] for c in hardop.values()); print(f"  {alles} keer hardop, waarvan {alles - woord} een losse letter. Zelf herkend per letter: {dict(zelf)}")
print("GESCHREVEN")
for l in ["Baa", "Alif", "Noen", "Raa", "a-streepje"]: print(f"  {l:11}" + "  ".join(f"{k} {geschreven[(l, k)]}" for k in ["los", "vooraan", "achteraan", "boven", "samen", "gleuf", "pijlen", "hoofd"]))
print("  letters:", sum(geschreven[(l, "samen")] for l in ["Baa", "Alif", "Noen", "Raa"]), " streepjes:", geschreven[("a-streepje", "samen")])
print("ZINNEN   ", sum(zinnen.values()), "samen"); [print(f"  {k}: {v}") for k, v in sorted(zinnen.items())]; print("  per stem:", dict(wie))
print("  langer dan negen woorden:", lang or "geen")
fout = 0
for kop, n, rest in re.findall(r"^(In de tas|In de wereld) \((\d+)\): (.*)$", tekst, flags=re.M):
    k = len(re.sub(r"\([^)]*\)", "", rest).rstrip(".").split(";")); print(f"LIJST     {kop}: {k} geteld, {n} in de kop"); fout += k != int(n)
m = re.search(r"### Arabische opnames \((\d+)\)(.*?)^De toeter", tekst, flags=re.M | re.S); k = sum(int(x) for x in re.findall(r"\| (\d+) \|$", m.group(2), flags=re.M)); print(f"LIJST     Arabische opnames: {k} geteld, {m.group(1)} in de kop"); fout += k != int(m.group(1))
sys.exit(1 if fout or lang else 0)
