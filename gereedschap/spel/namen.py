#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Klopt elke naam die in de code staat?  python3 namen.py
Geluiden (Geluid.speel, toon, hoor van de regie, en "geluid" in een plek; en of alles wat er gemaakt is ook ergens klinkt), zinnen (elke zin die het verhaal noemt bestaat, en elke zin wordt ergens gebruikt), groeten (net zo) en opnames.
Zolang een verhaal nog niet helemaal gebouwd is, is wat er dan nog niet klinkt een "let op" en geen fout. Zo ook een Arabische opname die in verhaal 2 of 3 nog mist: die komt later."""
import hashlib, json, re, sys
from pathlib import Path
from fnmatch import fnmatch
S = Path(__file__).resolve().parents[2] / "spel"
code = {p: p.read_text() for p in S.rglob("*.gd") if "tests" not in p.parts}
fout, let_op = [], []
gebouwd = [int(m[1]) for p in (S / "verhaal").glob("hoofdstuk*.gd") if (m := re.fullmatch(r"hoofdstuk(\d+)", p.stem))]
LATER = set(range(16, 36)); nog_niet = not LATER <= set(gebouwd)      # verhaal 4 tot en met 7
lijst = json.loads((S / "geluid/lijst.json").read_text()) if (S / "geluid/lijst.json").exists() else None
geluid = {}
for p, t in code.items():
    if "wereld" in p.parts or p.name == "geluid.gd": continue
    for n in re.findall(r'(?:Geluid\.(?:speel|toon)|\bhoor(?:\.bind)?)\("([a-z_0-9]+)"(?!\s*\+)', t) + re.findall(r'"geluid": "([a-z_0-9]+)"', t): geluid.setdefault(n, p.name)
for p in S.glob("plekken/*/*.json"):                      # ook de stappen in <plek>.json (`valt`)
    for n in re.findall(r'"geluid":\s*"([a-z_0-9]+)"', p.read_text()): geluid.setdefault(n, p.parent.name)
# dingen die alleen mooi zijn: hun geluid staat in de tabel LOS van de wereld, op het begin van de naam van hun plaat
platen = {str(d.get("plaat", "")) for p in (S / "plekken").glob("*/plek.json") for d in json.loads(p.read_text())["dingen"]}
for begin, n in re.findall(r'"([a-z_]+)": \["([a-z_]+)", "[a-z]+", (?:true|false)\]', (S / "schermen/wereld/wereld.gd").read_text()):
    if any(q.startswith(begin) for q in platen): geluid.setdefault(n, "LOS in wereld.gd")
if lijst:
    er = set(lijst["geluiden"]) | set(lijst.get("ook", {})) | {p.stem for p in (S / "geluid").rglob("*.ogg")}
    fout += [f"geluid '{n}' ({w}) bestaat niet" for n, w in sorted(geluid.items()) if n not in er]
    genoemd = "\n".join([*code.values(), *(p.read_text() for p in S.glob("plekken/*/*.json"))])      # letter_, stap_ en brood_ maakt de code zelf af
    (let_op if nog_niet else fout).extend(f"geluid '{n}' is gemaakt, maar klinkt nergens" for n in lijst["geluiden"] if not n.startswith(("letter_", "stap_", "brood_")) and not re.search(rf'"{n}(?:_\d)?"', genoemd))
zinnen = json.loads((S / "verhaal/zinnen.json").read_text())["zinnen"]
alles = "\n".join(t for p, t in code.items())
woorden = set(re.findall(r'"([a-z0-9_]+)"', alles))
fout += [f"zin '{i}' wordt nergens gebruikt" for i, z in zinnen.items() if z.get("vanaf", 1) in gebouwd and i not in woorden and not re.fullmatch(r"hoi_\w+_kijken|bord_wacht_op_\w+", i)]
for p in (S / "verhaal").glob("*.gd"):                       # wat er alleen vergeleken wordt is geen zin: r.zeg("a" if l == "noen" else "b")
    for blok in re.findall(r"r\.(?:zeg|zeg_nu|tussendoor)\(([^)]*)\)", re.sub(r'([=!]= "[^"]*"| in \[[^\]]*\]|(?<=\w)\["[^"]*"\])', "", p.read_text())): fout += [f"zin '{i}' ({p.name}) bestaat niet" for i in re.findall(r'"([a-z0-9_]+)"', blok) if i not in zinnen]
for i, z in zinnen.items():                                  # wat de Arabische stem midden in een zin zegt: "Hij heet {Baa}."
    for wat, k in re.findall(r"\{([^{}|]*)(?:\|([^{}]*))?\}", z["tekst"]):
        k = k or "naam_" + wat.lower()
        if z.get("vanaf", 1) in gebouwd and not (S / f"stem/ar/{k}.ogg").exists(): (let_op if z.get("vanaf", 1) in LATER else fout).append(f"opname ar/{k} (bij '{i}') is er nog niet")
groeten = json.loads((S / "kern/woorden.json").read_text())["groeten"]; verhalen = {p: p.read_text() for p in (S / "verhaal").glob("*.gd")}      # wat een dier in het Arabisch zegt: r.groet("nabil", "marhaban"), of "groet:nabil:marhaban" tussen de zinnen
for p, t in verhalen.items():
    for wie, welke in re.findall(r'\.groet\("([a-z@]+)", "([a-z_]+)"\)', t) + re.findall(r'"groet:([a-z@]+):([a-z_]+)"', t):
        zelf = wie.split("@")[0]
        if welke not in groeten: fout.append(f"groet '{welke}' ({p.name}) staat niet in GROETEN.md, bij \"In het spel\"")
        elif not any((S / f"stem/ar/groet_{k}.ogg").exists() for k in [f"{welke}_{zelf}", welke] + [f"{welke}_zusjes"] * (zelf in ("noera", "yara"))): let_op.append(f"opname ar/groet_{welke}_{zelf} is er nog niet")
later = {re.sub("[^a-z]+", "_", r.split(" | ")[1]).strip("_") for r in (S.parent / "gereedschap/woorden/GROETEN.md").read_text().split("## In het spel")[1].split("\n## ")[0].splitlines() if re.search(r"in verhaal [4567] \|", r)}      # dat staat erbij
fout += [f"groet '{k}' staat in GROETEN.md bij \"In het spel\", maar niemand zegt hem" for k in groeten if not (nog_niet and k in later) and not any(re.search(rf'[":]{k}"', t) for t in verhalen.values())]
bron = json.loads(re.search(r"BRON = (.*?);", (S / "web/wachtnamen.js").read_text())[1])      # de letters op het wachtvel zeggen hun naam uit een eigen bestand
fout += [f"web/wachtnamen.js heeft nog de oude {n}: draai gereedschap/kunst/beeld1/wachtletters.sh" for n, h in bron.items() if hashlib.sha256((S / f"stem/ar/naam_{n}.ogg").read_bytes()).hexdigest()[:12] != h]
# en staat elk script van het spel in de tabel "Wie doet wat"?
tabel = (S.parent / "docs/BOUW.md").read_text().split("## Wie doet wat")[1].split("\n## ")[0]      # een map telt voor alles wat erin staat
staat_er = [n for rij in tabel.splitlines() if rij.startswith("|") for n in re.findall(r"`([^`]+)`", rij.split("|")[2])]
for p in sorted(q for soort in ("*.gd", "*.gdshader", "web/*.js", "web/*.html") for q in S.rglob(soort) if ".godot" not in q.parts):
    pad = p.relative_to(S).as_posix()
    if not any(pad.startswith(n) if n.endswith("/") else fnmatch(pad, n) or p.name == n for n in staat_er): fout.append(f"{pad} staat niet in de tabel van docs/BOUW.md")
print(f"{len(geluid)} geluiden, {len(zinnen)} zinnen; " + (f"{len(fout)} fout" if fout else "alles klopt")); [print("  FOUT", f) for f in fout]; [print("  let op:", f) for f in let_op]
sys.exit(1 if fout else 0)
