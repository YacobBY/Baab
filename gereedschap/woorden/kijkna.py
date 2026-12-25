#!/usr/bin/env python3
"""Vergelijkt een woord met klinkertekens met de opgehaalde bladzijde van Wiktionary: staan precies deze klinkers er, en staat de betekenis erbij?
  kijkna.py            -> alles uit kandidaten.tsv waar iets niet klopt
  kijkna.py --streek   -> per woord wat er in de streektalen bij staat als het grof, scheldwoord of straattaal is"""
import json, re, sys, unicodedata
from arabisch import ontleed, letters, LOS, A, I, U, AN, IN, UN, SJ, SU, DOLK, is_letter
from zoekop import CACHE, HIER, kaal, pad
KLINK = {A, I, U, AN, IN, UN}
def kern(w):
    """Zo dat alleen echte verschillen overblijven: soekoen weg, de a voor een lange aa of taa marboeta weg (die spreekt vanzelf), de klinker op de laatste letter weg."""
    d = [(c.replace("ٱ", "ا"), set(t)) for c, t in ontleed(w) if is_letter(c)]; uit = []
    for i, (c, t) in enumerate(d):
        t -= {SU}
        if DOLK in t: t -= {A}
        if i + 1 < len(d) and d[i+1][0] in "اىة": t -= {A}
        if i == len(d) - 1: t -= KLINK
        elif c == "ا" and AN in d[i-1][1]: t = set()
        uit.append((c, "".join(sorted(t))))
    return tuple(uit)
def deel(tekst):
    """bladzijde -> {taal: tekst}"""
    stuk = re.split(r"(?m)^==([^=].*?)==\s*$", tekst); return {stuk[i].strip(): stuk[i+1] for i in range(1, len(stuk) - 1, 2)}
def leesbaar(s):
    s = re.sub(r"<!--.*?-->|<ref[^>]*/>|<ref.*?</ref>", "", s); s = re.sub(r"\[\[(?:[^\]|]*\|)?([^\]]*)\]\]", r"\1", s)
    for _ in range(4):
        s = re.sub(r"\{\{(?:lb|lbl|label|tlb|q|qual|qualifier|i)\|(?:ar|[a-z]{3})?\|?([^{}]*)\}\}", r"(\1)", s)
        s = re.sub(r"\{\{(?:l|m|w|ll|gloss|gl|ng|non-gloss|n-g|n-g-lite|vern|taxlink|taxfmt|def-uncertain)\|(?:en\||mul\|)?([^{}|]*)[^{}]*\}\}", r"\1", s)
        s = re.sub(r"\{\{([^{}]*)\}\}", r"<\1>", s)
    return s.replace("'''", "").replace("''", "").strip()
def werkwoord(titel, arg):
    """de vorm 'hij deed' uit de korte aanduiding van Wiktionary, zoals I/a~u"""
    m = re.match(r"(I{1,3}|IV)(?:/([aiu])~)?", arg); c = titel
    if not m: return []
    v = {"a":A, "i":I, "u":U}.get(m[2] or "a")
    if m[1] == "I":
        if len(c) == 2: return [c[0] + A + c[1] + SJ + A]
        if len(c) != 3: return []
        if c[1] == "ا": return [c[0] + A + "ا" + c[2] + A]
        if c[2] in "اى": return [c[0] + A + c[1] + A + c[2]]
        return [c[0] + A + c[1] + v + c[2] + A]
    if m[1] == "II" and len(c) == 3: return [c[0] + A + c[1] + SJ + A + c[2] + ("" if c[2] == "ى" else A)]
    return []
def ingangen(titel, sectie):
    """[(soort, [vormen met klinkers], [uitleg]), ...]"""
    uit = []; los = []
    for r in sectie.splitlines():
        for m in re.finditer(r"\{\{(ar-pr|ar-IPA)\|([^{}]*)\}\}", r): los += re.findall(r"[\u0621-\u064a\u0671][\u0621-\u0671]*", m[2])
        m = re.match(r"\s*\{\{(ar-(?!decl|conj|root|pr\||IPA|verb form|verb-form|personal|prep-auto)[a-z -]+|head\|ar[^|]*)\|?(.*)", r)
        if m:
            vs = [v for v in re.findall(r"[\u0621-\u0671]+", m[2]) if any(map(unicodedata.combining, v)) and not unicodedata.combining(v[0])]
            if m[1] == "ar-verb": vs += werkwoord(titel, m[2])
            uit.append([m[1], vs or list(los), []])
        elif re.match(r"\s*\{\{ar-(verb form|verb-form)", r): uit.append(["werkwoordsvorm", re.findall(r"[\u0621-\u0671]+", r) or list(los), []])
        elif r.startswith("#") and not re.match(r"#+[*:]", r) and uit: uit[-1][2].append(leesbaar(r.lstrip("# ")))
    heel = lambda v: v.strip("ـ") and not unicodedata.combining(v.strip("ـ")[0])      # bij وَ staan ook stukjes van een woord, die met een los klinkerteken beginnen
    return [[soort, [v for v in vs if heel(v)], u] for soort, vs, u in uit]
def pagina(w):
    p = pad(kaal(w))
    if not p.exists(): return None
    d = json.loads(p.read_text()); return None if d.get("mist") else d["tekst"]
VERWIJS = re.compile(r"<(?:plural of|infl of|alt form of|alternative form of|singulative of|female equivalent of)\|ar\|([^|<>]+)")
def oordeel(w, engels, soort="", verder=True):
    """-> (klinkers goed, betekenis goed, uitleg bij die klinkers, alle vormen op de bladzijde)"""
    t = pagina(w); 
    if t is None: return None, None, [], []
    ing = ingangen(kaal(w), deel(t).get("Arabic", "")); goed = [x for x in ing if any(kern(v) == kern(w) for v in x[1])]
    uitleg = [u for x in goed if (x[0] in ("ar-verb", "werkwoordsvorm")) == (soort == "doen") for u in x[2]]; pat = re.compile(r"(?i)\b(" + "|".join(map(re.escape, engels.split("|"))) + r")(s|es|ing)?\b")
    if verder and not any(pat.search(u) for u in uitleg):                    # "meervoud van ...": kijk bij dat woord wat het betekent
        for x in [m[1] for u in uitleg if (m := VERWIJS.search(u))]:
            if oordeel(x, engels, soort, False)[1]: uitleg.append(re.sub(r"\|.*", "", engels) + f" (via {x})"); pat = re.compile(re.escape(uitleg[-1]))
    return bool(goed), any(pat.search(u) for u in uitleg), uitleg, [v for x in ing for v in x[1]]
def kandidaten(f="kandidaten.tsv"):
    for r in (HIER / f).read_text().splitlines():
        if r.strip() and not r.startswith("#"): yield (r.split("\t") + [""] * 6)[:6]
VIES = re.compile(r"(?i)vulgar|offensive|derog|slang|pejorat|insult|euphem|penis|vagina|vulva|testic|buttock|\banus|\bass\b|\bsex|semen|genital|pubic|prostitut|homosex|gay|faggot|whore|slut|bitch|\bfuck|\bshit|excrement|faeces|feces|breast|mating|penetrat|\bpimp|idiot|stupid|alcohol|\bwine\b")
if __name__ == "__main__":
    if "--streek" in sys.argv:
        for w, bet, *_ in kandidaten():
            t = pagina(w)
            if not t: continue
            for taal, s in deel(t).items():
                if "Arabic" not in taal: continue
                for r in s.splitlines():
                    if r.startswith("#") and VIES.search(r): print(f"{w}\t{bet}\t{taal}\t{leesbaar(r)[:230]}")
        sys.exit()
    n = 0
    for w, bet, eng, soort, *_ in kandidaten():
        k, b, uitleg, vs = oordeel(w, eng, soort)
        if k and b: n += 1; continue
        print(f"{w}\t{bet}\t{'geen bladzijde' if k is None else 'klinkers anders of niet gevonden: ' + ' '.join(dict.fromkeys(vs)) if not k else 'betekenis? ' + ' / '.join(uitleg)[:220]}")
    print(n, "woorden kloppen helemaal")
