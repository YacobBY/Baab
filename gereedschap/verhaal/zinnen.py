#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Toetst spel/verhaal/zinnen.json:  python3 zinnen.py
Elke zin hoogstens negen woorden, en letterlijk zo in docs/VERHAAL.md, VERHAAL-2.md, VERHAAL-3.md, VERHAAL-4.md, VERHAAL-5.md, VERHAAL-6.md, VERHAAL-7.md of VERHAAL-8.md (behalve wat hieronder bij ERBIJ staat). Zegt ook welke opname er nog mist.
Een zin met "vervalt" staat niet meer in het verhaal, maar een hoofdstukje dat nog niet verbouwd is noemt hem nog. Is dat klaar, dan klaagt namen.py dat niemand hem gebruikt: haal hem dan weg, met zijn opname.
Tussen accolades staat wat de Arabische stem zegt: "Hij heet {Baa}." of "{Baab|woord_baab}. Dat is een deur." (spel/kern/zinnen.gd). Een letternaam of leeswoord die er zonder accolades in staat is een fout."""
import json, re, sys
from pathlib import Path
W = Path(__file__).resolve().parents[2]
z = json.loads((W / "spel/verhaal/zinnen.json").read_text())["zinnen"]
verhaal = {t for d in ("VERHAAL.md", "VERHAAL-2.md", "VERHAAL-3.md", "VERHAAL-4.md", "VERHAAL-5.md", "VERHAAL-6.md", "VERHAAL-7.md", "VERHAAL-8.md", "VERHAAL-11.md", "VERHAAL-14.md", "VERHAAL-17.md", "VERHAAL-20.md") for t in re.findall(r"«([^»]*)»", (W / "docs" / d).read_text())}
LETTERS = "Baa Alif Noen Raa Taa Waaw Daal Jaa Kaaf Laam Miem Sien Sjien Thaa Zaaj Haa Chaa Djiem Dhaal Faa Qaaf Ajn Ghajn Saad Zaa Daad".split(); ERBIJ = {f"Hoi {l}! Kom je kijken?" for l in LETTERS} | {f"Dit bord wacht nog op {l}." for l in LETTERS} | {"Jasaar! Die kant op! Ik… slaap…", "Zet hem maar ergens neer!"}      # de plekjes van een letter (ONTWERP.md, "Een hand geven"), en de haan, als het kind bij de wijzer Sien koos
PLEK = re.compile(r"\{([^{}|]*)(?:\|([^{}]*))?\}"); kaal = lambda t: PLEK.sub(r"\1", t)
LOS = re.compile(r"\b(Baa|Alif|Noen|Raa|Taa|Waaw|Daal|Jaa|Kaaf|Laam|Miem|Sien|Thaa|Zaaj|Dhaal|Sjien|Baab|Naab|Naa|Ra|Na(?! de )|Ri|Rie|Boe|Toet|Banaat|Nabaat|Jad|Baried|Noer|Kitaab|Laa|Lajl|Jawm|Tamr|Namir|Samak|Ism|Maa|Anta|Anti|Antoem|Anaa|Arnab|Jamien|Jasaar|Aw|Sarier|Haa|Sjaaj|Sjams|Boem|Thoem|Nawm|Kathier|Kabier|Doebb|Mawz|Lawz|Karaz|Zajtoen|Soekkar|Thiejaab|Hoenaa|Hoewa|Hieja|Hirr|Nahr|Doekkaan|Chaa|Djiem|Faa|Hibr|Choebz|Chajr|Chajra|Djisr|Djabal|Djaras|Dhahaba|Dhahab|Haadhaa|Maadhaa|Ladhiedh|Fie|Fiel|Findjaan|Manaara|Hadieja|Qaaf|Ajn|Ghajn|Bahr|Nachl|Nahl|Nahnoe|Sjoekran|Laqlaq|Qaarib|Qalb|Kalb|Habl|Fataha|Miftaah|Hoet|Ma'a|Ghajm|Ghanam|Samaa|Oessj|Djaa|Marhaban|Saad|Zaa|Dhaa|Daad|Boerdj|Sajf|Matar|Qitt|Tabl|Dhill|Naddhaara|Alaa|Halwaa|Chatt|Ilaa|Noeqta|Daw|Dajf|Ard|Misbaah|Toesbihoena|Tt)\b"); KLANK = re.compile(r"(naam|klank)_[a-z]+(_dik)?|(stuk|woord)_[a-z']+(_[a-z']+){0,4}")      # een vorm met het lidwoord, en twee woorden samen: woord_asj_sjamsoe_wal_qamaroe
fout = 0
for i, r in z.items():
    if not re.fullmatch(r"[a-z0-9_]+", i): print("FOUT  id:", i); fout += 1
    t = kaal(r["tekst"])
    if len(t.split()) > 9: print("FOUT  meer dan negen woorden:", i, t); fout += 1
    if t not in verhaal | ERBIJ and not r.get("eigen") and not r.get("vervalt"): print("FOUT  staat niet in het verhaal:", i, t); fout += 1
    if m := LOS.search(PLEK.sub("", r["tekst"])): print(f"FOUT  {m[0]} hoort tussen accolades, dan zegt de Arabische stem hem:", i, r["tekst"]); fout += 1
    for wat, klank in PLEK.findall(r["tekst"]):
        if not KLANK.fullmatch(klank or "naam_" + wat.lower()): print("FOUT  deze opname kan niet bestaan:", i, klank or wat); fout += 1
NL = W / "spel/stem/nl"; stukken = lambda t: sum(bool(re.sub(r"[\s.,!?:…]+", "", s)) for s in re.split(r"\{[^{}]*\}", t))
er = lambda i, t: (NL / f"{i}.ogg").exists() or "{" in t and all((NL / f"{i}-{n + 1}.ogg").exists() for n in range(stukken(t)))
mist = [i for i, r in z.items() if r.get("stem", True) and not er(i, r["tekst"])]; heel = [i for i, r in z.items() if "{" in r["tekst"] and stukken(r["tekst"]) and not (NL / f"{i}-1.ogg").exists() and i not in mist]
print(f"{len(z)} zinnen, {fout} fout; nog geen opname van {len(mist)}" + (": " + " ".join(mist[:8]) + (" ..." if len(mist) > 8 else "") if mist else "") + (f"; {len(heel)} nog heel, met de letter door de Nederlandse stem" if heel else ""))
if oud := [i for i, r in z.items() if r.get("vervalt")]: print("vervalt straks:", *oud)
sys.exit(1 if fout else 0)
