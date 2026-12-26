#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Spreekt in wat de dieren zeggen: de zinnen uit spel/verhaal/zinnen.json, elk met de stem van zijn `wie` (stemmen.json). Alleen wat nog geen opname heeft, of waarvan de tekst, de uitspraak of de stem veranderde.
  maak.py                 wat moet er nog? en maak dat meteen: spel/stem/nl/<zin-id>.ogg, of <zin-id>-1.ogg en -2.ogg als er een plek voor de Arabische stem in zit (stukken.py)
  maak.py <zin-id> ...    alleen deze, met andere pogingen dan de vorige keer, ook als ze er al zijn
  maak.py lijst           alleen zeggen wat er nog moet
  maak.py keur [zin-id]   luister elk bestand terug zoals het in het spel zit
  maak.py kies <zin-id> <nr> "waarom"     een andere van de vier bewaarde pogingen (WERK/uit/keus/) in het spel zetten
  maak.py houd <zin-id> "waarom"          deze opname is met de hand gekozen. Die wordt nooit vanzelf vervangen: alleen als de tekst of de stem verandert, of als je hem zelf bij naam noemt
  maak.py luister <wie>   de stemmen waaruit gekozen is na elkaar, met dezelfde zinnen: tmp/luister/stemmen/baba-1.mp3 ...
  maak.py hoor <naam> <zin-id> ...        een paar zinnen na elkaar zoals het spel ze laat klinken, met de Arabische stem erin: tmp/luister/stemmen/<naam>.mp3
  ... --op <ssh-naam>     hetzelfde, maar rekenen op een andere machine: STEM_VER = de werkmap daar (gewoonlijk ~/baab-stem), STEM_NODE = node daar, STEM_SLOT = een slotbestand dat je met andere rekentaken deelt
  STEM_MIN=10 maak.py     zoek door tot er tien schone pogingen zijn, in plaats van zes: meer om uit te kiezen, en het duurt langer
Elke zin wordt een paar keer ingesproken; elke poging wordt afgewerkt (geen aanloop, een te lange pauze korter, -20 LUFS) en teruggeluisterd. Schoon is: Whisper hoort elk woord, niets afgekapt,
geen los geluid, de stem lijkt op zijn anker, en het ritme klopt. Uit de schone pogingen wint de natuurlijkste die past bij het gevoel van de zin; tinyasr, het oor van het spel, luistert als tweede.
Een zin met een plek voor de Arabische stem wordt heel gezegd en dan geknipt; daarna gaat elk stukje dezelfde weg als een gewone zin.
Baba, Nabil, Rana, Noera en Yara in een zin worden op zijn Arabisch gezegd (mond.py) en precies daar gekeurd door drie Arabische luisteraars (oren.py): minstens twee moeten het goede horen, en liefst alle drie.
De letters, de Arabische woorden en de groeten (spel/stem/ar/) komen hier niet vandaan: die zegt een andere stem. Zie arabisch/LEESMIJ.md."""
import sys, os, re, json, hashlib, subprocess, shlex, glob
from collections import Counter
from tekst import *; from stukken import *; import mond
SPEL = os.environ.get("STEM_SPEL", WORTEL + "/spel"); NL = SPEL + "/stem/nl"; GEMAAKT = HIER + "/gemaakt.json"; UIT = WERK + "/uit"; MIN = int(os.environ.get("STEM_MIN", 6)); STAP, MAX = 4, MIN + 14; LIJKT = (.55, .42); KWALITEIT = 3; VOL, WACHT = "out of memory", 10; IN = {"punt": .28, "komma": .2, "niets": .12}
def lees_json(p, anders=None): return json.load(open(p)) if os.path.exists(p) else anders
def vinger(stem): return hashlib.sha256(open(f"{HIER}/ankers/{stem}.flac", "rb").read()).hexdigest()[:8]
def model(t): return mond.schrijf(spreek(t), "model")                              # zoals het stemprogramma de zin krijgt: Baba, Rana en Yara in het Arabisch
def bestanden(r):
    """Waar een zin in het spel zit: een bestand, of een per Nederlands stukje."""
    p = f"{NL}/{r['id']}"; Z = Zin(r["zeg"]); return [p + ".ogg"] if Z.heel else [f"{p}-{i + 1}.ogg" for i in range(len(Z.nl))]
def regels(stem=None):
    """Elke zin, met wat er uitgesproken wordt en zijn kenmerk: verandert er iets aan, dan verandert het kenmerk. stem = zeg alles met deze (om te vergelijken)."""
    R = []
    for i, z in lees_json(SPEL + "/verhaal/zinnen.json")["zinnen"].items():
        s = stem or WIE[wiens(z["wie"])]["gekozen"]; t, g = z["tekst"], z.get("gevoel", "")
        if s and z.get("stem", True): R.append(dict(id=i, wie=z["wie"], zeg=t, gevoel=g, stem=s, k=kenmerk(*([model(t)] if "{" not in t else ["stukken", Zin(t).kaal, *Zin(t).nl]), g, s, vinger(s), STEM[s]["anker"], *(STEM[s][x] for x in ("helder", "harder") if x in STEM[s]))))
    return R
def voorbeelden(wie): return [r | dict(id=f"{s}/{r['id']}") for w in wie for s in WIE[w]["stemmen"] for r in regels(s) if r["id"] in WIE[w]["luister"]]      # dezelfde zinnen door elke stem waaruit gekozen is
def nodig(ids=()):
    """Wat ontbreekt of veranderde. Met ids: precies die, met andere zaden dan de vorige keer (ronde), want hetzelfde zaad geeft hetzelfde geluid."""
    G = lees_json(GEMAAKT, {}); R = regels(); vorige = lambda i: max((G[i].get("poging") or [0, 0])[1] if i in G else -1, u.get("ronde", 0) if (u := lees_json(f"{UIT}/{i}.json")) else -1)
    if ids: return [r | dict(ronde=vorige(r["id"]) + 1, genoemd=True) for r in R if r["id"] in ids]
    return [r for r in R if G.get(r["id"], {}).get("k") != r["k"] or not all(map(os.path.exists, bestanden(r)))]

# ------------------------------------------------------------------ op de machine met de kaart
def anker(M, stem):
    """Het voorbeeldfragment, waarvan het model de stem en het ritme nadoet. -> (wav, stemafdruk)"""
    from stem import SR, naar16; import soundfile as sf
    w, sr = sf.read(f"{HIER}/ankers/{stem}.flac", dtype="float32"); assert sr == SR; p = f"{WERK}/klad/{stem}_{os.getpid()}.wav"; os.makedirs(WERK + "/klad", exist_ok=True); sf.write(p, w, SR); return p, M.afdruk(naar16(w))
def plak(D, Z, rust=None):
    """De stukjes achter elkaar, met een korte rust waar in het spel de Arabische stem klinkt: zo luisteren we ernaar."""
    from stem import SR; import numpy as np
    return np.concatenate([y for i, x in enumerate(D) for y in ([np.zeros(int((rust or IN[soort(Z.nl[i - 1][-1])]) * SR)), x] if i else [x])])
def rand(w):
    """Hoe lang is het stil voor en na het geluid? -> (s, s)"""
    from stem import SR, sterkte; import numpy as np
    aan = np.flatnonzero(sterkte(w) > -42); return float(aan[0]) * .01, len(w) / SR - float(aan[-1] + 1) * .01
def andere_stem(zeg, q): return q["duur"] > 1 and q["eigen"] < LIJKT[lettergrepen(" ".join(Zin(zeg).nl)) < 5]      # aan drie keer "Ja!" is minder te horen van wie de stem is dan aan een hele zin
def beluister(M, r, D, E):
    """Alles wat er aan een opname te meten is. D = de Nederlandse stukjes (een gewone zin is er een), E = de stemafdruk van het anker."""
    from stem import SR, naar16; from ritme import meet, oordeel, plof; import numpy as np
    s, Z = STEM[r["stem"]], Zin(r["zeg"]); w = plak(D, Z); a = naar16(w); T = " ".join(Z.nl); h, wd, _ = M.versta(a); duur = len(w) / SR; Q = [meet(M.lijn, naar16(x), spreek(t)) for x, t in zip(D, Z.nl)]; O = [oordeel(q, s["snel"]) for q in Q]; L = [q["lg"] for q in Q]; P = [(p, soort(t[-1]) == "niets" and not Z.heel) for x, t in zip(D, Z.nl) if (p := plof(x, SR, t)) is not None]
    return a, wd, dict(gehoord=h, fout=mond.nl_fouten(T, h), duur=round(duur, 2), mos=round(M.natuurlijk(a), 2), eigen=round(float(M.afdruk(a) @ E), 2), vlot=round(float(np.average([q["vlot"] for q in Q], weights=L)), 2), ritme=round(sum(o[0] for o in O), 2), ritmemis=[m for o in O for m in o[1]], letters=round(float(np.average([q["zeker"] for q in Q], weights=L)), 2), plof=min((p for p, _ in P), default=None), dichte_mond=any(p < -46 for p, voor_naam in P if voor_naam))      # dichte_mond: de t van "Hij heet" of de p van "op" is niet te horen, omdat de mond al naar de naam ging
def poging(S, M, O, r, p, wav, E):
    """Een keer inspreken, afwerken, en laten terugverstaan door Whisper. Staat er een Arabische naam in, dan keuren de Arabische oren dat stukje. Met een plek voor de Arabische stem: knippen, en elk stukje apart afwerken."""
    from stem import SR, knip, volume, helderder, naar16, luidheid, sis, LUFS; from ritme import meet, oordeel, strak
    s, Z = STEM[r["stem"]], Zin(r["zeg"]); vorm = p % len(VORMEN); ruw = S.zeg(model(r["zeg"] if Z.heel else Z.draag(vorm)), wav, s["anker"], 7 + p + 100 * r.get("ronde", 0)); D = [ruw] if Z.heel else Z.knip(ruw, SR, M.lijn, vorm); leeg = dict(p=p, vorm=vorm, fout=9, tiny=9, ritmemis=[], tiny_gehoord="", gehoord="", mos=0, vlot=0)
    if D is None: return leeg | dict(mis=["de naam zit eraan vast"])
    try:
        _, _, kapot = knip(ruw); ar, straf, uit = [], 0, []
        for x, t in zip(D, Z.nl):
            if mond.namen(t): x, y = mond.in_zin(x, SR, t, M, O, s["hz"]); ar += y
            z = meet(M.lijn, naar16(x), spreek(t)); straf += oordeel(z, s["snel"])[0]; uit.append(strak(x, SR, z)[0])
        if s.get("helder"): uit = [helderder(x, SR, s["helder"]) for x in uit]
        doel = LUFS + s.get("harder", 0)
        if len(uit) > 1: v = luidheid(plak(uit, Z)); uit = [volume(x, doel=doel + max(-1.5, min(1.5, luidheid(x) - v))) for x in uit]          # samen zo hard als een gewone zin. Een klein woordje mag iets zachter blijven, zoals een mens het zegt
        else: uit = [volume(uit[0], doel=doel)]
        a, wd, q = beluister(M, r, uit, E)
    except (ValueError, IndexError, RuntimeError, TypeError) as e:
        if VOL in str(e).lower(): raise
        return leeg | dict(mis=["te rommelig om te meten"])                        # een woord dat er niet is, of een stukje van niets
    q |= dict(p=p, vorm=vorm, w=uit, a=a, ruw=round(straf, 2), tiny=9, tiny_gehoord="", **({"ar": ar} if ar else {}))
    q["mis"] = [n for n, k in (("afgekapt", kapot), ("los geluid na", wd and q["duur"] - wd[-1][2] > (1.1 if mond.namen(Z.nl[-1].split()[-1]) else .6) and not re.search(GELUIDJE + r"\W*$", Z.nl[-1].lower())), ("los geluid voor", wd and wd[0][1] > .5 and not re.match(GELUIDJE, Z.nl[0].lower())), ("aanloop", any(rand(x)[0] > BEGIN + .05 or rand(x)[1] > EIND + .06 for x in uit)), ("andere stem", andere_stem(r["zeg"], q)), ("te lang", q["duur"] > 1.2 + .45 * lettergrepen(" ".join(Z.nl))), ("geen plofje voor de naam", q["dichte_mond"]), ("sst als drie letters", re.match(r"\W*p?s+t\b", Z.nl[0].lower()) and sis(uit[0]) > .15)) if k] + [f"Arabisch: {x['naam']}" for x in ar if not mond.goed_gezegd(x) and not s.get("kind")]; return q
def geduld(f, *a):
    """Zit de kaart vol, omdat een ander hem ook gebruikt, wacht dan en doe dezelfde poging nog eens. Anders lijkt het of de stem rommelig praat."""
    import time
    for keer in range(60):
        try: return f(*a)
        except RuntimeError as e:
            if VOL not in str(e).lower(): raise
            print("de kaart zit vol: even wachten", flush=True) if not keer else None; [m.cuda.empty_cache() for m in [sys.modules.get("torch")] if m]; time.sleep(WACHT)
    raise SystemExit("de kaart blijft vol. Draai er een naast elkaar (maken 0/1), of wacht tot de ander klaar is")
def natrekken(r, q, OREN):
    """Voor wie tot hier schoon is: het tweede oor, de toonhoogte, en hoe goed hij is."""
    from stem import loop, bereik, naar16; import numpy as np
    s, Z = STEM[r["stem"]], Zin(r["zeg"]); T = " ".join(Z.nl); o = OREN.get()
    try: q["tiny_gehoord"] = o.versta(q["a"])
    finally: OREN.put(o)
    def toon(a): f = loop(a, **bereik(s["hz"])); f = 12 * np.log2(f[np.isfinite(f)] / s["hz"]); return f if len(f) > 5 else np.zeros(6)
    f = toon(q["a"]); hangt = [toon(naar16(x)) for x, d in zip(q["w"], [d for d in Z.delen if d[0] == "nl"]) if d is not Z.delen[-1] and soort(d[1][-1]) != "punt"]
    q |= dict(naam=sum(fouten(T, h) - mond.nl_fouten(T, h) for h in (q["gehoord"], q["tiny_gehoord"])), tiny=mond.nl_fouten(T, q["tiny_gehoord"]), toon=round(float(np.median(f)), 1), leeft=round(float(np.std(f)), 1), eind=round(float(np.median(f[-8:]) - np.median(f)), 1), **({"hangt": round(float(np.mean([np.median(x[-8:]) - np.median(x) for x in hangt])), 1)} if hangt else {}))
    q["punt"] = q["mos"] + 1.2 * q["eigen"] - 1.2 * q["ritme"] - .25 * min(3, q["ruw"]) + .5 * max(-2, q["letters"]) - (.02 * min(40, max(0, -24 - q["plof"])) if q["plof"] is not None else 0) + gevoel(r, q) - .3 * q["naam"] \
        + sum(x["goed"] + .15 * x["marge"] + 5 * min(0, mond.licht(x) - mond.LICHT) + mond.keelpunt(x) for x in q.get("ar", [])) - (2 * max(0, s.get("mos", 3.7) - .3 - q["mos"]) if q.get("ar") else 0)      # naam: hoort een Nederlander "baal" of "pap" in een Arabische naam, dan liever een andere
def gevoel(r, q):
    """Blij is hoger en levendiger, sip lager en rustiger, schrik hoog en vlug, denkt traag. Een vraag gaat aan het eind omhoog, en een stukje voor een naam ("Hij heet ...") blijft hangen: het zakt niet, en het stijgt ook niet als een vraag. Wie te ver van zijn eigen toon af zit valt af, boven zijn `top` wordt het piepen, en liever rustig dan vlug."""
    s = STEM[r["stem"]]; hoog, leeft, eind = max(-4, min(4, q["toon"])), min(5, q["leeft"]), max(-6, min(6, q["eind"])); vlug = max(0, q["vlot"] - s["snel"][1] + .4)
    punt = -.3 * max(0, abs(q["toon"]) - (4.5 if r["gevoel"] == "schrik" else 3)) - .02 * max(0, s["hz"] * 2 ** (q["toon"] / 12) - s["top"]) - (.1 if r["gevoel"] == "schrik" else .3) * vlug + .25 * max(-4, min(2, h := q.get("hangt", 0))) - .35 * max(0, h - 3)
    return punt + {"blij": .14 * hoog + .14 * leeft, "lacht": .08 * hoog + .16 * leeft, "schrik": .20 * hoog + .14 * leeft, "sip": -.12 * hoog - .3 * max(0, q["vlot"] - s["snel"][1] + .9), "denkt": -.06 * hoog - .3 * max(0, q["vlot"] - s["snel"][1] + .8), "vraag": .10 * eind + .10 * leeft}.get(r["gevoel"], .08 * leeft)
def maak(deel):
    """Maakt WERK/te_doen.json: per zin het geluid en een json in WERK/uit/, en de vier beste pogingen in WERK/uit/keus/."""
    from stem import Meter, Spreker, TinyAsr, SR; import soundfile as sf, queue, concurrent.futures as cf
    i, n = map(int, deel.split("/")); moet = lambda r: (u := lees_json(f"{UIT}/{r['id']}.json", {})).get("k") != r["k"] or u.get("ronde", 0) != r.get("ronde", 0); T = [r for r in json.load(open(WERK + "/te_doen.json")) if moet(r)][i::n]; [os.makedirs(os.path.dirname(p), exist_ok=True) for r in T for p in (f"{UIT}/{r['id']}", f"{UIT}/keus/{r['id']}")]
    if not T: print("DEEL KLAAR", flush=True); return
    M = Meter(); S = Spreker(); O = mond.Oren() if any(mond.namen(PLEK.sub("", r["zeg"])) for r in T) else None; ank = {s: anker(M, s) for s in {r["stem"] for r in T}}; OREN = queue.Queue(); [OREN.put(x) for x in [M.tiny] + [TinyAsr() for _ in range(5)]]; pool = cf.ThreadPoolExecutor(6)
    schoon = lambda q: not q["fout"] and not q["mis"] and not q["ritmemis"] and not q["tiny"]; mooi = lambda q: schoon(q) and all(map(mond.mooi_gezegd, q.get("ar", [])))
    def leg_neer(r, D, u, naar): [sf.write(f"{UIT}/{naar}{f'-{j + 1}' if len(D) > 1 or '{' in r['zeg'] else ''}.flac", w, SR, subtype="PCM_16") for j, w in enumerate(D)]; json.dump(u, open(f"{UIT}/{naar}.half", "w"), ensure_ascii=False, default=float); os.replace(f"{UIT}/{naar}.half", f"{UIT}/{naar}.json")
    def genoeg(r, P): naam = mond.namen(PLEK.sub("", r["zeg"])); return len(P) >= MAX + 12 * bool(naam) + 4 * ("{" in r["zeg"]) or (sum(map(schoon, P)) >= MIN and sum(map(mooi, P)) >= 2)
    def af(r, P):
        naam = mond.namen(PLEK.sub("", r["zeg"]))
        orde = lambda q: (2 * q["fout"] + q["tiny"] + 2 * len(q["mis"]) + len(q["ritmemis"]), -q.get("punt", -9)); P = sorted(P, key=orde); K = [q for q in P if "w" in q][:4]
        if naam:                                                                                             # de beste vier nog eens zoals ze in het spel komen: horen de Arabische oren de namen dan nog?
            for q in K: q["na"] = [x for w, t in zip(q["w"], Zin(r["zeg"]).nl) for x in mond.na_zin(w, SR, t, M, O, STEM[r["stem"]]["hz"])]; q["mis"] += [f"Arabisch, nog eens: {x['naam']}" for x in q["na"] if x["goed"] < 2 and not STEM[r["stem"]].get("kind")]; q["punt"] = q.get("punt", -9) + sum(x["goed"] + .2 * x["marge"] for x in q["na"]) + sum(map(mond.erbij, q["ar"]))
        waarom = Counter(re.sub(r"[\d.]+", "", x) for q in P for x in q["mis"] + q["ritmemis"] + ["Whisper hoort iets anders"] * (0 < q["fout"] < 9) + ["tinyasr hoort iets anders"] * (0 < q["tiny"] < 9)); K.sort(key=orde)
        if not K: print("KIJK  " + r["id"], "geen enkele poging te gebruiken", dict(waarom), "|", r["zeg"], flush=True); return
        for j, q in enumerate(K): D = q.pop("w"); q.pop("a"); u = r | q | dict(pogingen=len(P), schoon=sum(map(schoon, P))); leg_neer(r, D, u, f"keus/{r['id']}.{j + 1}"); leg_neer(r, D, u, r["id"]) if j == 0 else None
        b = K[0]; print(f"{'      ' if schoon(b) else 'KIJK  '}{r['id']:26} {sum(map(schoon, P)):2} van {len(P):2} schoon {b['mis'] + b['ritmemis'] or ''}{dict(waarom.most_common(4)) if sum(map(schoon, P)) < MIN else ''} mos {b['mos']} eigen {b['eigen']} vlot {b['vlot']} toon {b.get('toon')} {b.get('hangt', '')} | {r['zeg']} | W: {b['gehoord']} | T: {b['tiny_gehoord']}" + "".join(f" | {x['naam']}: {x['goed']} van 3 {' '.join(x['hoort'].values())}" for x in b.get("ar", [])), flush=True)
    rij, bezig = T[:], []                                                                                    # tinyasr doet over een poging langer dan de kaart: terwijl het naar de ene zin luistert, spreekt de kaart de volgende al in
    while rij or bezig:
        b = next((b for b in bezig if all(f.done() for f in b["luistert"])), None)
        if not b and rij and len(bezig) < 3:
            if not moet(r := rij.pop(0)): continue                                                           # een andere machine deed hem intussen, en iemand zette hem hier in uit/
            bezig.append(b := dict(r=r, P=[], luistert=[]))
        if not b: cf.wait([f for x in bezig for f in x["luistert"] if not f.done()], return_when=cf.FIRST_COMPLETED); continue
        r, P = b["r"], b["P"]; [f.result() for f in b["luistert"]]
        if genoeg(r, P): bezig.remove(b); af(r, P); continue
        N = [geduld(poging, S, M, O, r, p, *ank[r["stem"]]) for p in range(len(P), len(P) + (STAP if P else MIN + 2))]; P += N; b["luistert"] = [pool.submit(natrekken, r, q, OREN) for q in N if q["fout"] <= 1 and not q["mis"]]
    print("DEEL KLAAR", flush=True)

# ------------------------------------------------------------------ op deze computer
HOUD = ("k", "wie", "zeg", "stem", "gevoel", "vorm", "duur", "fout", "gehoord", "tiny", "tiny_gehoord", "mis", "ritmemis", "mos", "eigen", "vlot", "ritme", "toon", "hangt", "pogingen", "ar", "na")
def goed(u): return not u["mis"] and u["fout"] <= (0 if u["tiny"] else 1) and (not u["ritmemis"] or u["ritme"] <= .6)      # hoort Whisper een woord anders en tinyasr niet, dan schrijft Whisper het alleen anders op
def herzien(r, u):
    """Telt de woorden opnieuw: komt er een schrijfwijze bij `gelijk` in stemmen.json bij, dan hoeft een goede opname niet over."""
    T = " ".join(Zin(r["zeg"]).nl); return u if not u.get("tiny_gehoord") else u | dict(fout=mond.nl_fouten(T, u["gehoord"]), tiny=mond.nl_fouten(T, u["tiny_gehoord"]))
def schrijf_gemaakt(G): R = [r["id"] for r in regels()]; open(GEMAAKT, "w").write("{\n" + ",\n".join(f"{json.dumps(i)}: {json.dumps(G[i], ensure_ascii=False)}" for i in R if i in G) + "\n}\n")
PIEK = .92                                                                                                   # hoger mag een opname in het spel niet komen: met de laag van een plek erbij vervormt hij dan
def piek(pad): import array; a = array.array("f", subprocess.run(["ffmpeg", "-v", "error", "-i", pad, "-f", "f32le", "-ac", "1", "-ar", "48000", "-"], capture_output=True, check=True).stdout); return max(max(a), -min(a)) if a else 0
def zet(r, van):
    """Zet een opname in het spel: Ogg Vorbis, 24 kHz, met de stilte die erbij hoort. Een zin in stukjes vervangt de hele zin die er nog was, en andersom."""
    B = bestanden(r); Z = Zin(r["zeg"])
    for j, p in enumerate(B):
        voor, na = (0, 0) if Z.heel else (max(0, Z.rust[j][0] - BEGIN), max(0, Z.rust[j][1] - EIND))
        rand = ["-af", f"adelay={round(voor * 1000)}:all=1,apad=pad_dur={na:.3f}"] if voor or na else []; os.makedirs(os.path.dirname(p), exist_ok=True)
        for grens in (0, .8, .74, .68):                                                                      # bij het omzetten wordt een hoge piek nog hoger (de leeuw fluistert met veel lucht): dan zakt alleen die piek
            af = [rand[1]] if rand else []; af += [f"alimiter=limit={grens}:attack=4:release=20:level=false"] if grens else []
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", van + (f"-{j + 1}" if not Z.heel else "") + ".flac", *(["-af", ",".join(af)] if af else []), "-ar", "24000", "-ac", "1", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", str(KWALITEIT), "-f", "ogg", p + ".half"], check=True)
            if piek(p + ".half") <= PIEK: break
        os.replace(p + ".half", p)
    [os.remove(p) for p in glob.glob(f"{NL}/{r['id']}.ogg") + glob.glob(f"{NL}/{r['id']}-*.ogg") if p not in B]
def pak():
    """Zet in het spel wat net gemaakt is (WERK/te_doen.json), en verder niets. Een zin die niet goed genoeg is krijgt geen bestand: liever geen stem dan een verkeerd woord. Wat met de hand gekozen is blijft staan."""
    G = lees_json(GEMAAKT, {}); alle = {r["id"]: r for r in regels()}; nieuw, slecht, blijft = 0, [], []
    for t in lees_json(WERK + "/te_doen.json", []):
        i = t["id"]; r = alle.get(i); u = lees_json(f"{UIT}/{i}.json", {})
        if not r or u.get("k") != r["k"] or u.get("ronde", 0) != t.get("ronde", 0): continue
        if G.get(i, {}).get("met_de_hand") and G[i]["k"] == r["k"] and not (t.get("genoemd") and t.get("ronde", 0) > (G[i].get("poging") or [0, -1])[1]): blijft.append(i); continue      # ook als hij pas na deze ronde gekozen is, en je dezelfde lijst nog eens inpakt
        u = herzien(r, u)
        if not goed(u): slecht.append(i); continue
        zet(r, f"{UIT}/{i}"); G[i] = {x: u[x] for x in HOUD if x in u} | {"poging": [u["p"], u.get("ronde", 0), KWALITEIT]}; nieuw += 1
    ruim_op(alle); schrijf_gemaakt(G); B = [p for r in alle.values() for p in bestanden(r) if os.path.exists(p)]
    print(f"{nieuw} nieuw, {len(B)} van {sum(len(bestanden(r)) for r in alle.values())} opnames, samen {sum(map(os.path.getsize, B)) / 1e3:.0f} kB" + (f"; niet goed genoeg: {' '.join(slecht)}" if slecht else "") + (f"; met de hand gekozen, dus blijft: {' '.join(blijft)}" if blijft else ""))
def ruim_op(alle):
    """Weg met opnames van zinnen die er niet meer zijn. Een hele zin die nog niet in stukjes is opgenomen blijft: die klinkt zolang (kern/zinnen.gd)."""
    [os.remove(p) for p in glob.glob(NL + "/*.ogg") if re.sub(r"-\d+$", "", os.path.basename(p)[:-4]) not in alle]
def kies(id_, nr, waarom):
    """Een andere van de vier bewaarde pogingen in het spel zetten, en vastleggen dat iemand die koos."""
    G = lees_json(GEMAAKT, {}); r = next(r for r in regels() if r["id"] == id_); u = lees_json(f"{UIT}/keus/{id_}.{nr}.json"); assert u and u["k"] == r["k"], "die poging is er niet, of hij hoort bij een andere tekst"; u = herzien(r, u)
    zet(r, f"{UIT}/keus/{id_}.{nr}"); G[id_] = {x: u[x] for x in HOUD if x in u} | {"poging": [u["p"], u.get("ronde", 0), KWALITEIT], "met_de_hand": waarom}; schrijf_gemaakt(G); print(f"{id_}: poging {u['p']} | W: {u['gehoord']} | T: {u['tiny_gehoord']}")
def houd(id_, waarom): G = lees_json(GEMAAKT, {}); G[id_]["met_de_hand"] = waarom; schrijf_gemaakt(G); print(id_, "blijft:", waarom)
def keur(ids=(), map_=None):
    """Luistert elk bestand terug zoals het in het spel zit, los van wat maak() ervan vond. map_ = een andere map dan spel/stem."""
    from stem import Meter, lees, naar16, sterkte, luidheid, toonhoogte, SR, LUFS; import numpy as np
    R = [r for r in regels() if not ids or r["id"] in ids]; M = Meter(); O = mond.Oren() if any(mond.namen(PLEK.sub("", r["zeg"])) for r in R) else None; K = {}; mis = 0; ank = {}
    for r in R:
        i = r["id"]; hz = STEM[r["stem"]]["hz"]; B = [p.replace(SPEL + "/stem", map_ or SPEL + "/stem") for p in bestanden(r)]
        if not all(map(os.path.exists, B)): print("MIST", i, flush=True); mis += 1; continue
        if r["stem"] not in ank: ank[r["stem"]] = anker(M, r["stem"])[1]
        Z = Zin(r["zeg"]); D, randen, luid, vorm = [], [], [], []; doel = LUFS + STEM[r["stem"]].get("harder", 0)
        for p, (voor, na) in zip(B, Z.rust):
            w = np.array(lees(p)); aan = np.flatnonzero(sterkte(w) > -42); a, b = rand(w); randen.append([round(a, 2), round(b, 2)]); D.append(w[int(max(0, a - BEGIN) * SR):len(w) - int(max(0, b - EIND) * SR)]); luid.append(round(float(luidheid(D[-1])), 1))
            vorm += [n for n, k in (("vorm", subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=codec_name,sample_rate,channels", "-of", "csv=p=0", p], capture_output=True, text=True).stdout.strip() != "vorbis,24000,1"), ("aanloop", abs(a - voor) > .06), ("stilte aan het eind", abs(b - na) > .06), ("lange stilte", len(aan) > 1 and np.diff(aan).max() * .01 > .71)) if k]
        a, _, q = beluister(M, r, D, ank[r["stem"]]); y = M.tiny.versta(a); T = " ".join(Z.nl); samen = luidheid(plak(D, Z)); q |= dict(zeg=T, tiny=mond.nl_fouten(T, y), tiny_gehoord=y, rand=randen, lufs=luid, hz=round(toonhoogte(a, hz)[0]), kB=round(sum(map(os.path.getsize, B)) / 1e3, 1), ar=[x for w, t in zip(D, Z.nl) for x in mond.na_zin(w, SR, t, M, O, hz)])
        q["mis"] = [n for n, k in (("woorden", q["fout"] and q["tiny"] or q["fout"] > 1), ("volume", abs(samen - doel) > 1 or any(abs(x - doel) > 2.2 for x in luid)), ("andere stem", andere_stem(r["zeg"], q))) if k] + vorm + q["ritmemis"] + [f"Arabisch: {x['naam']}" for x in q["ar"] if (x["goed"] < 2 or mond.geen_hikje(x)) and not STEM[r["stem"]].get("kind")]; K[i] = q; mis += bool(q["mis"])
        print(f"{'MIS  ' if q['mis'] else 'goed '}{i:26} {q['duur']:.2f} s {luid} LUFS {q['hz']} Hz vlot {q['vlot']} eigen {q['eigen']} rand {randen} {q['mis'] or ''} | {r['zeg']} | W: {q['gehoord']} | T: {y}" + "".join(f" | {x['naam']}: {x['goed']} van 3, marge {x['marge']}, {' '.join(x['hoort'].values())} {x['fout'] or ''}" for x in q["ar"]), flush=True)
    json.dump(K, open(WERK + "/keuring.json", "w"), ensure_ascii=False, indent=1, default=float); N = K.values(); print(f"{len(K)} teruggeluisterd, {mis} met een opmerking; Whisper hoort {sum(q['fout'] for q in N)} woorden anders, tinyasr {sum(q['tiny'] for q in N)}, van {sum(len(q['zeg'].split()) for q in N)}; gemiddeld {sum(q['kB'] for q in N) / max(1, len(N)):.1f} kB per zin")
def luister(wie):
    """De stemmen van een dier met dezelfde zinnen, met een stilte ertussen."""
    for w in wie:
        for s in WIE[w]["stemmen"]: achter_elkaar([[(f"{UIT}/{s}/{i}.flac", 0)] for i in WIE[w]["luister"]], s)
def hoor(naam, ids):
    """Zinnen zoals het spel ze laat klinken: zit er een plek voor de Arabische stem in, dan die opname ertussen (een beeld later, net als het spel)."""
    R = {r["id"]: r for r in regels()}; groepen = []
    for i in ids:
        z, nl = Zin(R[i]["zeg"]), iter(bestanden(R[i])); groepen.append([(f"{SPEL}/stem/ar/{d[2]}.ogg" if d[0] == "ar" else next(nl), .017) for d in z.delen])
    achter_elkaar(groepen, naam)
def achter_elkaar(groepen, naam, rust=.8):
    D = os.environ.get("STEM_LUISTER", WORTEL + "/tmp/luister/stemmen"); os.makedirs(D, exist_ok=True); naar = f"{D}/{naam}.mp3"; F = [(f, rust if j == len(g) - 1 else r) for g in groepen for j, (f, r) in enumerate(g)]; n = len(F)
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + [x for f, _ in F for x in ("-i", f)] + ["-filter_complex", "".join(f"[{i}]aresample=48000,apad=pad_dur={r}[a{i}];" for i, (_, r) in enumerate(F)) + "".join(f"[a{i}]" for i in range(n)) + f"concat=n={n}:v=0:a=1", "-ac", "1", "-map_metadata", "-1", "-c:a", "libmp3lame", "-q:a", "2", naar], check=True); print(naar)
def op(machine, wat, *rest):
    """Rekent op een andere machine: brengt de scripts en de lijst, laat het daar als losse eenheid lopen (die gaat door als de lijn wegvalt), en haalt op wat klaar is."""
    D = os.environ.get("STEM_VER", "baab-stem"); ssh = lambda c: subprocess.run(["ssh", machine, c], check=True, capture_output=True, text=True).stdout
    ssh(f"mkdir -p {D}/bron/spel/verhaal {D}/log {D}/werk"); subprocess.run(["rsync", "-az", "--delete", "--exclude", "__pycache__", "--exclude", "online", "--exclude", "arabisch/", "--exclude", "spel", HIER + "/", f"{machine}:{D}/bron/"], check=True); subprocess.run(["rsync", "-az", SPEL + "/verhaal/zinnen.json", f"{machine}:{D}/bron/spel/verhaal/"], check=True)
    if wat == "maken": subprocess.run(["rsync", "-az", WERK + "/te_doen.json", f"{machine}:{D}/werk/"], check=True)
    else: subprocess.run(["rsync", "-az", "--delete", SPEL + "/stem/", f"{machine}:{D}/bron/spel/stem/", "--mkpath"], check=True)
    slot = os.environ.get("STEM_SLOT", ""); eenheid = "baab-stem"
    ssh(f"rm -f {D}/log/{wat}.log; systemd-run --user --unit {eenheid} --collect -p RuntimeMaxSec=7200 -p MemoryMax=30G -p Nice=10 -p WorkingDirectory=$HOME/{D}/bron -E STEM_WERK=$HOME/{D}/werk -E STEM_SPEL=$HOME/{D}/bron/spel -E NODE={os.environ.get('STEM_NODE', 'node')} -E PYTHONUNBUFFERED=1 -E PYTHONWARNINGS=ignore -E TQDM_DISABLE=1 "
        f"-p StandardOutput=append:$HOME/{D}/log/{wat}.log -p StandardError=append:$HOME/{D}/log/{wat}.log {'flock ' + shlex.quote(slot) if slot else ''} $HOME/{D}/werk/venv/bin/python maak.py {wat} {' '.join(rest)}")
    import time
    while subprocess.run(["ssh", machine, f"systemctl --user is-active {eenheid}"], capture_output=True, text=True).stdout.strip() in ("active", "activating"): time.sleep(15)
    print(ssh(f"grep -vE 'Warning|^ *warn|Load|load|Running|voxcpm' {D}/log/{wat}.log")); subprocess.run(["rsync", "-az", f"{machine}:{D}/werk/uit/", UIT + "/"], check=False) if wat == "maken" else None
def reken(T, machine): json.dump(T, open(WERK + "/te_doen.json", "w"), ensure_ascii=False); op(machine, "maken") if machine else subprocess.run([f"{WERK}/venv/bin/python", HIER + "/maak.py", "maken"], check=True)
if __name__ == "__main__":
    A = sys.argv[1:]; machine = (A.pop((j := A.index("--op")) + 1), A.pop(j))[0] if "--op" in A else None; wat = A.pop(0) if A and A[0] in ("lijst", "keur", "luister", "maken", "pak", "kies", "houd", "hoor") else "alles"; os.makedirs(WERK, exist_ok=True)
    vreemd = sorted(set(A[1:] if wat == "hoor" else A[:1] if wat in ("kies", "houd") else A if wat in ("alles", "lijst", "keur") else ()) - {r["id"] for r in regels()})
    if vreemd: sys.exit(f"geen zin uit zinnen.json: {' '.join(vreemd)}" + (". Het Arabisch heeft zijn eigen stem en zijn eigen gereedschap: arabisch/LEESMIJ.md" if any(i.startswith("ar/") for i in vreemd) else ""))
    if wat == "maken": maak(A[0] if A else "0/1")
    elif wat == "keur": op(machine, "keur", *A) if machine else keur(A)
    elif wat == "kies": kies(A[0], int(A[1]), A[2])
    elif wat == "houd": houd(*A[:2])
    elif wat == "hoor": hoor(A[0], A[1:])
    elif wat == "luister":
        wie = A or list(WIE); T = [r for r in voorbeelden(wie) if lees_json(f"{UIT}/{r['id']}.json", {}).get("k") != r["k"]]
        if T: reken(T, machine)
        luister(wie)
    elif wat == "pak": pak()
    else:
        T = nodig(A); print(f"{len(T)} van {len(regels())} te doen" + (": " + " ".join(r["id"] for r in T[:12]) + (" ..." if len(T) > 12 else "") if T else ""))
        for w in WIE: print(f"{w} heeft nog geen stem: ontwerp.py stem {w}") if not WIE[w]["gekozen"] else None
        if wat == "alles" and T: reken(T, machine); pak()
