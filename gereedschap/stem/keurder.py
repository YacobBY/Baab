#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De keurder van de Arabische uitspraak: wat horen de luisteraars, en wat is er gemeten? Voor losse letternamen, stukjes en korte woorden.
  keurder.py uit.json @lijst.txt            per regel: bestand  of  bestand<tab>id        (id: naam_baa, naam_alif, klank_alif, klank_baa, stuk_baa, stuk_ba, woord_baab, ...)
  keurder.py uit.json a.wav b.wav ...       het id komt uit de naam van het bestand (naam_baa-2.wav en naam_baa.ogg zijn allebei naam_baa)
  ... --meet                                alleen meten (geen modellen, geen torch)      --luister      alleen luisteren      --zonder ipa,mu31      deze luisteraars overslaan      --whisper      ook Whisper (traag)
Per geluid komt er een blokje regels, en alles staat ook in uit.json.
KAART=1 rekent op de videokaart (cuda of rocm), DRADEN=12 met zoveel draden op de processor; KEER=1 luistert een keer in plaats van vijf (vlug, voor een eerste schifting).
LUISTERAARS (ze schrijven klanken op, geen woorden): mu32 en mu31 = obadx/muaalem v3_2 en v3_1, ua = uabbas79/quran-phoneme-w2v-bert (alle drie geleerd op klassieke voordracht),
  mm = MostafaMaroof/w2v-bert-2.0-arabic-phoneme-asr (schooltaal), ipa = facebook/wav2vec2-xlsr-53-espeak-cv-ft (tientallen talen).
  Schrift: ' = hamza, a i u kort, aa ii uu lang (aa4 = vier tellen), AA = donkere aa, ee = aa die naar è gaat, Q = het nastootje (qalqala), H kh gh 3 th dh sh dj S D T Z.
  "goed" is hoeveel beter de goede klanken passen dan de beste van de foute (in log-kans; boven 0 = goed, onder 0 = hij hoort liever wat erachter staat). Het is het gemiddelde van vijf keer luisteren.
  "keel" (bij een naam op aa') is de keelproef: boven 0 hoort hij de keel dichtgaan (ua: boven -3). De drie van de voordracht krijgen daarvoor dezelfde opname met een heel lange aa, mm met een korte: aan het eind
  van een aa van een halve tel horen ze de hamza zelden, ook als hij er is, want zo kwam hij in hun lessen niet voor. "goed" staat bij die namen dus meestal onder 0; kijk dan naar "keel".
  Wie je waarvoor kunt geloven staat in online/LEESMIJ.md. Belangrijkst: mm hoort het verschil tussen b en p niet, ipa wel.
METEN: aa = lengte van de klinker in ms; F1 F2 en F2/F1 (licht en open: 1,9 tot 2,7; donker of o-achtig lager; è-achtig hoger); valt = in hoeveel ms het geluid aan het eind 15 dB wegvalt
  (een keel die dichtgaat: meestal onder de 35; een klinker die uitademt: boven de 60); slot/stem = hoe lang de lippen dicht zijn voor de laatste b, en hoeveel daarvan stem heeft; na = het nastootje."""
import json, math, os, re, sys
import numpy as np, soundfile as sf
HIER = os.path.dirname(os.path.abspath(__file__))
for p in (os.path.join(HIER, "extra"), os.path.join(HIER, "..", "extra")):
    if os.path.isdir(p): sys.path.insert(0, p)

# ---------------------------------------------------------------- wat het moet zijn, en waar het op kan lijken als het fout is
NAMEN = {"alif": "' a l i f", "baa": "b aa '", "taa": "t aa '", "thaa": "th aa '", "djiem": "dj ii m", "haa_dik": "H aa '", "chaa": "kh AA '", "daal": "d aa l", "dhaal": "dh aa l", "raa": "r AA '", "zaaj": "z aa y",
         "sien": "s ii n", "sjien": "sh ii n", "saad": "S AA d", "daad": "D AA d", "taa_dik": "T AA '", "dhaa_dik": "Z AA '", "ajn": "3 a y n", "ghajn": "gh A y n", "faa": "f aa '", "qaaf": "q AA f", "kaaf": "k aa f",
         "laam": "l aa m", "miem": "m ii m", "noen": "n uu n", "haa": "h aa '", "waaw": "w aa w", "jaa": "y aa '", "nabil": "n a b ii l"}
WENS = {
    "naam_alif": (["' a l i f"], ["' aa l i f", "' a l ii f", "' aa l ii f", "a l i f", "' i l i f", "' a l a f", "' a l f", "' a l i", "' a l i p", "' A l i f"]),
    "naam_baa": (["b aa '"], ["b a '", "b aa", "b a", "b AA '", "b ee '", "b ee", "b ii '", "t aa '", "b aa h", "b aa 3", "m aa '", "' aa '"]),
    "naam_nabil": (["n a b ii l"], ["n aa b ii l", "n a b i l", "n aa b i l", "n a b ii", "n a p ii l", "n ii b ii l", "' a b ii l"]),
    "klank_alif": (["aa", "' aa"], ["a", "' a", "' aa '", "aa '", "AA", "' AA", "ee", "' ee", "b aa", "h aa", "3 aa"]),
    "klank_baa": (["b", "b Q", "' a b Q"], ["b aa", "b aa '", "b i", "b u", "p", "t", "d"]),
    "stuk_baa": (["b aa"], ["b a", "b aa '", "b a '", "b AA", "b ee", "b aa h", "t aa", "m aa"]),
    "stuk_ba": (["b a"], ["b aa", "b a '", "b aa '", "b i", "b u", "t a", "m a", "b a h"]),
    "stuk_naa": (["n aa"], ["n a", "n aa '", "n a '", "n AA", "n ee", "l aa", "m aa"]), "stuk_na": (["n a"], ["n aa", "n a '", "n aa '", "n i", "l a", "m a"]),
    "stuk_raa": (["r AA", "r aa"], ["r a", "r A", "r aa '", "r AA '", "r ee", "l aa", "gh AA"]), "stuk_ra": (["r A", "r a"], ["r aa", "r AA", "r a '", "r A '", "r i", "l a", "gh A"]),
    "klank_noen": (["n", "' a n"], ["n a", "n aa", "m", "' a m", "' a", "l"]), "klank_raa": (["r", "' a r"], ["r a", "r aa", "l", "' a l", "' a", "gh", "' a gh"]),
    "woord_baab": (["b aa b Q", "b aa b"], ["b aa p", "b a b Q", "b a b", "b aa f", "b aa", "b aa '", "b aa b a", "b aa b u", "b aa b i", "b AA b Q", "b AA b", "b ee b", "b aa m", "b aa t", "b aa d Q"]),
    "woord_baabaa": (["b aa b aa"], ["b a b aa", "b aa b a", "b a b a", "b aa b aa '", "b a b a '", "b AA b AA", "b aa p aa", "b ee b aa"]),
    "woord_naar": (["n aa r"], ["n a r", "n AA r", "n aa r a", "n aa r i", "n aa r u", "n ee r", "n aa l", "n aa"]), "woord_naab": (["n aa b Q", "n aa b"], ["n aa p", "n a b Q", "n a b", "n aa b a", "n ee b", "n aa", "l aa b"]),
    "woord_ranaa": (["r A n aa", "r a n aa"], ["r aa n aa", "r a n a", "r A n a", "r a n aa '", "r A n aa '", "l a n aa", "r i n aa"]),
}
LANGE = {"aa": "a", "ii": "i", "uu": "u", "AA": "A"}
BUUR = {"b": "d m t w", "d": "dj dh t b", "t": "d th k", "th": "f s t", "dj": "sh d y", "n": "m l", "m": "n b", "r": "l gh", "s": "sh S", "sh": "s S", "l": "n r", "f": "s th", "k": "q t", "q": "k gh", "kh": "H gh", "gh": "r kh", "dh": "z d dj"}
def wens(id_):
    """wat het moet zijn, wat er mis kan zijn aan klinker, lengte en hamza (wens0), en dezelfde klank met een andere medeklinker: anders krijgt een verkeerde letter ook een plus"""
    w = wens0(id_)
    return w and (w[0], w[1] + [" ".join(k[:i] + [b] + k[i + 1:]) for k in (o.split() for o in w[0]) for i, x in enumerate(k) for b in BUUR.get(x, "").split()])
def wens0(id_):
    """(goede, foute) schrijfwijzen voor dit id; voor een letternaam die niet in de tabel staat: de goede, tegenover kort, zonder of met hamza, en licht of donker verwisseld"""
    if id_ in WENS: return WENS[id_]
    n = id_.split("_", 1)[1] if id_.startswith("naam_") else ""
    if n not in NAMEN: return None
    g = NAMEN[n].split(); fout = []
    for i, k in enumerate(g):
        if k in LANGE: fout += [g[:i] + [LANGE[k]] + g[i + 1:]] + ([g[:i] + ["AA" if k == "aa" else "aa"] + g[i + 1:], g[:i] + ["ee"] + g[i + 1:]] if k in ("aa", "AA") else [])
    if g[-1] == "'": fout.append(g[:-1])
    else: fout += [g + ["i"], g + ["u"], g[:-1]]
    return [" ".join(g)], [" ".join(f) for f in fout]

# ---------------------------------------------------------------- de luisteraars
MU = {"'": "ء", "b": "ب", "t": "ت", "th": "ث", "dj": "ج", "H": "ح", "kh": "خ", "d": "د", "dh": "ذ", "r": "ر", "z": "ز", "s": "س", "sh": "ش", "S": "ص", "D": "ض", "T": "ط", "Z": "ظ", "3": "ع", "gh": "غ", "f": "ف", "q": "ق", "k": "ك",
      "l": "ل", "m": "م", "n": "ن", "h": "ه", "w": "و", "y": "ي", "a": "\u064e", "u": "\u064f", "i": "\u0650", "Q": "\u0687"}
MU_LANG = {"aa": ("\u064e", "ا"), "AA": ("\u064e", "ا"), "ii": ("\u0650", "\u06e6"), "uu": ("\u064f", "\u06e5"), "ee": ("\u06ea", "ـ")}
MM = {"'": "<", "b": "b", "p": "p", "t": "t", "th": "^", "dj": "j", "H": "H", "kh": "x", "d": "d", "dh": "*", "r": "r", "z": "z", "s": "s", "sh": "$", "S": "S", "D": "D", "T": "T", "Z": "Z", "3": "E", "gh": "g", "f": "f", "q": "q", "k": "k",
      "l": "l", "m": "m", "n": "n", "h": "h", "w": "w", "y": "y", "a": "a", "u": "u", "i": "i", "A": "A", "aa": "aa", "AA": "AA", "ii": "ii", "uu": "uu"}
TERUG_MU = {v: k for k, v in MU.items()} | {"\u0672": "'", "\u06ba": "n", "\u06fe": "m", "\u06ea": "e", "\u06dc": "", "\u0619": "u"}
TERUG_MM = {v: k for k, v in MM.items()} | {"AH": "A", "I": "i", "II": "ii", "U": "u", "UU": "uu", "sh": "sh", "th": "th"}

def lees(b):
    a, sr = sf.read(b, dtype="float64", always_2d=True); return a.mean(1), sr
BEGIN = .2                                                                                 # hoeveel stilte er voor het geluid staat, in de versie waar de tijden uit komen
VERSIES = ((.2, -50, 1.), (.35, -45, 1.), (.5, -55, 1.), (.2, -45, .97), (.3, -50, 1.03))[:int(os.environ.get("KEER", "5"))]   # stilte eromheen (s), ruis daarin (dB), tempo: een los woordje is zo kort dat een luisteraar bij een andere rand soms iets anders hoort. Het gemiddelde telt
def zestien(a, sr, versie=VERSIES[0]):
    """16 kHz, gelijke sterkte, met een beetje stilte en heel zachte ruis eromheen: zo maakten de luisteraars op 26 bekende opnames de minste fouten; doodse stilte, of een halve tel, was slechter"""
    from scipy.signal import resample_poly
    rand, ruis, tempo = versie; g = math.gcd(sr, 16000); x = a if sr == 16000 else resample_poly(a, 16000 // g, sr // g); x = x / max(1e-6, np.abs(x).max()) * .5; vol = np.flatnonzero(np.abs(x) > .002)
    if len(vol): x = x[max(0, vol[0] - 160):vol[-1] + 480]                                  # stilte die er al omheen zat telt niet mee
    if tempo != 1: x = np.interp(np.arange(0, len(x) - 1, tempo), np.arange(len(x)), x)
    n = int(rand * 16000); x = np.concatenate([np.zeros(n), x, np.zeros(n + -(len(x) + 2 * n) % 4000)]); f = np.fft.rfft(np.random.default_rng(1).standard_normal(len(x))); f /= np.sqrt(np.maximum(1, np.arange(len(f)))); r = np.fft.irfft(f, len(x))
    return (x + r / np.sqrt((r ** 2).mean()) * .1 * 10 ** (ruis / 20)).astype(np.float32)
def eerste(a, sr):
    """waar het geluid in het bestand begint (s): de tijden van de luisteraars tellen vanaf daar"""
    v = np.flatnonzero(np.abs(a) > .004 * np.abs(a).max()); return v[0] / sr if len(v) else 0.
def klinker_op(a, sr, lang):
    """hetzelfde geluid, maar de langste klinker duurt `lang` seconden (Praat, toonhoogte blijft). Voor de keelproef: hoort een luisteraar de keel dichtgaan, los van hoe lang de klinker is?"""
    import parselmouth; from parselmouth.praat import call
    r, _ = klinkers(a / np.abs(a).max(), sr)
    if not r: return a
    v, t = max(r, key=lambda x: x[1] - x[0]); b, e = v + .05, t - .07
    if e - b < .03: return a
    k = max(.12, (lang - (t - v) + (e - b)) / (e - b)); m = call(parselmouth.Sound(a, sr), "To Manipulation", .01, 75, 500); d = call(m, "Extract duration tier")
    for x, y in ((b - .001, 1.), (b, k), (e, k), (e + .001, 1.)): call(d, "Add point", x, y)
    call([m, d], "Replace duration tier"); return call(m, "Get resynthesis (overlap-add)").values[0]
def map_van(hub):
    """waar het model staat: liefst wat er al is, anders ophalen"""
    import glob; from huggingface_hub import constants, snapshot_download
    m = [os.path.dirname(p) for p in glob.glob(f"{constants.HF_HUB_CACHE}/models--{hub.replace('/', '--')}/snapshots/*/vocab.json") if glob.glob(os.path.dirname(p) + "/*model*.*")]
    return m[0] if m else snapshot_download(hub, allow_patterns=["*.json", "*.safetensors", "pytorch_model.bin"], ignore_patterns=["*/*"])
class Luisteraar:
    """een model met CTC: per tijdstap de kans op elke klank"""
    def __init__(s, naam, hub, soort):
        import torch
        s.naam, s.soort, s.torch = naam, soort, torch; m = map_van(hub); from transformers import AutoFeatureExtractor, SeamlessM4TFeatureExtractor
        v = json.load(open(m + "/vocab.json", encoding="utf-8")); s.nr = v.get("phonemes", v); s.teken = {i: t for t, i in s.nr.items()}; s.kop = None
        if soort == "ipa":
            from transformers import Wav2Vec2ForCTC
            s.f = AutoFeatureExtractor.from_pretrained(m); s.m = Wav2Vec2ForCTC.from_pretrained(m).eval()
        elif soort == "mu":                                                                # muaalem: een gewone w2v-bert met elf koppen; klanken in de ene, eigenschappen (donker, nastootje) in de andere
            from transformers import Wav2Vec2BertConfig, Wav2Vec2BertModel; from safetensors.torch import load_file
            c = json.load(open(m + "/config.json")); w = load_file(m + "/model.safetensors"); s.m = Wav2Vec2BertModel(Wav2Vec2BertConfig(**{k: x for k, x in c.items() if k not in ("model_type", "architectures", "torch_dtype", "dtype")})).eval()
            mist = s.m.load_state_dict({k[len("wav2vec2_bert."):]: x.float() for k, x in w.items() if k.startswith("wav2vec2_bert.")}, strict=False); assert not [k for k in mist.missing_keys if "masked_spec" not in k], mist
            s.kop = {k.split(".")[1]: (w[k].float(), w[k.replace("weight", "bias")].float()) for k in w if k.startswith("level_to_lm_head.") and k.endswith("weight")}; s.eig = v
            s.f = SeamlessM4TFeatureExtractor(feature_size=80, num_mel_bins=80, padding_value=1, sampling_rate=16000, stride=2)
        else:
            from transformers import Wav2Vec2BertForCTC
            s.m = Wav2Vec2BertForCTC.from_pretrained(m, torch_dtype=torch.float32).eval(); s.f = AutoFeatureExtractor.from_pretrained(m) if soort == "mm" else SeamlessM4TFeatureExtractor(feature_size=80, num_mel_bins=80, padding_value=1, sampling_rate=16000, stride=2)
        s.leeg = s.nr.get("[PAD]", s.nr.get("<pad>", 0)); s.op = "cuda" if os.environ.get("KAART") and torch.cuda.is_available() else "cpu"; s.m.to(s.op)
        if s.kop: s.kop = {k: (w.to(s.op), b.to(s.op)) for k, (w, b) in s.kop.items()}
    def kans(s, a):
        t = s.torch; naar = lambda k: t.log_softmax(k.float(), -1).cpu()
        with t.no_grad():
            if s.soort == "ipa": return naar(s.m(**s.f(a, sampling_rate=16000, return_tensors="pt").to(s.op)).logits[0]), None
            if s.soort == "ua":                                                            # dit model wil dat lege banden niet opgeblazen worden: de spreiding heeft een bodem
                f = t.from_numpy(np.asarray(s.f._extract_fbank_features(a), np.float32)); v = f.var(0, keepdim=True, unbiased=True); v = v.clamp(min=float(v.median())); f = (f - f.mean(0, keepdim=True)) / t.sqrt(v + 1e-7)
                f = f[:len(f) // 2 * 2].reshape(1, -1, 160).to(s.op); return naar(s.m(input_features=f, attention_mask=t.ones(f.shape[:2], dtype=t.long, device=s.op)).logits[0]), None
            q = s.f(a, sampling_rate=16000, return_tensors="pt").to(s.op)
            if s.kop is None: return naar(s.m(**q).logits[0]), None
            h = s.m(**q)[0][0]; k = {n: naar(h @ w.T + b) for n, (w, b) in s.kop.items()}; return k["phonemes"], k
    def schrijf(s, k, duur):
        """[[klank, tijdstip in het geluid, zekerheid], ...] zoals hij het opschrijft"""
        r, vorige, stap = [], None, duur / len(k)
        for i, (p, n) in enumerate(zip(*[x.tolist() for x in k.max(-1)])):
            if n != vorige and n != s.leeg and s.teken.get(n) not in (None, "|", "[UNK]", "<s>", "</s>", "<unk>", "sil"): r.append([s.teken[n], round((i + .5) * stap - BEGIN - .01, 2), round(math.exp(p), 2)])
            vorige = n
        return r
    def leesbaar(s, r):
        """in ons schrift; bij de drie van de voordracht worden losse verlengtekens opgeteld: aa4 is vier tellen"""
        if s.soort in ("mu", "ua"):
            uit = []
            for t, _, _ in r:
                if t in "ا\u06e6\u06e5ـ" and uit:
                    b = {"ا": "a", "\u06e6": "i", "\u06e5": "u", "ـ": "e"}[t]; m = re.fullmatch(b + b + r"(\d+)", uit[-1])
                    if m: uit[-1] = f"{b}{b}{int(m[1]) + 1}"; continue
                    if uit[-1] == b: uit[-1] = f"{b}{b}1"; continue
                    uit.append(f"{b}{b}1"); continue
                uit.append(TERUG_MU.get(t, t))
            return " ".join(u for u in uit if u)
        if s.soort == "mm": return " ".join(TERUG_MM.get(t, t) for t, _, _ in r)
        return " ".join(t for t, _, _ in r)
    def rijen(s, klanken):
        """ons schrift -> een of meer rijen nummers (een lange klinker mag 2, 4 of 6 tellen zijn); None als dit model een klank niet kent"""
        uit = [([], "")]
        for k in klanken.split():
            if s.soort in ("mu", "ua"):
                if k == "p": return None
                if k == "A": k = "a"
                if k in MU_LANG: b, l = MU_LANG[k]; uit = [(r + [s.nr[b]] + [s.nr[l]] * n, t + str(n)) for r, t in uit for n in (2, 4, 6)]
                else: uit = [(r + [s.nr[MU[k]]], t) for r, t in uit]
            else:
                if k == "Q": continue
                if k not in MM or MM[k] not in s.nr: return None
                uit = [(r + [s.nr[MM[k]]], t) for r, t in uit]
        return uit
    def past(s, k, klanken):
        t = s.torch; b = (-1e9, "")
        for r, tel in s.rijen(klanken) or []:
            v = -float(t.nn.functional.ctc_loss(k[:, None], t.tensor([r]), t.tensor([len(k)]), t.tensor([len(r)]), blank=s.leeg, reduction="sum", zero_infinity=False))
            if math.isfinite(v) and v > b[0]: b = (v, tel)
        return b
HUB = {"mu32": ("obadx/muaalem-model-v3_2", "mu"), "mu31": ("obadx/muaalem-model-v3_1", "mu"), "ua": ("uabbas79/quran-phoneme-w2v-bert", "ua"), "mm": ("MostafaMaroof/w2v-bert-2.0-arabic-phoneme-asr", "mm"), "ipa": ("facebook/wav2vec2-xlsr-53-espeak-cv-ft", "ipa")}

def luister(L, a, sr, id_):
    x = zestien(a, sr); K = [L.kans(x)] + [L.kans(zestien(a, sr, v)) for v in VERSIES[1:]]; k, eig = K[0]; r = L.schrijf(k, len(x) / 16000); r = [[t, round(s + eerste(a, sr), 2), p] for t, s, p in r]; w = wens(id_) if L.soort != "ipa" else None
    from collections import Counter
    d = {"schrijft": L.leesbaar(r), "tijd": r, "ook": [f"{n}x {t}" for t, n in Counter(L.leesbaar(L.schrijf(q, 1.)) for q, _ in K).most_common()]}
    if L.soort == "ipa":                                                                   # alleen: hoort hij een p of een b op het eind, en hoe zeker
        i = [n for n, t in L.teken.items() if t == "p"][0]; j = [n for n, t in L.teken.items() if t == "b"][0]; d["p_laatste_helft"] = round(float(np.mean([float(q[len(q) // 2:, i].exp().max()) for q, _ in K])), 2); d["b_laatste_helft"] = round(float(np.mean([float(q[len(q) // 2:, j].exp().max()) for q, _ in K])), 2)
    if eig is not None:
        niet = {n: L.eig[n]["[PAD]"] for n in eig}; naam = {"tafkheem_or_taqeeq": {1: "donker", 2: "licht", 3: "halfdonker"}, "qalqla": {1: "nastootje", 2: "-"}, "hams_or_jahr": {1: "adem", 2: "stem"}}
        for n, q in naam.items():
            v, uit = None, []
            for p, i in zip(*[x.tolist() for x in eig[n].max(-1)]):
                if i != v and i != niet[n]: uit.append(q[i])
                v = i
            d[n] = uit
    if w:
        zelfde = [L.rijen(o) for o in w[0]]; gem = lambda o: (lambda z: (float(np.mean([v for v, _ in z])), z[0][1]))([L.past(q, o) for q, _ in K]); g = {o: gem(o) for o in w[0]}; f = {o: gem(o) for o in w[1] if L.rijen(o) not in zelfde}; beste = max(g, key=lambda o: g[o][0]); fout = max(f, key=lambda o: f[o][0])
        if g[beste][0] > -1e8: d["goed"] = round(g[beste][0] - f[fout][0], 1); d["past"] = beste + (f" ({g[beste][1]} tellen)" if g[beste][1] else ""); d["liever"] = fout; d["alles"] = {o: round(v[0], 1) for o, v in {**g, **f}.items() if v[0] > -1e8}
        o = w[0][0]
        if o.endswith("aa '") or o.endswith("AA '"):                                         # de keelproef: elke luisteraar kent de hamza aan het eind maar bij een soort klinker, de voordracht bij een heel lange en de schooltaal bij een korte
            y = klinker_op(a, sr, .23 if L.soort == "mm" else 1.25); q = [L.kans(zestien(y, sr, v))[0] for v in VERSIES[:3]]; d["keel"] = round(float(np.mean([L.past(z, o)[0] - L.past(z, o[:-2])[0] for z in q])), 1)
    return d

# ---------------------------------------------------------------- meten
def db(x): return 10 * np.log10(np.maximum(x, 1e-12))
def kracht(a, sr, laag=None, hoog=None, venster=.010, stap=.001):
    """hoe hard (dB), elke ms; met laag en hoog alleen die band"""
    from scipy.signal import butter, sosfiltfilt
    if laag or hoog:
        soort, fr = ("bandpass", [laag, min(hoog, sr * .49)]) if laag and hoog else ("highpass", laag) if laag else ("lowpass", hoog); a = sosfiltfilt(butter(4, fr, soort, fs=sr, output="sos"), a)
    w = np.hanning(max(4, int(venster * sr))); w /= w.sum(); e = np.convolve(a ** 2, w, "same"); return db(e[(np.arange(0, len(a) / sr, stap) * sr).astype(int)])
def stem(a, sr, stap=.005, venster=.025, laag=70, hoog=500):
    """hoe regelmatig trilt het (0 tot 1), elke 5 ms, alleen in de lage tonen: zo hoor je ook stem achter dichte lippen; en de toonhoogte"""
    from scipy.signal import butter, sosfiltfilt, resample_poly
    g = math.gcd(sr, 8000); x = resample_poly(a, 8000 // g, sr // g); x = sosfiltfilt(butter(3, 700, "low", fs=8000, output="sos"), x); n = int(venster * 8000); uit, f0 = [], []; m = np.abs(x).max() + 1e-9
    for t in np.arange(0, len(a) / sr, stap):
        i = int(t * 8000); s = x[max(0, i - n // 2):i + n // 2]
        if len(s) < n // 2 or np.abs(s).max() < m * .004: uit.append(0.); f0.append(0.); continue
        s = s - s.mean(); lo, hi = int(8000 / hoog), min(int(8000 / laag), len(s) - 10); r = [float(np.dot(s[:-d], s[d:]) / (np.sqrt(np.dot(s[:-d], s[:-d]) * np.dot(s[d:], s[d:])) + 1e-12)) for d in range(lo, hi)]
        if not r: uit.append(0.); f0.append(0.); continue
        b = max(r); j = next(i for i, v in enumerate(r) if v >= .92 * b) if b > 0 else 0; k = max(range(j, min(j + 6, len(r))), key=lambda q: r[q]); uit.append(max(0., b)); f0.append(8000 / (lo + k))
    return np.array(uit), np.array(f0)
def klinkers(a, sr):
    """de stukken waar een klinker klinkt: de middenband (300 tot 4000 Hz) hoogstens 18 dB onder zijn top"""
    m = kracht(a, sr, 300, 4000, .016); top = m.max(); aan = m > top - 18; r = []; i = 0
    while i < len(aan):
        if aan[i]:
            j = i
            while j < len(aan) and (aan[j] or aan[j:j + 12].any()): j += 1
            if j - i > 35: r.append([i / 1000, j / 1000])
            i = j
        else: i += 1
    return r, m
def tonen(a, sr, van, tot, f0):
    """F1 F2 F3 in het midden van de klinker (25 tot 75 %), en F2 aan het begin en het eind; het plafond is dat waarbij F1 en F2 het rustigst liggen (Escudero e.a.)"""
    import parselmouth
    s = parselmouth.Sound(a, sr); beste = None; t = np.linspace(van + .25 * (tot - van), van + .75 * (tot - van), 15)
    for pl in np.arange(4500, 6600, 250) if f0 > 165 else np.arange(4000, 6100, 250):
        f = s.to_formant_burg(time_step=.005, max_number_of_formants=5, maximum_formant=float(pl), window_length=.025, pre_emphasis_from=50); q = np.array([[f.get_value_at_time(n, x) for x in t] for n in (1, 2, 3)])
        if np.isnan(q[:2]).mean() > .3: continue
        v = np.nanvar(np.log(q[0])) + np.nanvar(np.log(q[1]))
        if beste is None or v < beste[0]: beste = (v, pl, np.nanmedian(q, 1), [np.nanmedian([f.get_value_at_time(2, x) for x in np.linspace(van + b * (tot - van), van + e * (tot - van), 5)]) for b, e in ((.1, .25), (.75, .9))])
    return beste
def meet(a, sr, id_=""):
    a = a / max(1e-9, np.abs(a).max()); a = np.concatenate([np.zeros(int(.1 * sr)), a, np.zeros(int(.1 * sr))]); d = {}; r, midden = klinkers(a, sr); vol = kracht(a, sr, 60, None, .006); laag = kracht(a, sr, 70, 350, .020); st, f0 = stem(a, sr)
    luid = np.sort(vol)[-max(1, len(vol) // 5):].mean(); ruis = np.percentile(vol[100:-100], 3) if len(vol) > 260 else -99; d["ruis"] = round(float(luid - max(ruis, -99))); vo = f0[(st > .8)]; toon = float(np.median(vo)) if len(vo) else 0; d["toon"] = round(toon)
    if not r: return d
    v = max(r, key=lambda x: x[1] - x[0])                                                   # de langste klinker
    d["duur"] = round((max(np.flatnonzero(vol > luid - 35)) - min(np.flatnonzero(vol > luid - 35))) / 1000, 2); d["klinkers"] = [[round(x - .1, 3), round(y - .1, 3)] for x, y in r]; d["aa"] = round((v[1] - v[0]) * 1000)
    t = tonen(a, sr, *v, toon)
    if t: d.update(F1=round(float(t[2][0])), F2=round(float(t[2][1])), F3=round(float(t[2][2])), F2_begin=round(float(t[3][0])), F2_eind=round(float(t[3][1])), F2_F1=round(float(t[2][1] / t[2][0]), 2))
    # hoe eindigt het laatste geluid? de val van 15 dB na het laatste moment dat het nog luid was
    e = kracht(a, sr, 100, None, .005); l = r[-1]; k = np.median(e[int(l[0] * 1000):int(l[1] * 1000)]); i = max(np.flatnonzero(e > k - 6)) if (e > k - 6).any() else 0; j = i
    while j < len(e) and e[j] > k - 21: j += 1
    d["valt"] = int(j - i); m = np.flatnonzero(e > k - 35); d["staart"] = int(max(m) - i)      # staart: tot 35 dB eronder
    q = [x for x in range(len(f0)) if v[1] - .06 <= x * .005 <= v[1] and f0[x]]
    if q: d["kraak"] = round(1 - float(np.median(st[q])), 2)                                # in de laatste 60 ms: 0 = glad, hoger = kraakt (de keel knijpt)
    # de laatste medeklinker achter dichte lippen: van het eind van de klinker tot de lippen openspringen
    if id_ in ("woord_baab", "woord_naab") or id_.endswith("ab"):
        eind = int(v[1] * 1000); m1 = midden[int(v[0] * 1000):eind].max(); L = np.median(laag[int(v[0] * 1000):eind]); los = None
        for x in range(eind + 25, len(midden) - 5):                                         # het openspringen: de middenband springt 6 dB omhoog binnen 10 ms, en komt boven -45 dB
            if midden[x + 4] - midden[x - 6] > 6 and midden[x:x + 20].max() > m1 - 45: los = x; break
        zacht = np.flatnonzero(laag[eind:] < L - 30); eindslot = los if los else (int(zacht[0]) + eind if len(zacht) else len(laag)); d["slot"] = int(eindslot - eind); trilt = [(st[x] > .55 and laag[min(len(laag) - 1, x * 5)] > L - 26) for x in range(eind // 5, max(eind // 5 + 1, eindslot // 5)) if x < len(st)]
        n = 0
        while n < len(trilt) and any(trilt[n:n + 2]): n += 1
        d["stem_ms"] = n * 5; d["stem_deel"] = round(float(np.mean(trilt)), 2) if trilt else 0.; d["stem_dB"] = round(float(np.median(laag[eind:eindslot]) - L)) if eindslot > eind else None
        if los: na = np.flatnonzero(vol[los:] > luid - 35); x = los + (int(na.max()) if len(na) else 0); d["na"] = int(x - los); d["na_dB"] = round(float(midden[los:x + 1].max() - m1)); z = st[los // 5:max(los // 5 + 1, x // 5)]; d["na_stem"] = round(float(np.mean(z > .55)), 2) if len(z) else 0.
    return d

def id_van(b):
    n = re.sub(r"\.\w+$", "", os.path.basename(b)); m = re.match(r"(naam|klank|stuk|woord)_([a-z]+(?:_dik|_ajn|_hamza)?)", n); return m[0] if m else ""
if __name__ == "__main__":
    arg, vlag, weg = [], [x for x in sys.argv[1:] if x.startswith("--")], []
    for i, x in enumerate(sys.argv[1:]):
        if x.startswith("--"): continue
        if sys.argv[i] == "--zonder": weg = x.split(","); continue
        arg.append(x)
    if len(arg) < 2: sys.exit(__doc__)
    uit, rij = arg[0], arg[1:]
    if rij[0].startswith("@"): rij = [r.rstrip("\n") for r in open(rij[0][1:], encoding="utf-8") if r.strip()]
    rij = [(r.split("\t")[0], (r.split("\t") + [""])[1] or id_van(r.split("\t")[0])) for r in rij]; klaar = [{"bestand": b, "id": i} for b, i in rij]; geluid = [lees(b) for b, _ in rij]
    if "--luister" not in vlag:
        for d, (a, sr) in zip(klaar, geluid): d["meet"] = meet(a, sr, d["id"])
    if "--meet" not in vlag:
        import torch; torch.set_num_threads(int(os.environ.get("DRADEN", "12")))
        for n, (hub, soort) in HUB.items():
            if n in weg: continue
            try: L = Luisteraar(n, hub, soort)
            except Exception as e: print("overgeslagen:", n, type(e).__name__, str(e)[:200], file=sys.stderr); continue
            for d, (a, sr) in zip(klaar, geluid): d[n] = luister(L, a, sr, d["id"])
            del L; print("klaar:", n, file=sys.stderr, flush=True)
        if "--whisper" in vlag:
            from faster_whisper import WhisperModel; import glob
            w = WhisperModel(os.environ.get("MODEL") or glob.glob(os.path.expanduser("~/.cache/huggingface/hub/models--Systran--faster-whisper-large-v3/snapshots/*"))[0], device="cpu", compute_type="int8", cpu_threads=int(os.environ.get("DRADEN", "12")))
            for d, (a, sr) in zip(klaar, geluid): d["whisper"] = {t: " ".join(s.text.strip() for s in w.transcribe(zestien(a, sr), language=t, beam_size=5, condition_on_previous_text=False)[0]) for t in ("ar", "nl")}
    json.dump(klaar, open(uit, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    for d in klaar:
        print(f"\n{d['id'] or '?':12s} {d['bestand']}")
        for n in HUB:
            if n in d: x = d[n]; print(f"  {n:5s} {x['schrijft']:34s}" + (f" goed {x['goed']:+6.1f}  ({x['past']} | {x['liever']})" if "goed" in x else "") + (f"  keel {x['keel']:+.1f}" if "keel" in x else "") + (f"   {'/'.join(x['tafkheem_or_taqeeq'])}  {'/'.join(x['qalqla'])}" if "qalqla" in x else "") + (f"  p {x['p_laatste_helft']} b {x['b_laatste_helft']}" if n == "ipa" and d["id"].endswith("ab") else ""))
        if "whisper" in d: print("  whisper", d["whisper"])
        if "meet" in d: print("  meet ", "  ".join(f"{k} {v}" for k, v in d["meet"].items() if k != "klinkers"))
