"""Proef: spreekt ons stemprogramma goed Arabisch? Letternamen, letters met een a-klank, losse woorden en een paar zinnen, door drie ontworpen stemmen; Whisper schrijft op wat het hoort."""
import os, sys, json, re, glob, difflib, numpy as np
B = __import__("os").environ.get("LEESSPEL", "../leesspel"); sys.path.insert(0, B + "/gereedschap/stemmen")
# STEMMEN_WERK = de werkmap van het stemprogramma, zie gereedschap/stemmen/LEESMIJ.md van Leesspel
import stem as S, soundfile as sf, torch
UIT = os.environ.get("PROEF", ".") + "/stem"
LETTERS = "أَلِف بَاء تَاء ثَاء جِيم حَاء خَاء دَال ذَال رَاء زَاي سِين شِين صَاد ضَاد طَاء ظَاء عَيْن غَيْن فَاء قَاف كَاف لَام مِيم نُون هَاء وَاو يَاء".split()
WOORDEN = "بَاب دَار دُبّ بَيْت كِتَاب سَمَك قَمَر شَمْس حَمَل جَمَل خَرُوف كَلْب قَلْب تَمْر نَمِر ثَمَر نُور وَرْد فِيل مَوْز بَطَّة قِطَّة أَسَد حُوت بَحْر خُبْز مِفْتَاح نَار تِين بِنْت".split()
ZINNEN = ["أَهْلًا وَسَهْلًا!", "أَيْنَ الْبَاب؟", "هٰذَا خَرُوفٌ صَغِير.", "بَاء، أَلِف، بَاء. بَاب."]
STEMMEN = {"juf": "A warm, friendly young woman, native Arabic speaker, clear Modern Standard Arabic, slow and very clear articulation, speaking to a small child",
           "man": "A gentle, cheerful older man, native Arabic speaker, clear Modern Standard Arabic, calm and slow, storyteller for children",
           "kind": "A lively, playful cartoon animal with a light voice, native Arabic speaker, clear Modern Standard Arabic, cheerful and slow"}
kaal = lambda t: re.sub(r"[^\u0621-\u063a\u0641-\u064a ]", "", re.sub(r"[\u064b-\u0652\u0670]", "", t)).replace("أ", "ا").replace("إ", "ا").replace("آ", "ا").replace("ى", "ي").replace("ة", "ه").replace("ء", "").strip()
sp = S.Spreker(); S._cuda_bibliotheken()
from faster_whisper import WhisperModel
w = WhisperModel(glob.glob(S.WERK + "/hf/hub/models--Systran--faster-whisper-large-v3/snapshots/*")[0], device="cuda", compute_type="int8_float16")
uit = []
def keur(naam, soort, i, tekst, g):
    a, _, _ = S.knip(g); a = S.volume(a); p = f"{UIT}/{naam}_{soort}{i:02d}.wav"; sf.write(p, a, S.SR)
    seg, _ = w.transcribe(S.naar16(np.asarray(a, np.float32)), language="ar", beam_size=5, condition_on_previous_text=False); h = " ".join(x.text.strip() for x in seg)
    r = {"stem": naam, "soort": soort, "tekst": tekst, "gehoord": h, "goed": kaal(h) == kaal(tekst), "lijkt": round(difflib.SequenceMatcher(None, kaal(h), kaal(tekst)).ratio(), 2), "s": round(len(a) / S.SR, 2), "pad": p}
    uit.append(r); return r
for naam, stijl in STEMMEN.items():
    # eerst een anker: een rustige zin; daarmee klinkt alles daarna als dezelfde stem
    anker_t = "مَرْحَبًا! أَنَا هُنَا. هَيَّا نَقْرَأُ الْحُرُوفَ مَعًا."
    beste = None
    for z in range(3):
        g = np.asarray(sp.ontwerp(stijl, anker_t, 11 + z)); r = keur(naam, "anker", z, anker_t, g)
        if beste is None or r["lijkt"] > beste["lijkt"]: beste = r
    for soort, rij in (("letter", LETTERS), ("woord", WOORDEN), ("zin", ZINNEN)):
        for i, t in enumerate(rij):
            goed = None
            for z in range(3):
                g = np.asarray(sp.zeg(t + ("" if t[-1] in "!؟." else "."), beste["pad"], anker_t, 100 + z)); r = keur(naam, soort, i, t, g)
                if r["goed"]: break
    json.dump(uit, open(UIT + "/uit.json", "w"), ensure_ascii=False, indent=1)
    for soort in ("letter", "woord", "zin"):
        rij = {}
        for r in uit:
            if r["stem"] == naam and r["soort"] == soort: rij.setdefault(r["tekst"], []).append(r)
        print(naam, soort, sum(any(r["goed"] for r in v) for v in rij.values()), "van", len(rij), "door Whisper letterlijk verstaan; niet:", [(k, v[-1]["gehoord"]) for k, v in rij.items() if not any(r["goed"] for r in v)], flush=True)
print("KLAAR")
