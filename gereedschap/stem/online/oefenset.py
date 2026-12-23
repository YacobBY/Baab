#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt van losse opnames een oefenverzameling voor het oor: knipt de stilte eraf, kijkt of er echt gezegd wordt wat erbij staat, en verdeelt in afstellen en keuring.
  oefenset.py verzamel <map>              leest <map>/abjad.jsonl (zie kinderen.py) en wat er in <map>/ruw/ staat, maakt <map>/wav/*.wav (16 kHz mono) en <map>/alles.jsonl
  oefenset.py klanken  <map> <model>      een luisteraar die klanken opschrijft (w2v-bert, Arabisch) luistert naar alles: <map>/klanken.jsonl en <map>/klanken.npy
  oefenset.py verdeel  <map>              houdt wat zeker is, verdeelt op spreker, schrijft <map>/lijst.jsonl en telt
Alles blijft in <map>, buiten git: er zitten kinderstemmen in. De luisteraar is met opzet een andere dan het oor van het spel, anders meet het oor zichzelf.
Hoe hij beslist: de luisteraar heeft vaste vergissingen (zacht wordt haa, thaa wordt faa). Daarom leert een simpele keurder van alle ANDERE sprekers hoe elke letter er in
de luisteraar uitziet, en oordeelt dan over de spreker die hij niet kent. `zekerheid` is de kans die hij geeft aan wat er volgens de bron gezegd wordt; onder de helft valt een opname af."""
import collections, glob, hashlib, io, json, os, random, re, sys, zipfile
import numpy as np
SR = 16000
# hoe het klinkt, in de tekens van de luisteraar: < is het hikje, E = ain, ^ = th, * = dh, $ = sj, g = gh, x = ch, hoofdletters de dikke klanken. Alle gewone manieren om het te zeggen, ook thuis.
def open_(c, *a): return [f"{c} {k}{e}" for k in a for e in ("", " <", " h")]
LETTER = {"alif": ["< a l i f", "< a l f", "< i l i f", "< a l ii f"], "baa": open_("b", "aa", "a", "ii", "i"), "taa": open_("t", "aa", "a", "ii", "i"), "thaa": open_("^", "aa", "a", "ii", "i"), "djiem": ["j ii m", "j i m"],
          "haa*": open_("H", "aa", "a"), "chaa": open_("x", "AA", "A", "aa", "a"), "daal": ["d aa l", "d a l"], "dhaal": ["* aa l", "* a l", "z aa l"], "raa": open_("r", "aa", "a", "AA", "A", "ii"), "zaaj": ["z aa y", "z a y", "z a y n", "z ii n", "z aa y n"] + open_("z", "aa"),
          "sien": ["s ii n", "s i n"], "sjien": ["$ ii n", "$ i n"], "saad*": ["S AA d", "S AA D", "S A d"], "daad*": ["D AA d", "D AA D", "D A d", "Z AA d"], "taa*": open_("T", "AA", "A"), "zaa*": open_("Z", "AA", "A"), "ajn*": ["E a y n", "E ii n", "E A y n"],
          "ghajn": ["g A y n", "g a y n", "g ii n"], "faa": open_("f", "aa", "a", "ii"), "qaaf": ["q AA f", "q A f"], "kaaf": ["k aa f", "k a f"], "laam": ["l aa m", "l a m"], "miem": ["m ii m", "m i m"], "noen": ["n uu n", "n u n"], "haa": open_("h", "aa", "a", "ii"),
          "waaw": ["w aa w", "w a w", "w AA w"], "jaa": open_("y", "aa", "a", "ii")}
WOORD = {"baab": ["b aa b", "b a b", "b aa b u n", "b aa b a"], "bajt": ["b a y t", "b ii t"], "doebb": ["d u b", "d u bb", "d i b"], "ab": ["< a b"], "oemm": ["< u m", "< u mm", "< i m"], "jad": ["y a d", "< ii d"], "fam": ["f a m", "f u m"], "maa'": ["m aa <", "m aa", "m a y"],
         "arnab": ["< a r n a b"], "batta": ["b a TT A", "b A TT A", "b A TT a h", "b a TT a h"], "fiel": ["f ii l"], "kalb": ["k a l b", "k a l i b"], "qamar": ["q A m a r"], "sjams": ["$ a m s", "$ a m i s"], "thoem": ["^ uu m", "t uu m"], "tamr": ["t a m r", "t a m i r"],
         "kitaab": ["k i t aa b"], "djamal": ["j a m a l"], "raml": ["r a m l", "r a m i l"], "nadjm": ["n a j m", "n a j i m", "n i j m a"], "choebz": ["x u b z", "x U b z", "x u b i z"], "warda": ["w a r d a", "w a r d a h"], "naar": ["n aa r", "n AA r"], "ranaa": ["r a n aa", "r A n aa"]}
STUK = {"thi": ["^ i"], "si": ["s i"], "da*": ["D A"], "za*": ["Z A"], "koe": ["k u"], "qoe": ["q U", "q u"], "ha*": ["H a"], "ha": ["h a"], "'a*": ["E a"], "a": ["< a"]}

def knip(a):
    """(geluid met 0,2 s stilte eromheen, duur van de spraak, hoeveel dB de spraak boven de stilte uitkomt)"""
    h = SR // 100; n = len(a) // h; e = 10 * np.log10((a[:n * h].reshape(n, h).astype(np.float64) ** 2).mean(1) + 1e-10); top, vloer = np.percentile(e, 97), np.percentile(e, 10)
    aan = np.flatnonzero(e > max(top - 28, vloer + 6))
    if len(aan) < 5: return None
    gr = np.split(aan, np.flatnonzero(np.diff(aan) > 30) + 1); g = max(gr, key=lambda q: float((10 ** (e[q] / 10)).sum()))      # de luidste groep: niet de klik ervoor of een ander erna
    b, t = max(0, (g[0] - 20) * h), min(len(a), (g[-1] + 21) * h)
    return a[b:t], (g[-1] - g[0] + 1) / 100, float(top - vloer)
def wav_uit(pad, a):
    import wave
    a = np.asarray(a, np.float32); a = a / max(1e-6, np.abs(a).max()) * .7
    with wave.open(pad, "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((a * 32767).astype("<i2").tobytes())
def wav_in(pad):
    import wave
    with wave.open(pad, "rb") as f: return np.frombuffer(f.readframes(f.getnframes()), "<i2").astype(np.float32) / 32768

def toon(a):
    """toonhoogte in Hz (midden van de stemhebbende stukjes), of None"""
    r = []
    for i in range(0, len(a) - 640, 160):
        x = a[i:i + 640] * np.hanning(640); s = np.fft.irfft(np.abs(np.fft.rfft(x, 2048)) ** 2)[:400]
        if (x ** 2).mean() < 1e-4 or s[0] <= 0: continue
        k = int(np.argmax(s[32:230])) + 32                                             # 70 tot 500 Hz
        if s[k] / s[0] > .5: r.append(SR / k)
    return float(np.median(r)) if len(r) > 8 else None

def verzamel(m):
    import soundfile as sf
    from scipy.signal import resample_poly
    os.makedirs(m + "/wav", exist_ok=True); uit = []; weg = collections.Counter(); gezien = set()
    def bij(id_, ruw, **r):
        a, sr = sf.read(ruw, dtype="float32", always_2d=True); a = a.mean(1); a = a if sr == SR else resample_poly(a, SR, sr).astype(np.float32); k = knip(a)
        if k is None: weg[r["bron"] + " stil"] += 1; return
        h = hashlib.md5(k[0].tobytes()).digest()
        if h in gezien: weg[r["bron"] + " dubbel"] += 1; return                            # in de bron zit soms twee keer precies dezelfde opname
        gezien.add(h)
        wav_uit(f"{m}/wav/{id_}.wav", k[0]); uit.append({"id": id_, "wav": f"wav/{id_}.wav", **r, "duur": round(k[1], 2), "ruis_db": round(k[2]), "toon": toon(k[0] / max(1e-6, np.abs(k[0]).max()))})
    for i, r in enumerate(map(json.loads, open(m + "/abjad.jsonl", encoding="utf-8"))):
        bij(f"a{i:05d}", f"{m}/abjad/{r['wav']}", bron="abjad", soort=r["soort"], tekst=r["tekst"], ons_id=r["id"], spreker="kind", wie=r["kind"], leert_het="nee")
    AR = {"ألف": "alif", "الف": "alif", "باء": "baa", "تاء": "taa", "ثاء": "thaa", "جيم": "djiem", "حاء": "haa*", "خاء": "chaa", "دال": "daal", "ذال": "dhaal", "راء": "raa", "زاي": "zaaj", "سين": "sien", "شين": "sjien", "صاد": "saad*", "ضاد": "daad*", "طاء": "taa*", "ظاء": "zaa*",
          "عين": "ajn*", "غين": "ghajn", "فاء": "faa", "قاف": "qaaf", "كاف": "kaaf", "لام": "laam", "ميم": "miem", "نون": "noen", "هاء": "haa", "واو": "waaw", "ياء": "jaa"}
    n = 0
    for p in sorted(glob.glob(m + "/ruw/letters_asr/*.parquet")):
        import pyarrow.parquet as pq
        for blok in pq.ParquetFile(p).iter_batches(200):
            for q in blok.to_pylist():
                wie = re.sub(r"\s*\(\d+\)", "", os.path.splitext(os.path.basename(q["audio"]["path"]))[0]); wie = re.sub(r"^\d_\d_", "", wie)
                c = re.search(r"[Tt](\d+)", wie); wie = "T" + c[1] if c and not wie.startswith("Taj") else "Taj"      # Laam_T52 en Laam_t52b -> T52: de code van de bron voor een spreker, geen naam. Bij Taj weet je het niet: samen een
                bij(f"l{n:05d}", io.BytesIO(q["audio"]["bytes"]), bron="letters", soort="letter", tekst=q["transcription"], ons_id=AR[q["transcription"]], spreker="onbekend", wie="l" + hashlib.sha256(wie.encode()).hexdigest()[:6], leert_het="onbekend"); n += 1
    z = m + "/ruw/indo.zip"
    if os.path.exists(z):
        NR = {0: ("thi", "ثِ"), 1: ("si", "سِ"), 2: ("da*", "ضَ"), 3: ("za*", "ظَ"), 4: ("koe", "كُ"), 5: ("qoe", "قُ"), 6: ("ha*", "حَ"), 7: ("ha", "هَ"), 8: ("'a*", "عَ"), 9: ("a", "أَ")}
        with zipfile.ZipFile(z) as f:
            namen = sorted(i.filename for i in f.infolist() if i.filename.endswith(".wav"))
            def persoon(n): return 0 if n < 20 else 1 if n == 40 or 126 <= n <= 128 else 200 + (n - 129) // 4 if n > 128 else 100 + (n - 42) // 4      # vier rondes per persoon, samen 26; aan de toonhoogte nagekeken
            for x in namen:
                b = os.path.basename(x)[:-4]; k = NR[int(b[:2])]
                bij(f"i{b}", io.BytesIO(f.read(x)), bron="leerlingen", soort="stuk", tekst=k[1], ons_id=k[0], spreker="onbekend", wie=f"i{persoon(int(b[2:])):03d}", leert_het="ja")
    # vrije opnames van volwassenen (commons.py): een letter of een woord per bestand
    b = m + "/ruw/commons/herkomst.json"
    if os.path.exists(b):
        sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../woorden")); sys.dont_write_bytecode = True; from arabisch import NAAM
        W = {**AR, **NAAM, "أ": "alif", "بـ": "baa", "باب": "baab", "نار": "naar", "رنا": "ranaa", "بيت": "bajt", "نون": "noen", "سين": "sien", "عين": "ajn*", "لام": "laam", "زين": "zaaj"}
        for i, r in enumerate(json.load(open(b, encoding="utf-8"))):
            q = re.match(r"File:(?:LL-Q\d+ \([a-z]+\)-(.+)-|Ar-)(.+)\.\w+$", r["titel"]); pad = m + "/ruw/commons/" + r["bestand"]
            if not q or not os.path.exists(pad) or os.path.getsize(pad) != r["bytes"]: continue
            w = re.sub("[\u064b-\u0652]", "", q[2])
            if w in W: bij(f"c{i:04d}", pad, bron="commons", soort="woord" if W[w] in WOORD else "letter", tekst=q[2], ons_id=W[w], spreker="onbekend", wie="c" + hashlib.sha256((q[1] or r["maker"]).encode()).hexdigest()[:6], leert_het="onbekend")
    # man of vrouw: aan de toonhoogte van alles wat iemand zei; ertussenin blijft onbekend
    per = collections.defaultdict(list)
    for r in uit:
        if r["toon"]: per[r["wie"]].append(r["toon"])
    for r in uit:
        if r["spreker"] == "onbekend" and len(per[r["wie"]]) >= 1:
            h = float(np.median(per[r["wie"]])); r["spreker"] = "man" if h < 155 else "vrouw" if 170 < h < 265 else "onbekend"
        r["toon"] = r["toon"] and round(r["toon"])
    with open(m + "/alles.jsonl", "w", encoding="utf-8") as f: f.writelines(json.dumps(r, ensure_ascii=False) + "\n" for r in uit)
    print(len(uit), "opnames", dict(collections.Counter(r["bron"] for r in uit)), "| weg:", dict(weg))

def klanken(m, model):
    import torch
    from transformers import AutoFeatureExtractor, Wav2Vec2BertForCTC
    toestel = "cuda" if torch.cuda.is_available() else "cpu"
    f = AutoFeatureExtractor.from_pretrained(model); net = Wav2Vec2BertForCTC.from_pretrained(model, torch_dtype=torch.float16 if toestel == "cuda" else torch.float32).eval().to(toestel)
    nr = json.load(open(model + "/vocab.json", encoding="utf-8")); teken = {v: k for k, v in nr.items()}; leeg = nr["[PAD]"]; over = {"|", "[UNK]", "[PAD]"}
    def pas(d): r = [(n, v) for n, vs in d.items() for v in vs]; d_ = [torch.tensor([nr[x] for x in v.split()]) for _, v in r]; return [n for n, _ in r], torch.cat(d_), torch.tensor([len(x) for x in d_])
    tabel = {"letter": pas(LETTER), "woord": pas(WOORD), "stuk": pas(STUK)}
    rij = sorted((json.loads(x) for x in open(m + "/alles.jsonl", encoding="utf-8")), key=lambda r: r["duur"]); beeld = {}
    with open(m + "/klanken.jsonl", "w", encoding="utf-8") as uit:
        for i in range(0, len(rij), 24):
            deel = rij[i:i + 24]; g = [np.concatenate([np.zeros(3200, np.float32), wav_in(f"{m}/{r['wav']}"), np.zeros(3200, np.float32)]) for r in deel]
            x = f(g, sampling_rate=SR, return_tensors="pt", padding=True, return_attention_mask=True)
            with torch.no_grad(): o = net(x["input_features"].to(toestel, net.dtype), attention_mask=x["attention_mask"].to(toestel), output_hidden_states=True)
            lp = torch.log_softmax(o.logits.float(), -1).cpu(); h = o.hidden_states[-1].float()
            lang = net._get_feat_extract_output_lengths(x["attention_mask"].sum(-1)).tolist()
            for j, (r, k, L) in enumerate(zip(deel, lp, lang)):
                k = k[:int(L)]; v = h[j, :int(L)]; n3 = max(1, int(L) // 3)                # gemiddelde, spreiding, en het begin en eind apart: de medeklinker zit vooraan
                beeld[r["id"]] = torch.cat([v.mean(0), v.std(0), v[:n3].mean(0), v[-n3:].mean(0)]).cpu().numpy().astype(np.float16)
                namen, doelen, lengtes = tabel[r["soort"]]
                s = -torch.nn.functional.ctc_loss(k[:, None].expand(-1, len(namen), -1), doelen, torch.full((len(namen),), len(k)), lengtes, blank=leeg, reduction="none", zero_infinity=False)
                best = {}
                for n, w in zip(namen, s.tolist()): best[n] = max(w, best.get(n, -1e9))
                p = k.argmax(-1).tolist(); hoort = " ".join(teken[b] for a, b in zip([None] + p, p) if a != b and teken[b] not in over)
                ander = max((w, n) for n, w in best.items() if n != r["ons_id"]); uit.write(json.dumps({"id": r["id"], "hoort": hoort, "marge": round(best[r["ons_id"]] - ander[0], 1), "liever": ander[1]}, ensure_ascii=False) + "\n")
            if i // 24 % 100 == 0: print(i + len(deel), "van", len(rij), flush=True)
    np.save(m + "/klanken.npy", np.stack([beeld[r["id"]] for r in map(json.loads, open(m + "/klanken.jsonl", encoding="utf-8"))])); print("KLAAR", len(rij))

def keurder(X, y, wie, delen=6, straf=30.):
    """kans per soort voor elke opname, door een keurder die deze spreker nooit gehoord heeft (ridge-regressie, daarna een softmax met een passende schaal)"""
    X = X.astype(np.float32); X = (X - X.mean(0)) / (X.std(0) + 1e-3); X = np.c_[X / np.sqrt(X.shape[1]), np.ones(len(X), np.float32)]; soorten = sorted(set(y)); nr = {s: i for i, s in enumerate(soorten)}
    Y = np.full((len(y), len(soorten)), 0., np.float32); Y[np.arange(len(y)), [nr[q] for q in y]] = 1; groep = np.array([int(hashlib.sha256(w.encode()).hexdigest(), 16) % delen for w in wie]); uit = np.zeros_like(Y)
    for d in range(delen):
        t = groep != d
        if t.all(): continue
        A = X[t].T @ X[t] + straf / len(X) * np.eye(X.shape[1], dtype=np.float32) * t.sum() / 100; uit[~t] = X[~t] @ np.linalg.solve(A, X[t].T @ Y[t])
    def verlies(s): q = uit * s; q = q - q.max(1, keepdims=True); return -(q[Y > 0] - np.log(np.exp(q).sum(1))).mean()
    s = min(np.arange(1, 40, .5), key=verlies); q = np.exp(uit * s - (uit * s).max(1, keepdims=True)); return q / q.sum(1, keepdims=True), soorten

def verdeel(m):
    K = [json.loads(x) for x in open(m + "/klanken.jsonl", encoding="utf-8")]; X = np.load(m + "/klanken.npy"); plek = {k["id"]: i for i, k in enumerate(K)}
    alles = [json.loads(x) for x in open(m + "/alles.jsonl", encoding="utf-8")]; goed, twijfel = [], []
    for soort in sorted({r["soort"] for r in alles}):
        rij = [r for r in alles if r["soort"] == soort]; p, soorten = keurder(X[[plek[r["id"]] for r in rij]], [r["ons_id"] for r in rij], [r["wie"] for r in rij])
        print(f"keurder {soort}: {np.mean([soorten[k] == r['ons_id'] for k, r in zip(p.argmax(1), rij)]):.0%} van {len(rij)} opnames zoals de bron zegt, bij sprekers die hij niet kende")
        for r, q in zip(rij, p):
            k = K[plek[r["id"]]]; r.update(zekerheid=round(float(q[soorten.index(r["ons_id"])]), 2), keurder=soorten[int(q.argmax())], hoort=k["hoort"])
            (goed if .12 <= r["duur"] <= 2.2 and r["ruis_db"] >= 12 and r["zekerheid"] >= .5 else twijfel).append(r)
    # op spreker verdelen, per bron: ongeveer 60 % afstellen, 40 % keuring; niemand zit in allebei
    lot = random.Random(4); deel = {}
    for b in sorted({r["bron"] for r in goed}):
        wie = sorted({r["wie"] for r in goed if r["bron"] == b}); lot.shuffle(wie); n = max(1, round(len(wie) * .6)) if len(wie) > 1 else 1
        for i, w in enumerate(wie): deel[b, w] = "afstellen" if i < n else "keuring"
    taj = "l" + hashlib.sha256(b"Taj").hexdigest()[:6]; deel["letters", taj] = "afstellen"      # misschien meer dan een mens: dan maar allemaal aan een kant
    for r in goed: r["deel"] = deel[r["bron"], r["wie"]]
    for naam, rij in (("lijst", goed), ("twijfel", twijfel)):
        with open(f"{m}/{naam}.jsonl", "w", encoding="utf-8") as f: f.writelines(json.dumps(r, ensure_ascii=False) + "\n" for r in rij)
    print(len(goed), "zeker,", len(twijfel), "twijfel")
    for b in sorted({r["bron"] for r in goed}):
        print("==", b)
        for soort in ("letter", "woord", "stuk"):
            t = collections.defaultdict(lambda: [0, set(), 0])
            for r in goed:
                if r["bron"] == b and r["soort"] == soort: t[r["ons_id"]][0] += 1; t[r["ons_id"]][1].add(r["wie"])
            for r in twijfel:
                if r["bron"] == b and r["soort"] == soort: t[r["ons_id"]][2] += 1
            if t: print(f"  {soort}: " + " · ".join(f"{k} {v[0]} ({len(v[1])} sprekers, {v[2]} twijfel)" for k, v in sorted(t.items())))
    print("sprekers per deel:", {d: len({(r["bron"], r["wie"]) for r in goed if r["deel"] == d}) for d in ("afstellen", "keuring")}, "opnames per deel:", dict(collections.Counter(r["deel"] for r in goed)))

if __name__ == "__main__":
    if len(sys.argv) < 3 or sys.argv[1] not in ("verzamel", "klanken", "verdeel"): sys.exit(__doc__)
    {"verzamel": verzamel, "klanken": klanken, "verdeel": verdeel}[sys.argv[1]](*sys.argv[2:])
