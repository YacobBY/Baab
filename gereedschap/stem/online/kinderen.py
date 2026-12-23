#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt een deel van Abjad-Kids op (Hugging Face, `Aziz-snoubra/Abjad-Kids`, MIT): kinderen die losse letters en korte woorden zeggen. Oefenstof voor het oor.
  kinderen.py <map buiten git>         zet geluid in <map>/abjad/ en schrijft <map>/abjad.jsonl
Kinderstemmen: alleen op deze computer, nooit in git, nooit naar buiten. In de bestandsnamen van de bron staan namen: die worden hier meteen een nummer, en nergens bewaard."""
import collections, hashlib, json, os, random, re, sys, time, urllib.error, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
BRON = "Aziz-snoubra/Abjad-Kids"; KOP = {"User-Agent": "word-audio-bot/1.0 python-urllib/3"}
def open_(u): return urllib.request.urlopen(urllib.request.Request(u, headers=KOP), timeout=60).read()
# map in de bron -> (ons id, zoals je het schrijft)
LETTER = {"Alif": ("alif", "ألف"), "Ba": ("baa", "باء"), "Ta": ("taa", "تاء"), "Tha": ("thaa", "ثاء"), "Jeem": ("djiem", "جيم"), "Hha": ("haa*", "حاء"), "Kha": ("chaa", "خاء"), "Dal": ("daal", "دال"),
          "zal": ("dhaal", "ذال"), "Ra": ("raa", "راء"), "Zai": ("zaaj", "زاي"), "Seen": ("sien", "سين"), "Sheen": ("sjien", "شين"), "sad": ("saad*", "صاد"), "Dad": ("daad*", "ضاد"), "Tah": ("taa*", "طاء"),
          "Zah": ("zaa*", "ظاء"), "Ayn": ("ajn*", "عين"), "Gheen": ("ghajn", "غين"), "Fa": ("faa", "فاء"), "Qaf": ("qaaf", "قاف"), "Kaf": ("kaaf", "كاف"), "Lam": ("laam", "لام"), "Meem": ("miem", "ميم"),
          "Noon": ("noen", "نون"), "Ha": ("haa", "هاء"), "Wow": ("waaw", "واو"), "Ya": ("jaa", "ياء")}
WOORD = {"Bab": ("baab", "باب"), "Beit": ("bajt", "بيت"), "Dob": ("doebb", "دب"), "Up": ("ab", "أب"), "Om": ("oemm", "أم"), "Yad": ("jad", "يد"), "Fam": ("fam", "فم"), "Maa": ("maa'", "ماء"), "Arnab": ("arnab", "أرنب"),
         "Patta": ("batta", "بطة"), "Feel": ("fiel", "فيل"), "Kalb": ("kalb", "كلب"), "Qamar": ("qamar", "قمر"), "Shams": ("sjams", "شمس"), "Thoum": ("thoem", "ثوم"), "Tamr": ("tamr", "تمر"), "Ketab": ("kitaab", "كتاب"),
         "Jamal": ("djamal", "جمل"), "Raml": ("raml", "رمل"), "Najm": ("nadjm", "نجم"), "Khobz": ("choebz", "خبز"), "Warda": ("warda", "وردة")}
ALLES = {"Alif", "Ba", "Bab"}                      # van deze alle opnames; van de andere letters twee per kind, van de woorden een
if len(sys.argv) != 2: sys.exit(__doc__)
doel = sys.argv[1]; os.makedirs(doel + "/abjad", exist_ok=True); lot = random.Random(11)
per = collections.defaultdict(lambda: collections.defaultdict(list))
for x in json.loads(open_("https://huggingface.co/api/datasets/" + BRON))["siblings"]:
    m = re.match(r"alphabet/([^/]+)/[^_]+_(.+)_[0-9a-f-]{36}(?:_\d+)?\.wav$", x["rfilename"])
    if m and (m[1] in LETTER or m[1] in WOORD): per[m[1]][" ".join(m[2].lower().split())].append(x["rfilename"])
nummer = lambda wie: "k" + hashlib.sha256(("zout7" + wie).encode()).hexdigest()[:6]
taak = []
for map_, v in sorted(per.items()):
    for wie, f in sorted(v.items()):
        f = sorted(f); lot.shuffle(f)
        for b in f if map_ in ALLES else f[:2 if map_ in LETTER else 1]: taak.append((map_, nummer(wie), b))
print(len(taak), "bestanden van", len({k for _, k, _ in taak}), "kinderen", flush=True)
def haal(q):
    i, (map_, kind, b) = q; pad = f"{doel}/abjad/{map_}_{kind}_{hashlib.sha256(b.encode()).hexdigest()[:8]}.wav"
    if not os.path.exists(pad):
        for keer in range(3):
            try:
                h = open_(f"https://huggingface.co/datasets/{BRON}/resolve/main/{urllib.parse.quote(b)}"); open(pad + ".half", "wb").write(h); os.replace(pad + ".half", pad); break
            except urllib.error.HTTPError as e: fout = e.code; time.sleep(60 if e.code == 429 else 3)
            except Exception as e: fout = type(e).__name__; time.sleep(3)
        else: print("mis", i, fout, flush=True); return None
    if i % 500 == 0: print(i, flush=True)
    soort, (id_, tekst) = ("letter", LETTER[map_]) if map_ in LETTER else ("woord", WOORD[map_])
    return {"wav": os.path.basename(pad), "soort": soort, "id": id_, "tekst": tekst, "kind": kind}
with ThreadPoolExecutor(6) as p: uit = [r for r in p.map(haal, enumerate(taak)) if r]
with open(doel + "/abjad.jsonl", "w", encoding="utf-8") as f: f.writelines(json.dumps(r, ensure_ascii=False) + "\n" for r in uit)
print("KLAAR", len(uit))
