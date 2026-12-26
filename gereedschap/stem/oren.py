# SPDX-License-Identifier: GPL-3.0-or-later
"""Arabische oren: zegt de stem een Arabisch woord zoals een leraar het voorzegt? Drie luisteraars die klanken opschrijven (geen woorden), en een paar metingen.
    klanken("بَابْ")  ->  ["b", "aa", "b", "Q"]                  O = Oren(); O.keur(geluid16k, klanken("بَابْ"), hz=285)  ->  {"goed": 3, "marge": 3.1, "hoort": {...}, "fout": {...}}
De luisteraars: mu31 en ua zijn geleerd op klassieke voordracht, mm op schooltaal; alle drie van een andere maker (MIT, MIT, Apache-2.0). De nieuwere muaalem v3_2 heeft een eigen licentie met extra voorwaarden: die gebruikt dit script niet.
Schrift: ' = hamza (de keel gaat dicht), a i u kort, aa ii uu lang, ee = een aa die naar è gaat, AA = een donkere aa, Q = het nastootje van een b of d aan het eind, H kh gh 3 th dh sh dj S D T Z.
Een luisteraar vindt het goed als de goede klanken beter passen dan elke bekende fout: korte en lange klinkers verwisseld, geen hamza, een b die p of t wordt ("baap"), een klank die erop lijkt.
Zo zijn ze geijkt (23 december 2026): een hoge stem wordt eerst lager en trager afgespeeld, met een vloertje ruis eronder. Anders horen ze in een los "baa" een d; zo horen ze "baap" en "taa" van een Nederlandse stem
wel als fout, en "baa" en "alif" als goed. Een hamza helemaal aan het eind horen ze ook bij mensen niet zomaar: die wordt eerst gekeurd met een klinker erachter (baa'an), en daarna met de keelproef (`keel`) en gemeten (`dicht`)."""
import os, re, glob, json, math, numpy as np
HUIS = ("obadx/muaalem-model-v3_1", "uabbas79/quran-phoneme-w2v-bert", "MostafaMaroof/w2v-bert-2.0-arabic-phoneme-asr"); NAAM = ("mu31", "ua", "mm"); BEELD = .04; RAND = .4; LAAG = 225
A, I, U, AN, IN, UN, SJ, SU, DOLK = "\u064e\u0650\u064f\u064b\u064d\u064c\u0651\u0652\u0670"
MEDE = dict(zip("بتثجحخدذرزسشصضطظعغفقكلمنهوي", "b t th dj H kh d dh r z s sh S D T Z 3 gh f q k l m n h w y".split())) | {c: "'" for c in "ءأإؤئ"}
KORT = {A: "a", I: "i", U: "u"}; LANG = {"a": "aa", "i": "ii", "u": "uu"}; TERUG = {v: k for k, v in LANG.items()}; KLINKER = set("a i u aa ii uu ee AA".split()); STOOT = set("b d dj T q".split())
DONKER = set("r kh gh q S D T Z".split())                          # hierna mag een aa donker zijn
LIJKT = dict(b="t d m f", t="d s T", th="t s", dj="d sh y", H="h kh 3", kh="H gh k", d="t D n", dh="d l z", r="l gh", z="s dh", s="th sh S", sh="s", S="s", D="d Z", T="t", Z="dh z", gh="kh 3 r", f="th b s", q="k gh", k="q t", l="r n", m="n b", n="m l", h="H '", w="b m", y="w l") | {"3": "' H", "'": "h 3 t b"}

# ------------------------------------------------------------------ van schrift naar klank
def klanken(ar):
    """Een of meer woorden met alle klinkertekens -> de klanken, zoals je ze zegt als je na elk leesteken even wacht."""
    uit = []; T = re.findall(r"[\u0621-\u064a\u0671][\u064b-\u0652\u0670]*", ar)
    for i, t in enumerate(T):
        c, k = t[0], set(t[1:]); v = uit[-1] if uit else ""
        if c == "آ": uit += ["'", "aa"]; continue
        if c in "اىٱ" and not k & set(KORT): uit[-1:] = ["aa"] if v == "a" else uit[-1:]; continue                      # de alif maakt de a lang; onder tanwien is hij stil
        if c == "و" and v == "u" and not k - {SU} or c == "ي" and v == "i" and not k - {SU}: uit[-1] = LANG[v]; continue
        m = "'" if c == "ا" else "h" if c == "ة" else MEDE[c]; uit += [m, m] if SJ in k else [m]
        uit += [KORT[x] for x in KORT if x in k] + [y for x, y in ((AN, "a"), (IN, "i"), (UN, "u")) if x in k for y in (y, "n")]
        if DOLK in k: uit = [x for x in uit[:-1]] + ["aa"] if uit[-1] == "a" else uit + ["aa"]
        if m in STOOT and (SU in k or i == len(T) - 1 and not k): uit.append("Q")
    return uit
# Een th schrijven ze in een los woord graag op als s of f, en een dh als z, ook bij mensen. Dat verschil meten we daarom (`sis`), en minstens een van de drie moet de th zelf opschrijven (`raak`).
def fout_kan(K, tot=None):
    """Alle bekende fouten van dit woord, een voor een: {naam: klanken}. tot: alleen fouten in de eerste zoveel klanken (de rest is een staartje dat er nog af gaat, of wat er in de zin na komt)."""
    F = {f"een {x} erachter": K + [x] for x in "aiu"} if tot is None and K[-1] not in KLINKER | {"Q", "'"} else {}
    for i, k in enumerate(K[:tot]):
        if k in ("a", "aa") and K[i + 1:i + 2] != ["3"]: F[f"te open {k} ({i + 1}e klank)"] = K[:i] + ["a", "3"] + K[i + 1:]                     # een Nederlandse aa ("aalif") klinkt voor hen alsof er een ajn achter zit
        ruil = lambda *x: K[:i] + list(x) + K[i + 1:]; zet = lambda naam, f: F.update({f"{naam} ({i + 1}e klank)": f}) if f and f != K else None
        if k in LANG:
            zet(f"lange {k}", ruil(LANG[k])); [zet(f"{k} wordt {x}", ruil(x)) for x in LANG if x != k]
            if i and i + 1 < len(K) and not {K[i - 1], K[i + 1]} & (KLINKER | {"Q"}): zet(f"geen {k}", ruil())      # "alf" voor alif: in Arabisch schrift staat er hetzelfde, dus wie letters opschrijft merkt het niet
        elif k in TERUG:
            zet(f"korte {TERUG[k]}", ruil(TERUG[k])); [zet(f"{k} wordt {x}", ruil(x)) for x in TERUG if x != k]
            if k == "aa": zet("naar è", ruil("ee")); donker = i and K[i - 1] in DONKER or i + 1 < len(K) and K[i + 1] in DONKER; None if donker else zet("donkere aa", ruil("AA"))
        elif k == "Q": [zet(f"geen stem: {x}", K[:i - 1] + [x] + K[i + 1:]) for x in "ptf"]; zet("eind weg", K[:i - 1] + K[i + 1:]); zet("klinker erachter", ruil("a"))
        else: [zet(f"{k} wordt {x}", ruil(x)) for x in LIJKT[k].split()]; zet(f"geen {k}", ruil()) if k != "'" or i else None      # een hamza aan het begin zegt iedereen vanzelf
    return F

# ------------------------------------------------------------------ de luisteraars
QU = {v: k for k, v in MEDE.items()} | {"'": "ء", "a": A, "i": I, "u": U, "Q": "\u0687"}; QU_LANG = {"aa": (A, "ا"), "ii": (I, "\u06e6"), "uu": (U, "\u06e5"), "ee": ("\u06ea", "ـ")}
MM = {k: k for k in "b p t H d r z s S D T Z g f q k l m n h w y a i u aa ii uu AA".split()} | {"'": "<", "th": "^", "dj": "j", "kh": "x", "dh": "*", "sh": "$", "3": "E", "gh": "g"}
def map_van(naam):
    for h in (os.environ.get("STEM_WERK", "") + "/hf", os.path.expanduser("~/.cache/huggingface")):
        p = glob.glob(f"{h}/hub/models--{naam.replace('/', '--')}/snapshots/*")
        if p: return p[0]
    raise SystemExit(f"model {naam} ontbreekt: draai inrichten.sh")
class Oor:
    """Een w2v-bert die klanken opschrijft (CTC, een beeldje per 40 ms)."""
    def __init__(s, naam, ap):
        import torch; from transformers import Wav2Vec2BertConfig, Wav2Vec2BertModel; from safetensors.torch import load_file
        p = map_van(naam); c = json.load(open(p + "/config.json")); w = load_file(p + "/model.safetensors"); s.torch, s.ap, s.mm, s.vloer = torch, ap, "Mostafa" in naam, "uabbas" in naam
        s.m = Wav2Vec2BertModel(Wav2Vec2BertConfig(**{k: x for k, x in c.items() if k not in ("model_type", "architectures", "torch_dtype", "dtype")})); mist = s.m.load_state_dict({k[14:]: x for k, x in w.items() if k.startswith("wav2vec2_bert.")}, strict=False)
        assert not [k for k in mist.missing_keys if "masked_spec" not in k], mist; s.m = s.m.eval().to(ap, torch.float16 if ap == "cuda" else torch.float32)
        kop = [k for k in w if k.endswith("lm_head.weight") or k.endswith("lm_head.phonemes.weight")][0]; s.kop = w[kop].float().to(ap), w[kop[:-6] + "bias"].float().to(ap); v = json.load(open(p + "/vocab.json")); s.nr = v.get("phonemes", v); s.teken = {i: t for t, i in s.nr.items()}; s.leeg = s.nr["[PAD]"]
    def kans(s, a16):
        """[beeldjes, klanken], log-kans"""
        import torchaudio; t = s.torch
        with t.no_grad():
            f = torchaudio.compliance.kaldi.fbank(t.as_tensor(np.asarray(a16, np.float32))[None] * 32768., num_mel_bins=80, dither=0., window_type="povey", sample_frequency=16000); v = f.var(0, keepdim=True)
            if s.vloer: v = v.clamp(min=float(v.median()))                            # dit model wil dat bijna lege banden niet opgeblazen worden
            f = (f - f.mean(0, keepdim=True)) / t.sqrt(v + 1e-7); f = f[:len(f) // 2 * 2].reshape(1, -1, 160).to(s.ap, s.m.dtype); h = s.m(f, attention_mask=t.ones(f.shape[:2], dtype=t.long, device=s.ap)).last_hidden_state[0].float(); return t.log_softmax(h @ s.kop[0].T + s.kop[1], -1).cpu()
    def lees(s, k):
        r, vorig = [], None
        for n in k.argmax(-1).tolist():
            if n != vorig and n != s.leeg and s.teken[n] not in ("|", "[UNK]", "sil"): r.append(s.teken[n])
            vorig = n
        return " ".join(r) if s.mm else "".join(r)
    def rijen(s, K):
        """De klanken als nummers van dit model; bij een lange klinker elke lengte die mag (2, 4 of 6 tellen). [] = deze klank kent het niet"""
        R = [[]]
        for k in K:
            if s.mm:
                if k == "Q": continue
                if MM.get(k) not in s.nr: return []
                R = [r + [s.nr[MM[k]]] for r in R]
            elif k in QU_LANG: R = [r + [s.nr[QU_LANG[k][0]]] + [s.nr[QU_LANG[k][1]]] * n for r in R for n in (2, 4, 6)]
            elif k == "Q": R = [r + e for r in R for e in ([], [s.nr[QU["Q"]]])]
            elif k in QU: R = [r + [s.nr[QU[k]]] for r in R]
            else: return []
        return R
    def past(s, k, K):
        t = s.torch; b = -1e9
        for r in s.rijen(K):
            if len(r) + sum(x == y for x, y in zip(r, r[1:])) <= len(k): b = max(b, -float(t.nn.functional.ctc_loss(k[:, None], t.tensor([r]), t.tensor([len(k)]), t.tensor([len(r)]), blank=s.leeg, reduction="sum")))
        return b
    def leg(s, k, K):
        """Waar zit elke klank? -> [[eerste, laatste beeldje], ...] langs de beste weg (Viterbi)"""
        rij, van = [], []
        for i, x in enumerate(K):
            r = (s.rijen([x]) or [[]])[0]; rij += r; van += [i] * len(r)
        E0 = k.numpy(); T, L = len(E0), len(rij); st = np.full(2 * L + 1, s.leeg); st[1::2] = rij; E = E0[:, st]; n = len(st); D = np.full(n, -1e9); D[:2] = E[0, :2]; B = np.zeros((T, n), np.int8); sp = np.zeros(n, bool); sp[3::2] = [rij[j] != rij[j - 1] for j in range(1, L)]
        for t in range(1, T): a = np.stack([D, np.concatenate([[-1e9], D[:-1]]), np.where(sp, np.concatenate([[-1e9, -1e9], D[:-2]]), -1e9)]); B[t] = a.argmax(0); D = a.max(0) + E[t]
        j = n - 1 if D[n - 1] >= D[n - 2] else n - 2; pad = []
        for t in range(T - 1, -1, -1): pad.append(j); j -= int(B[t, j])
        uit = [None] * len(K)
        for t, j in enumerate(pad[::-1]):
            if j % 2: i = van[j // 2]; uit[i] = [uit[i][0] if uit[i] else t, t]
        return [x or uit[max(0, i - 1)] for i, x in enumerate(uit)]                  # het nastootje hoort bij de letter ervoor
def hamza(keel): return sum(v > (-3 if n == "ua" else 0) for n, v in keel.items())                             # hoeveel van de drie de hamza aan het eind horen
def raak(hoort, K): return sum((MM if n == "mm" else QU).get(K[0], "?") in h for n, h in hoort.items())      # hoeveel luisteraars de eerste letter ook echt zo opschrijven
class Oren:
    def __init__(s, ap=None):
        import torch; ap = ap or ("cuda" if torch.cuda.is_available() and torch.cuda.mem_get_info()[0] > 9e9 else "cpu"); s.o = {n: Oor(h, ap) for n, h in zip(NAAM, HUIS)}
    def bied(s, a16, hz, anders=1.):
        """Zoals de luisteraars het gewend zijn: een volwassen stem, met een beetje kamer eromheen. -> (geluid, hoeveel trager)"""
        import librosa
        r = anders * (min(1., max(.75, LAAG / hz)) if hz else .85); a = np.asarray(a16, np.float32); a = librosa.resample(a, orig_sr=16000 * r, target_sr=16000) if r < .99 else a; x = np.pad(a / max(1e-6, np.abs(a).max()) * .5, int(RAND * 16000)); return (x + np.random.default_rng(1).normal(0, .0022, len(x))).astype(np.float32), 1 / r
    def keur(s, a16, K, hz=0, tot=None, keer=1, laat=()):
        """-> goed = hoeveel van de drie de goede klanken het liefst horen, marge = hoeveel liever (gemiddeld, in log-kans, per luisteraar hoogstens 6), fout = wat hij anders liever hoort. keer=3: drie keer luisteren, net iets lager en hoger afgespeeld; dan hangt het niet van een toevalletje af. laat = fouten waar niet op gelet wordt ("n wordt m")"""
        F = {x: y for x, y in fout_kan(K, tot).items() if not x.startswith(tuple(laat) or "-")}; hoort, marge, fout = {}, {}, {}; A = [s.bied(a16, hz, x)[0] for x in (1., .94, 1.06)[:keer]]
        for n, o in s.o.items():
            L = [o.kans(a) for a in A]; g = np.mean([o.past(k, K) for k in L]); f = {x: float(np.mean([o.past(k, y) for k in L])) for x, y in F.items()}; x = max(f, key=f.get); hoort[n], marge[n], fout[n] = o.lees(L[0]), round(float(g - f[x]), 1), x
        return dict(goed=sum(m > 0 for m in marge.values()), marge=round(float(np.mean([min(6, max(-12, m)) for m in marge.values()])), 1), per=marge, hoort=hoort, fout={n: x for n, x in fout.items() if marge[n] <= 0})
    def begin(s, a16, K):
        """De keuring hierboven speelt alles lager en trager af, en dan verdwijnt soms wat op haar eigen toon wel te horen is: een b die op een d lijkt. Dit luistert op haar eigen toon, en alleen naar de eerste medeklinker.
        -> hoeveel van de drie hem liever horen dan elke letter die erop lijkt"""
        i = next((i for i, k in enumerate(K) if k in LIJKT and k != "'"), None)
        if i is None: return len(s.o)
        x = np.pad(np.asarray(a16, np.float32) / max(1e-6, np.abs(a16).max()) * .5, int(RAND * 16000)); x = (x + np.random.default_rng(1).normal(0, .0022, len(x))).astype(np.float32); n = 0
        for o in s.o.values(): k = o.kans(x); n += o.past(k, K) > max(o.past(k, K[:i] + [b] + K[i + 1:]) for b in LIJKT[K[i]].split())
        return n
    def keel(s, w, sr, K, hz):
        """De keelproef: hoort een luisteraar de hamza aan het eind? De twee van de voordracht kennen hem alleen na een heel lange klinker, mm alleen na een korte. Daarom krijgt elk hetzelfde geluid met een klinker van die lengte.
        -> hoeveel liever met hamza dan zonder, per luisteraar. Bij mensen +3 tot +9 (ua rond -1); eindigt de klinker open, dan -1 tot -10."""
        from stem import naar16
        S = max(klinkers(w, sr), key=lambda x: x[1] - x[0], default=[0, 0]); b, e = S[0] + .05, S[1] - .07; uit = {}
        if e - b < .03: return {n: -9. for n in s.o}
        for n, o in s.o.items(): f = max(.12, ((.23 if n == "mm" else 1.25) - (S[1] - S[0]) + e - b) / (e - b)); k = o.kans(s.bied(naar16(rek(w, sr, b, e, f), sr), hz)[0]); uit[n] = round(o.past(k, K) - o.past(k, K[:-1]), 1)
        return uit
    def plek(s, a16, K, hz=0):
        """Per klank [begin, eind] in seconden, volgens de luisteraar die het woord in zijn geheel het beste vindt passen."""
        a, trager = s.bied(a16, hz); beste = max(((o.past(k, K) / max(1, len(o.rijen(K)[0])), n, k) for n, o in s.o.items() if o.rijen(K) for k in [o.kans(a)]), key=lambda x: x[0]); L = s.o[beste[1]].leg(beste[2], K)
        return [[max(0., (x[0] * BEELD - RAND) / trager), max(0., ((x[1] + 1) * BEELD - RAND) / trager)] if x else None for x in L]

# ------------------------------------------------------------------ meten en bijwerken aan het geluid
STAP = .0025
def niveau(w, sr, venster=.008, laag=0):
    """dB per 2,5 ms"""
    if laag: from scipy.signal import butter, sosfiltfilt; w = sosfiltfilt(butter(4, laag, "high", fs=sr, output="sos"), w)
    e = np.concatenate([[0], np.cumsum(np.asarray(w, np.float64) ** 2)]); k = (np.arange(0, len(w) / sr, STAP) * sr).astype(int); h = int(venster * sr / 2); a, b = np.maximum(0, k - h), np.minimum(len(w), k + h); return 10 * np.log10((e[b] - e[a]) / np.maximum(1, b - a) + 1e-12)
def dal(w, sr, van, tot):
    """Tussen de aa en de klinker erna gaat de keel dicht: waar is het 20 dB gezakt (of zo diep als het gaat), en hoe diep is het dal? -> (s, dB)"""
    d = niveau(w, sr); a = max(0, min(int(van / STAP), len(d) - 4)); b = max(a + 2, int(tot / STAP)); i = a + int(np.argmin(d[a:b])); top = np.percentile(d[max(0, a - 40):a + 1], 80); j = i
    while j > a and d[j - 1] < top - 20: j -= 1
    return j * STAP, float(top - d[i])
def dicht(w, sr):
    """In hoeveel ms valt het geluid aan het eind weg (15 dB)? Een keel die dichtgaat: onder de 35. Een klinker die uitademt: boven de 60. Mensen die baa' met een hikje zeggen: 15 tot 35."""
    d = niveau(w, sr, .005, 100); top = np.percentile(d, 90); i = np.flatnonzero(d > top - 6)[-1]; j = i
    while j < len(d) and d[j] > top - 21: j += 1
    return round((j - i) * STAP * 1000)
def sis(w, sr):
    """De ruis voor de eerste klinker: hoe hard (dB onder de klinker, boven 1500 Hz), hoe breed en hoe hoog (Hz). Van Stip zelf: een s of z -1 tot -8 dB en smal (1300 tot 1800), een th of dh -14 tot -23 dB en breed (2200 tot 3400). Een f is even zacht, maar lager (5000 tot 6200, een th 6000 tot 8600)."""
    S = klinkers(w, sr); v = S[0][0] if S else 0; x = np.asarray(w[int(max(0, v - .12) * sr):int(max(0, v - .008) * sr)], np.float64)
    if len(x) < .02 * sr: return [0, 0, 0]
    d = niveau(w, sr, .01, 1500); f = np.fft.rfftfreq(len(x), 1 / sr); P = np.abs(np.fft.rfft(x * np.hanning(len(x)))) ** 2; m = (f > 1500) & (f < 11000); P, f = P[m] / P[m].sum(), f[m]; c = (P * f).sum()
    return [round(float(np.percentile(d[int(max(0, v - .12) / STAP):int(v / STAP) - 1], 80) - np.percentile(d[int(v / STAP):int(S[0][1] / STAP)], 70)), 1), round(float(np.sqrt((P * (f - c) ** 2).sum()))), round(float(c))]
def klinkers(w, sr, val=14):
    """De stukken waar een klinker klinkt: [[begin, eind], ...] in s"""
    d = niveau(w, sr, .012, 250); aan = d > np.percentile(d, 95) - val; r, i = [], 0
    while i < len(aan):
        j = i
        while j < len(aan) and aan[j]: j += 1
        if (j - i) * STAP > .04: r.append([i * STAP, j * STAP])
        i = j + 1
    return r
def tonen(w, sr, van, tot, hz=286):
    """F1 en F2 in het midden van een klinker. Een lichte, open aa: F1 hoog, en F2 bijna twee keer zo hoog. hz = hoe hoog de stem is: bij een man liggen ze lager, en dan zoek je lager."""
    import parselmouth; s = parselmouth.Sound(np.asarray(w, np.float64), sr); b = None; t = np.linspace(van + .3 * (tot - van), van + .7 * (tot - van), 11)
    for hoog in range(5000, 6800, 250) if hz > 165 else range(4000, 5600, 250):
        f = s.to_formant_burg(time_step=.005, max_number_of_formants=5, maximum_formant=hoog, window_length=.025); q = np.array([[f.get_value_at_time(n, x) for x in t] for n in (1, 2)])
        if not np.isnan(q).any() and (b is None or (v := np.var(np.log(q), 1).sum()) < b[0]): b = (np.var(np.log(q), 1).sum(), *np.median(q, 1))
    return (round(float(b[1])), round(float(b[2]))) if b else (0, 0)
def rek(w, sr, van, tot, keer, hz=286):
    """Alleen dit stukje langer of korter, trilling voor trilling; toon en klank blijven (Praat, overlap-add)."""
    import parselmouth; from parselmouth.praat import call, run
    run("random_initializeWithSeedUnsafelyButPredictably (1)"); s = parselmouth.Sound(np.asarray(w, np.float64), sr); m = call(s, "To Manipulation", .005, *((100, 650) if hz > 200 else (max(45, .5 * hz), 3.2 * hz))); d = call(m, "Extract duration tier"); e = .0005
    for t, f in ((0., 1.), (max(e, van - e), 1.), (van, keer), (tot, keer), (tot + e, 1.)): call(d, "Add point", t, f)
    call([m, d], "Replace duration tier"); return call(m, "Get resynthesis (overlap-add)").values[0]
def randen(w, sr, in_=.004, uit_=.010):
    w = np.array(w, np.float64)
    for x, n in ((slice(None), in_), (slice(None, None, -1), uit_)): n = min(len(w) // 2, max(2, int(n * sr))); w[x][:n] *= .5 - .5 * np.cos(np.linspace(0, np.pi, n))
    return w
