#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Spreekt in wat Stip zegt: alleen de zinnen uit spel/verhaal/zinnen.json die nog geen opname hebben, of waarvan de tekst, de uitspraak of de stem veranderde.
  maak.py                 wat moet er nog? en maak dat meteen: spel/stem/nl/<zin-id>.ogg
  maak.py lijst           alleen zeggen wat er nog moet
  maak.py keur            luister elk bestand terug zoals het in het spel zit
  maak.py luister         de drie stemmen na elkaar met dezelfde acht zinnen: tmp/luister/stip-1.mp3 ...
  maak.py <zin-id> ...    alleen deze, met andere pogingen dan de vorige keer, ook als ze er al zijn
  ... --op <ssh-naam>     hetzelfde, maar rekenen op een andere machine: STEM_VER = de werkmap daar (gewoonlijk ~/baab-stem), STEM_NODE = node daar, STEM_SLOT = een slotbestand dat je met andere rekentaken deelt
Elke zin wordt een paar keer ingesproken; elke poging wordt afgewerkt (geen aanloop, een te lange pauze korter, -20 LUFS) en teruggeluisterd. Schoon is: Whisper hoort elk woord, niets afgekapt,
geen los geluid, de stem lijkt op zijn anker, en het ritme klopt. Uit de schone pogingen wint de natuurlijkste die past bij het gevoel van de zin; tinyasr, het oor van het spel, luistert als tweede."""
import sys, os, json, subprocess, shlex, glob
from tekst import *
SPEL = os.environ.get("STEM_SPEL", WORTEL + "/spel"); NL = SPEL + "/stem/nl"; GEMAAKT = HIER + "/gemaakt.json"; UIT = WERK + "/uit"; MIN, STAP, MAX = 6, 4, 20; LIJKT = .55; KWALITEIT = 3
def lees_json(p, anders=None): return json.load(open(p)) if os.path.exists(p) else anders
def regels(stem=None):
    """Elke zin met wat er uitgesproken wordt en zijn kenmerk: verandert er iets aan, dan verandert het kenmerk."""
    stem = stem or STIP["gekozen"]; Z = lees_json(SPEL + "/verhaal/zinnen.json")["zinnen"]
    return [dict(id=i, zeg=(t := z.get("zeg", z["tekst"])), gevoel=z.get("gevoel", ""), stem=stem, k=kenmerk(spreek(t), z.get("gevoel", ""), stem, STIP["anker"])) for i, z in Z.items() if z.get("stem", True)]
def voorbeelden():
    """Dezelfde acht zinnen door de stemmen die het niet geworden zijn: zo kan iemand vergelijken."""
    return [r | dict(id=f"{s}/{r['id']}") for s in STIP["stemmen"] if s != STIP["gekozen"] for r in regels(s) if r["id"] in STIP["luister"]]
def nodig(ids=()):
    """Wat ontbreekt of veranderde. Met ids: precies die, met andere zaden dan de vorige keer (ronde), want hetzelfde zaad geeft hetzelfde geluid."""
    G = lees_json(GEMAAKT, {})
    if ids: return [r | dict(ronde=(G.get(r["id"], {}).get("poging") or [0, -1])[1] + 1) for r in regels() if r["id"] in ids]
    return [r for r in regels() if G.get(r["id"], {}).get("k") != r["k"] or not os.path.exists(f"{NL}/{r['id']}.ogg")]

# ------------------------------------------------------------------ op de machine met de kaart
def anker(M, stem):
    """Het voorbeeldfragment, waarvan het model de stem en het ritme nadoet. -> (wav, stemafdruk)"""
    from stem import SR, naar16; import soundfile as sf
    w, sr = sf.read(f"{HIER}/ankers/{stem}.flac", dtype="float32"); assert sr == SR; p = f"{WERK}/klad/{stem}_{os.getpid()}.wav"; os.makedirs(WERK + "/klad", exist_ok=True); sf.write(p, w, SR); return p, M.afdruk(naar16(w))
def poging(S, M, r, p, wav, E):
    """Een keer inspreken, afwerken, en laten terugverstaan door Whisper."""
    from stem import SR, knip, volume, naar16; from ritme import meet, oordeel, strak, plof
    t = r["zeg"]; ruw = S.zeg(spreek(t), wav, STIP["anker"], 7 + p + 100 * r.get("ronde", 0)); _, _, kapot = knip(ruw); z = meet(M.lijn, naar16(ruw), spreek(t)); straf, _ = oordeel(z, STIP["snel"]); w, weg = strak(ruw, SR, z); w = volume(w); a = naar16(w); z = meet(M.lijn, a, spreek(t)); ritme, mis = oordeel(z, STIP["snel"])
    h, wd, _ = M.versta(a); duur = len(w) / SR; e = float(M.afdruk(a) @ E); q = dict(p=p, w=w, a=a, gehoord=h, fout=fouten(t, h), duur=round(duur, 2), mos=round(M.natuurlijk(a), 2), eigen=round(e, 2), vlot=z["vlot"], ritme=ritme, ruw=straf, ritmemis=mis, letters=z["zeker"], plof=plof(w, SR, t), tiny=9, tiny_gehoord="")
    q["mis"] = [n for n, k in (("afgekapt", kapot), ("los geluid na", wd and duur - wd[-1][2] > .6), ("los geluid voor", wd and wd[0][1] > .5), ("andere stem", duur > 1 and e < LIJKT), ("te lang", duur > 1.2 + .45 * lettergrepen(t))) if k]; return q
def natrekken(r, q, OREN):
    """Voor wie tot hier schoon is: het tweede oor, de toonhoogte, en hoe goed hij is."""
    from stem import loop; import numpy as np
    o = OREN.get()
    try: q["tiny_gehoord"] = o.versta(q["a"])
    finally: OREN.put(o)
    f = loop(q["a"]); f = 12 * np.log2(f[np.isfinite(f)] / STIP["stemmen"][r["stem"]]["hz"]); f = f if len(f) > 5 else np.zeros(6)
    q |= dict(tiny=fouten(r["zeg"], q["tiny_gehoord"]), toon=round(float(np.median(f)), 1), leeft=round(float(np.std(f)), 1), eind=round(float(np.median(f[-8:]) - np.median(f)), 1)); q["punt"] = q["mos"] + 1.2 * q["eigen"] - 1.2 * q["ritme"] - .25 * min(3, q["ruw"]) + .5 * max(-2, q["letters"]) - (.02 * min(40, max(0, -24 - q["plof"])) if q["plof"] is not None else 0) + gevoel(r, q)
def gevoel(r, q):
    """Blij is hoger en levendiger, sip lager en rustiger, een vraag gaat aan het eind omhoog, en "Hij zegt..." blijft hangen. Wie te ver van zijn eigen toon af zit valt af, boven de 385 Hz wordt het piepen, en liever rustig dan vlug."""
    hoog, leeft, eind = max(-4, min(4, q["toon"])), min(5, q["leeft"]), max(-6, min(6, q["eind"])); s = -.3 * max(0, abs(q["toon"]) - 3) - .02 * max(0, STIP["stemmen"][r["stem"]]["hz"] * 2 ** (q["toon"] / 12) - 385) - .3 * max(0, q["vlot"] - 4.4)
    if r["zeg"].endswith("..."): return s + .3 * min(2, eind)
    return s + {"blij": .14 * hoog + .14 * leeft, "sip": -.12 * hoog - .3 * max(0, q["vlot"] - 3.9), "vraag": .10 * eind + .10 * leeft}.get(r["gevoel"], .08 * leeft)
def maak(deel):
    """Maakt WERK/te_doen.json: per zin een flac en een json in WERK/uit/."""
    from stem import Meter, Spreker, TinyAsr, SR; import soundfile as sf, queue, concurrent.futures as cf
    i, n = map(int, deel.split("/")); T = [r for r in json.load(open(WERK + "/te_doen.json")) if (u := lees_json(f"{UIT}/{r['id']}.json", {})).get("k") != r["k"] or u.get("ronde", 0) != r.get("ronde", 0)][i::n]; [os.makedirs(os.path.dirname(f"{UIT}/{r['id']}"), exist_ok=True) for r in T]
    if not T: print("DEEL KLAAR", flush=True); return
    M = Meter(); S = Spreker(); ank = {s: anker(M, s) for s in {r["stem"] for r in T}}; OREN = queue.Queue(); [OREN.put(x) for x in [M.tiny] + [TinyAsr() for _ in range(3)]]; pool = cf.ThreadPoolExecutor(4); schoon = lambda q: not q["fout"] and not q["mis"] and not q["ritmemis"] and not q["tiny"]
    for r in T:
        P = []
        while len(P) < MAX and sum(map(schoon, P)) < MIN:
            N = [poging(S, M, r, p, *ank[r["stem"]]) for p in range(len(P), len(P) + (STAP if P else MIN + 2))]; list(pool.map(lambda q: natrekken(r, q, OREN), [q for q in N if q["fout"] <= 1 and not q["mis"]])); P += N
        b = min(P, key=lambda q: (2 * q["fout"] + q["tiny"] + 2 * len(q["mis"]) + len(q["ritmemis"]), -q.get("punt", -9))); sf.write(f"{UIT}/{r['id']}.flac", b.pop("w"), SR, subtype="PCM_16"); b.pop("a"); u = r | b | dict(pogingen=len(P), schoon=sum(map(schoon, P)))
        json.dump(u, open(f"{UIT}/{r['id']}.half", "w"), ensure_ascii=False); os.replace(f"{UIT}/{r['id']}.half", f"{UIT}/{r['id']}.json")
        print(f"{'      ' if schoon(b) else 'KIJK  '}{r['id']:24} {u['schoon']} van {len(P):2} schoon {b['mis'] + b['ritmemis'] or ''} mos {b['mos']} vlot {b['vlot']} toon {b.get('toon')} | {r['zeg']} | W: {b['gehoord']} | T: {b['tiny_gehoord']}", flush=True)
    print("DEEL KLAAR", flush=True)

# ------------------------------------------------------------------ op deze computer
HOUD = ("k", "zeg", "stem", "gevoel", "duur", "fout", "gehoord", "tiny", "tiny_gehoord", "mis", "ritmemis", "mos", "eigen", "vlot", "ritme", "toon", "pogingen")
def goed(u): return not u["mis"] and u["fout"] <= (0 if u["tiny"] else 1) and (not u["ritmemis"] or u["ritme"] <= .6)      # hoort Whisper een woord anders en tinyasr niet, dan schrijft Whisper het alleen anders op
def pak():
    """Zet wat klaar is in het spel. Een zin die niet goed genoeg is krijgt geen bestand: liever geen stem dan een verkeerd woord."""
    G = lees_json(GEMAAKT, {}); alle = {r["id"]: r for r in regels()}; os.makedirs(NL, exist_ok=True); nieuw = 0; slecht = []
    for i, r in alle.items():
        u = lees_json(f"{UIT}/{i}.json", {})
        if u.get("k") != r["k"] or G.get(i, {}).get("poging") == [u["p"], u.get("ronde", 0), KWALITEIT] and G[i]["k"] == u["k"] and os.path.exists(f"{NL}/{i}.ogg"): continue
        if not goed(u): slecht.append(i); continue
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{UIT}/{i}.flac", "-ar", "24000", "-ac", "1", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", str(KWALITEIT), "-f", "ogg", f"{NL}/{i}.half"], check=True); os.replace(f"{NL}/{i}.half", f"{NL}/{i}.ogg")
        G[i] = {x: u[x] for x in HOUD if x in u} | {"poging": [u["p"], u.get("ronde", 0), KWALITEIT]}; nieuw += 1
    for p in glob.glob(NL + "/*.ogg"):
        if os.path.basename(p)[:-4] not in alle: os.remove(p)
    G = {i: G[i] for i in alle if i in G}; open(GEMAAKT, "w").write("{\n" + ",\n".join(f"{json.dumps(i)}: {json.dumps(g, ensure_ascii=False)}" for i, g in G.items()) + "\n}\n")
    B = glob.glob(NL + "/*.ogg"); print(f"{nieuw} nieuw, {len(B)} van {len(alle)} zinnen, samen {sum(map(os.path.getsize, B)) / 1e3:.0f} kB" + (f"; niet goed genoeg: {' '.join(slecht)}" if slecht else ""))
def keur(map_=None):
    """Luistert elk bestand terug zoals het in het spel zit, los van wat maak() ervan vond."""
    from stem import Meter, lees, naar16, sterkte, luidheid, toonhoogte, SR, LUFS; from ritme import meet, oordeel; import numpy as np
    map_ = map_ or NL; M = Meter(); K = {}; mis = 0
    for r in regels():
        p = f"{map_}/{r['id']}.ogg"
        if not os.path.exists(p): print("MIST", r["id"], flush=True); mis += 1; continue
        vorm = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=codec_name,sample_rate,channels", "-of", "csv=p=0", p], capture_output=True, text=True).stdout.strip(); w = lees(p); a = naar16(w); h, wd, _ = M.versta(a); y = M.tiny.versta(a); d = sterkte(w); aan = np.flatnonzero(d > -42); z = meet(M.lijn, a, spreek(r["zeg"])); s, m = oordeel(z, STIP["snel"])
        q = dict(zeg=r["zeg"], fout=fouten(r["zeg"], h), gehoord=h, tiny=fouten(r["zeg"], y), tiny_gehoord=y, lufs=round(luidheid(w), 1), voor=round(float(aan[0]) * .01, 2), na=round(len(w) / SR - (float(aan[-1]) + 1) * .01, 2), gat=round(float(np.diff(aan).max() - 1) * .01, 2) if len(aan) > 1 else 0, duur=round(len(w) / SR, 2), vlot=z["vlot"], hz=round(toonhoogte(a)[0]), kB=round(os.path.getsize(p) / 1e3, 1))
        q["mis"] = [n for n, k in (("woorden", q["fout"] and q["tiny"] or q["fout"] > 1), ("vorm", vorm != "vorbis,24000,1"), ("volume", abs(q["lufs"] - LUFS) > 1), ("aanloop", q["voor"] > .06), ("stilte aan het eind", q["na"] > .1), ("lange stilte", q["gat"] > .7)) if k] + m; K[r["id"]] = q; mis += bool(q["mis"])
        print(f"{'MIS  ' if q['mis'] else 'goed '}{r['id']:24} {q['duur']:.2f} s {q['lufs']} LUFS {q['hz']} Hz vlot {q['vlot']} {q['mis'] or ''} | {r['zeg']} | W: {h} | T: {y}", flush=True)
    json.dump(K, open(WERK + "/keuring.json", "w"), ensure_ascii=False, indent=1); print(f"{len(K)} teruggeluisterd, {mis} met een opmerking; Whisper hoort {sum(q['fout'] for q in K.values())} woorden anders, tinyasr {sum(q['tiny'] for q in K.values())}, van {sum(len(q['zeg'].split()) for q in K.values())}")
def luister():
    """De drie stemmen met dezelfde zinnen, met een stilte ertussen."""
    D = os.environ.get("STEM_LUISTER", WORTEL + "/tmp/luister"); os.makedirs(D, exist_ok=True)
    for s in STIP["stemmen"]:
        F = [f"{UIT}/{i if s == STIP['gekozen'] else s + '/' + i}.flac" for i in STIP["luister"]]; n = len(F)
        subprocess.run(["ffmpeg", "-v", "error", "-y"] + [x for f in F for x in ("-i", f)] + ["-filter_complex", "".join(f"[{i}]apad=pad_dur=0.7[a{i}];" for i in range(n)) + "".join(f"[a{i}]" for i in range(n)) + f"concat=n={n}:v=0:a=1", "-ac", "1", "-map_metadata", "-1", "-c:a", "libmp3lame", "-q:a", "2", f"{D}/{s}.mp3"], check=True); print(f"{D}/{s}.mp3")
def op(machine, wat):
    """Rekent op een andere machine: brengt de scripts en de lijst, laat het daar als losse eenheid lopen (die gaat door als de lijn wegvalt), en haalt op wat klaar is."""
    D = os.environ.get("STEM_VER", "baab-stem"); ssh = lambda c: subprocess.run(["ssh", machine, c], check=True, capture_output=True, text=True).stdout
    ssh(f"mkdir -p {D}/bron/spel/verhaal {D}/log {D}/werk"); subprocess.run(["rsync", "-az", "--delete", "--exclude", "__pycache__", "--exclude", "online", "--exclude", "spel", HIER + "/", f"{machine}:{D}/bron/"], check=True); subprocess.run(["rsync", "-az", SPEL + "/verhaal/zinnen.json", f"{machine}:{D}/bron/spel/verhaal/"], check=True)
    if wat == "maken": subprocess.run(["rsync", "-az", WERK + "/te_doen.json", f"{machine}:{D}/werk/"], check=True)
    else: subprocess.run(["rsync", "-az", "--delete", NL + "/", f"{machine}:{D}/bron/spel/stem/nl/", "--mkpath"], check=True)
    slot = os.environ.get("STEM_SLOT", ""); eenheid = "baab-stem"
    ssh(f"rm -f {D}/log/{wat}.log; systemd-run --user --unit {eenheid} --collect -p RuntimeMaxSec=3600 -p MemoryMax=30G -p Nice=10 -p WorkingDirectory=$HOME/{D}/bron -E STEM_WERK=$HOME/{D}/werk -E STEM_SPEL=$HOME/{D}/bron/spel -E NODE={os.environ.get('STEM_NODE', 'node')} -E PYTHONUNBUFFERED=1 -E PYTHONWARNINGS=ignore -E TQDM_DISABLE=1 "
        f"-p StandardOutput=append:$HOME/{D}/log/{wat}.log -p StandardError=append:$HOME/{D}/log/{wat}.log {'flock ' + shlex.quote(slot) if slot else ''} $HOME/{D}/werk/venv/bin/python maak.py {wat}")
    import time
    while subprocess.run(["ssh", machine, f"systemctl --user is-active {eenheid}"], capture_output=True, text=True).stdout.strip() in ("active", "activating"): time.sleep(15)
    print(ssh(f"grep -vE 'Warning|^ *warn|Load|load|Running|voxcpm' {D}/log/{wat}.log")); subprocess.run(["rsync", "-az", f"{machine}:{D}/werk/uit/", UIT + "/"], check=False) if wat == "maken" else None
def reken(machine): op(machine, "maken") if machine else subprocess.run([f"{WERK}/venv/bin/python", HIER + "/maak.py", "maken"], check=True)
if __name__ == "__main__":
    A = sys.argv[1:]; machine = (A.pop((j := A.index("--op")) + 1), A.pop(j))[0] if "--op" in A else None; wat = A.pop(0) if A and A[0] in ("lijst", "keur", "luister", "maken", "pak") else "alles"; os.makedirs(WERK, exist_ok=True)
    if wat == "maken": maak(A[0] if A else "0/1")
    elif wat == "keur": op(machine, "keur") if machine else keur(A[0] if A else None)
    elif wat == "luister":
        T = [r for r in voorbeelden() if lees_json(f"{UIT}/{r['id']}.json", {}).get("k") != r["k"]]
        if T: json.dump(T, open(WERK + "/te_doen.json", "w"), ensure_ascii=False); reken(machine)
        luister()
    elif wat == "pak": pak()
    else:
        T = nodig(A); print(f"{len(T)} van {len(regels())} zinnen te doen" + (": " + " ".join(r["id"] for r in T[:12]) + (" ..." if len(T) > 12 else "") if T else ""))
        if wat == "alles" and T:
            json.dump(T, open(WERK + "/te_doen.json", "w"), ensure_ascii=False); reken(machine); pak()
