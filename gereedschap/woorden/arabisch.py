#!/usr/bin/env python3
"""Rekenwerk voor Arabische woorden met klinkertekens: welke letters zitten erin, welke vorm heeft elke letter, hoe zeg je het in Nederlandse letters, en zijn alle klinkertekens er?
  arabisch.py بَاب الشَّمْس            -> per woord: letters, vormen, ondertitel (en in hokjes per letter), wat er mist
  arabisch.py --precies قَلْب كَلْب     -> met de spelling die alle klanken uit elkaar houdt
Maak ondertitels nooit met de hand. Wil je een klank anders schrijven, verander dan alleen de tabel hieronder."""
import sys, unicodedata
A, I, U, AN, IN, UN, SJ, SU, DOLK = "\u064e\u0650\u064f\u064b\u064d\u064c\u0651\u0652\u0670"   # a i oe, an in oen, sjadda, soekoen, klein alifje

# ============ DE TABEL: hoe schrijf je het op in het Nederlands ============
SPELLING = {
    # medeklinkers. ح ص ض ط ظ en ع bestaan niet in het Nederlands: hier de gewone Nederlandse letter die er het dichtst bij ligt.
    # ظ is de dikke broer van ذ, met je tong tussen je tanden, en krijgt dus dezelfde letters: dh (klassiek; veel mensen zeggen nu een dikke z).
    "ب":"b", "ت":"t", "ث":"th", "ج":"dj", "ح":"h", "خ":"ch", "د":"d", "ذ":"dh", "ر":"r", "ز":"z", "س":"s", "ش":"sj", "ص":"s", "ض":"d",
    "ط":"t", "ظ":"dh", "ع":"'", "غ":"gh", "ف":"f", "ق":"q", "ك":"k", "ل":"l", "م":"m", "ن":"n", "ه":"h", "و":"w", "ي":"j",
    "hamza":"'",            # hamza in het midden of achteraan; aan het begin van een woord schrijf je niets
    # klinkers
    "a":"a", "i":"i", "oe":"oe", "aa":"aa", "ie":"ie", "lange oe":"oe",
    "i voor j":"ie",        # hadieja en niet hadija: "ij" is in het Nederlands een andere klank
    # taa marboeta (ة): zoals je het zegt als het woord los staat, en als er nog iets aan vast zit
    "ة los":"", "ة vast":"t",
    # twee keer dezelfde klank (sjadda). Wat hier niet staat wordt gewoon twee keer geschreven (bb, rr).
    "dubbel": {"th":"tth", "dj":"ddj", "ch":"ch", "dh":"ddh", "sj":"ssj", "gh":"gh", "'":"'"},
    "lidwoord":"al", "streepje":"-",   # al-qamar, asj-sjams. Het streepje komt ook tussen twee losse klanken die samen een andere letter lijken (t-h, s-j).
}
# De tweede spelling houdt alle 28 letters uit elkaar; handig voor de ontwerper, niet voor een kind.
PRECIES = dict(SPELLING, **{"ح":"H", "ص":"S", "ض":"D", "ط":"T", "ظ":"DH", "ع":"3", "lange oe":"oeoe", "dubbel":dict(SPELLING["dubbel"], DH="DDH", ch="cch", gh="ggh", **{"'":"''"})})
# ============ einde van de tabel ============

NAAM = {"ا":"alif","ب":"baa","ت":"taa","ث":"thaa","ج":"djiem","ح":"haa*","خ":"chaa","د":"daal","ذ":"dhaal","ر":"raa","ز":"zaaj","س":"sien","ش":"sjien","ص":"saad*","ض":"daad*","ط":"taa*","ظ":"dhaa*","ع":"ajn*","غ":"ghajn","ف":"faa","ق":"qaaf","ك":"kaaf","ل":"laam","م":"miem","ن":"noen","ه":"haa","و":"waaw","ي":"jaa"}
ALLE = "".join(NAAM)                                   # de 28 letters, op volgorde van het alfabet
BASIS = {"أ":"ا","إ":"ا","آ":"ا","ٱ":"ا","ؤ":"و","ئ":"ي","ى":"ي","ة":"ه"}   # op welke gewone letter lijkt dit teken (de vorm, niet de klank)
BIJZONDER = "ءأإآؤئةى"                                 # geen van de 28, maar een kind ziet ze wel
HAMZA = "ءأإؤئ"
LOS = set("ادذرزوأإآٱؤةىء")                            # geven links geen hand
TEKENS = {A, I, U, AN, IN, UN, SJ, SU, DOLK}
ZON = set("تثدذرزسشصضطظلن")
DUBBELKLANK = {"th", "dh", "gh", "sj", "dj", "ch"}
DIK = set("حصضطظع")                                    # hun hokje wordt dik getekend: dezelfde Nederlandse letter, maar dieper of zwaarder

def ontleed(w):
    """[(letter, {klinkertekens}), ...]; het verbindingsstreepje ـ telt niet mee"""
    uit = []
    w = "".join(unicodedata.normalize("NFKC", c) if "\ufb50" <= c <= "\ufdff" or "\ufe80" <= c <= "\ufefc" else c for c in w)   # kant-en-klare plaatjesletters uit een pdf, zoals de losse lam-alif
    for c in unicodedata.normalize("NFC", w):
        if c == "ـ" or c in "\u200c\u200d\u200e\u200f": continue
        if c in TEKENS:
            if not uit: raise ValueError(f"{w}: begint met een los klinkerteken")
            uit[-1][1].add(c)
        else: uit.append((c, set()))
    return uit
def is_letter(c): return c in NAAM or c in BASIS or c == "ء"
def letters(w): return [c for c, _ in ontleed(w) if is_letter(c)]                # zoals ze er staan: أ س د, ook ة ى ء
def basis(w): return [BASIS.get(c, c) for c in letters(w)]                     # teruggebracht tot de gewone 28 (losse hamza blijft ء)
def bijzonder(w): return [c for c in letters(w) if c in BIJZONDER]
def lamalif(w):
    """nummers (in letters(w)) van elke lam die met de alif erna een teken wordt: لا"""
    ls = letters(w); return [i for i in range(len(ls) - 1) if ls[i] == "ل" and ls[i+1] in "اأإآٱ"]
def vormen(w):
    d = [c for c, _ in ontleed(w)]; uit = []
    for i, c in enumerate(d):
        if not is_letter(c): continue
        voor = c != "ء" and i > 0 and is_letter(d[i-1]) and d[i-1] not in LOS
        na = c not in LOS and i < len(d) - 1 and is_letter(d[i+1]) and d[i+1] != "ء"
        uit.append((c, "midden" if voor and na else "eind" if voor else "begin" if na else "los"))
    return uit

def _voor(d):
    """Hoeveel letters kunnen er voor het lidwoord vastzitten? wa/fa, bi/ka, of allebei (wabil-bajt)"""
    uit = [0]
    if d[0][0] in "وف" and d[0][1] == {A}:
        uit.append(1)
        if len(d) > 1 and (d[1][0], d[1][1]) in (("ب", {I}), ("ك", {A})): uit.append(2)
    elif (d[0][0], d[0][1]) in (("ب", {I}), ("ك", {A})): uit.append(1)
    return uit
def _lil(d):
    """Plek van de li- (voor ligt) als die aan het begin staat, ook na wa/fa; anders None"""
    for k in (0, 1):
        if len(d) > k + 2 and d[k] == ("ل", {I}) and d[k+1][0] == "ل" and (k == 0 or d[0][0] in "وف" and d[0][1] == {A}): return k
    return None
def _lidwoord(d):
    """Begint dit woord met het lidwoord, of met wa/fa/bi/ka of li eraan vast? -> (plek van de alif, plek van de lam) of None. Bij lil- is er geen alif en zijn ze gelijk."""
    if not d: return None
    for v in _voor(d):
        if len(d) < v + 3: continue
        (a, ta), (l, tl), (n, tn) = d[v:v+3]
        if a not in "اٱ" or l != "ل" or ta - {A} or (v and ta) or not is_letter(n): continue
        if tl == {I} and n in "اٱ" and not tn and len(d) > v + 3 and SU in d[v+3][1]: return v, v + 1      # الِاسْم: al-ism
        if tl - {SU}: continue                                              # die lam heeft zelf een klinker: waalid, geen lidwoord
        if n in ZON and SJ in tn or SU in tl: return v, v + 1
    k = _lil(d)
    if k is not None and not d[k+1][1] - {SU} and (SU in d[k+1][1] or d[k+2][0] in ZON and SJ in d[k+2][1]): return k + 1, k + 1
    return None
def _plak_alif(d, i):
    """Een alif die alleen aan het begin van een zin klinkt en hier stil is, want er zit iets voor: وَاسْم (wasm), بِاسْم (bism), وَالَّذِي (walladhie)"""
    if i != 1 or d[1][0] not in "اٱ" or d[1][1] or len(d) < 4 or d[0][0] not in "وفبكل" or not d[0][1] & {A, I}: return False
    return SU in d[2][1] or d[2][0] == "ل" and SJ in d[2][1] and d[0][0] != "ل" and len(d) > 4
def _lang(d, i):
    """Is deze letter alleen de verlenging van de klinker ervoor? -> 'aa', 'ie', 'oe', 'stil' of None"""
    c, t = d[i]; v = d[i-1][1] if i else set()
    if _plak_alif(d, i): return "stil"
    if c == "ى" and t == {DOLK} and A in v: return "aa"                     # عَلَىٰ, met het kleine alifje erbij geschreven
    if c in "اى" and v & {AN} or c in "اى" and AN in t: return "stil"       # shoekran: de alif onder tanwien hoor je niet
    if t: return None
    if c in "اى" and A in v: return "aa"
    if c == "ى" and DOLK in v: return "stil"
    if c == "ي" and I in v: return "ie"
    if c == "و" and U in v: return "oe"
    if c == "ا" and i == len(d) - 1 and i > 1 and d[i-1][0] == "و": return "stil"   # kataboe: de alif na die oe is stil
    return None

def mist(w):
    """Wat klopt er niet aan de klinkertekens? Lijst van (plek vanaf 1, letter, reden). De laatste letter mag kaal zijn: zo zeg je het woord als het los staat."""
    uit = []; n = 0
    for woord in w.split():
        d = [x for x in ontleed(woord) if is_letter(x[0])]; lid = _lidwoord(d)
        for i, (c, t) in enumerate(d):
            n += 1; laatste = i == len(d) - 1; lang = _lang(d, i)
            klinkers = t & {A, I, U, AN, IN, UN, DOLK}
            if len(t & {A, I, U, AN, IN, UN}) > 1: uit.append((n, c, "twee klinkers op een letter")); continue
            if SU in t and (klinkers or SJ in t): uit.append((n, c, "soekoen en nog een teken")); continue
            if t & {AN, IN, UN} and not (laatste or i == len(d) - 2 and d[i+1][0] in "اى"): uit.append((n, c, "tanwien midden in het woord"))
            if c == "إ" and klinkers and I not in t: uit.append((n, c, "alif met hamza eronder hoort i te zijn"))
            if c == "أ" and i == 0 and I in t: uit.append((n, c, "met een i hoort de hamza onder de alif: إ"))
            if c in "ىة" and not laatste: uit.append((n, c, "kan alleen achteraan"))
            if c == "ة" and i and not (d[i-1][1] & {A, DOLK} or _lang(d, i-1) == "aa" or d[i-1][0] == "آ"): uit.append((n, c, "ervoor hoort een a"))
            if lang or c == "آ" or c == "ة": continue
            if i == 0 and c in "اٱ" and not t and len(d) > 3 and d[1][0] == "ل" and SJ in d[1][1]: continue      # الَّذِي: de a spreekt vanzelf
            if lid and (i in lid or i == lid[1] + 1 and c in "اٱ" and not t and I in d[lid[1]][1]): continue            # de letters van het lidwoord
            if c == "ى": uit.append((n, c, "ervoor hoort een a")); continue
            if c == "ا" and i and not t: uit.append((n, c, "ervoor hoort een a")); continue
            if not laatste and not klinkers and SU not in t: uit.append((n, c, "geen klinkerteken" + (" bij de sjadda" if SJ in t else "")))
    return uit

def _stukken(w, S, na_klinker=False):
    """de ondertitel in stukken: [soort, tekst, nummer van de letter]; soort m = medeklinker, k = klinker, s = streepje"""
    d = ontleed(w); lid = _lidwoord(d) if all(is_letter(c) for c, _ in d) else None; lil = _lil(d)
    stuk = []
    def zet(soort, tekst): stuk.append([soort, tekst, i])
    def med(c, dubbel=False):
        s = S["hamza"] if c in HAMZA else S[c]; zet("m", S["dubbel"].get(s, s + s) if dubbel else s)
    for i, (c, t) in enumerate(d):
        if not is_letter(c): zet("s", c); continue
        if i == 0 and c in "اٱ" and not t and not lid and len(d) > 3 and d[1][0] == "ل" and SJ in d[1][1]:          # الَّذِي: alladhie
            if not na_klinker: zet("k", S["lidwoord"][0])
            continue
        if lil is not None and not lid and i == lil + 1 and SJ in t: zet("m", S["ل"]); zet("s", S["streepje"]); t = t - {SJ}     # لِلَّيْل: lil-lajl, er is een lam weggelaten
        lang = _lang(d, i); vol = t & {A, I, U, AN, IN, UN, DOLK}
        if lid and i == lid[0] and c in "اٱ":
            if i == 0 and not na_klinker: zet("k", S["lidwoord"][0])
            continue
        if lid and i == lid[1]:
            n, tn = d[i+1]
            if I in t: zet("m", S["lidwoord"][1:]); zet("s", S["streepje"]); zet("k", S["i"]); continue
            zet("m", S[n] if n in ZON and SJ in tn and SU not in t else S["lidwoord"][1:]); zet("s", S["streepje"]); continue
        if lang == "stil": pass
        elif lang: stuk[-1][1] = S["lange oe" if lang == "oe" else lang]
        elif c == "آ":
            if i and d[i-1][1] - {SJ} and not (lid and i == lid[1] + 1): zet("m", S["hamza"])
            zet("k", S["aa"])
        elif c == "ة": zet("m", S["ة vast"] if vol else S["ة los"])
        elif c in "اٱى": pass                                                # draagt alleen de klinker
        elif c in HAMZA and (i == 0 or lid and i == lid[1] + 1): pass          # aan het begin hoor je de hamza in het Nederlands vanzelf: al-asad
        elif c == "ي" and SJ in t and not vol and i and I in d[i-1][1] and i == len(d) - 1: stuk[-1][1] = S["ie"]; continue      # koersie
        elif c == "ي" and i and I in d[i-1][1]: stuk[-1][1] = S["i voor j"]; med(c)
        elif c == "و" and SJ in t and i and U in d[i-1][1]: med(c)
        else: med(c, SJ in t and not (lid and i == lid[1] + 1 and c in ZON and SU not in d[lid[1]][1]))
        if c == "ى" and lang: continue
        for x, k in ((A, "a"), (I, "i"), (U, "oe"), (AN, "a"), (IN, "i"), (UN, "oe")):
            if x in t and not (lang == "stil" and AN in d[i-1][1]) and not (x == A and DOLK in t):
                zet("k", S[k])
                if x in (AN, IN, UN): zet("m", S["ن"])
        if DOLK in t: zet("k", S["aa"])
    stuk = [x for x in stuk if x[1]]
    for a, b in zip(stuk, stuk[1:]):
        if a[0] == b[0] == "m" and (a[1][-1] + b[1][0]).lower() in DUBBELKLANK: a[1] += S["streepje"]
    return stuk
def _woord(w, S, na_klinker): return "".join(x for _, x, _ in _stukken(w, S, na_klinker))
def hokjes(w, na_klinker=False):
    """De ondertitel van een los woord, in hokjes onder de letters: [(tekst, [nummers van de letters erboven, vanaf 0], dik), ...], van de eerste letter naar de laatste.
    na_klinker: het woord staat in een zin achter een klinker (fie l-bajti): dan zegt de Alif van het lidwoord niets, en hangt hij bij het hokje van de Laam.
    Een hokje hoort bij een letter met zijn teken. Zegt de letter erna zelf niets (hij maakt de klank lang, of het is ة), dan staat het hokje onder allebei:
    baab = baa | b, ranaa = ra | naa, kitaab = ki | taa | b. Achter elkaar is het precies latijn(w). dik = teken dit hokje met dikke letters."""
    d = ontleed(w); stuk = _stukken(w, SPELLING, na_klinker); uit = []
    if not all(is_letter(c) for c, _ in d): raise ValueError(f"{w}: hokjes zijn er voor een los woord")
    for i in range(len(d)):
        tekst = "".join(x for _, x, n in stuk if n == i)
        if tekst or not uit: uit.append((tekst, [i]))
        else: uit[-1][1].append(i)
    if len(uit) > 1 and not uit[0][0]: uit[1:2] = [(uit[1][0], uit[0][1] + uit[1][1])]; uit = uit[1:]      # de stille Alif vooraan
    return [(tekst, n, any(d[i][0] in DIK for i in n)) for tekst, n in uit]
LEESTEKEN = {"؟":"?", "،":",", "؛":";", "«":"\"", "»":"\""}
def latijn(w, S=None):
    """de ondertitel, met de spelling uit de tabel bovenaan. Leestekens voor en achter een woord blijven staan (؟ wordt ?)."""
    S = S or SPELLING; uit = []; klink = False
    for woord in w.split():
        t = [i for i, c in enumerate(woord) if is_letter(c) or is_letter(unicodedata.normalize("NFKC", c)[:1])]
        if not t: uit.append("".join(LEESTEKEN.get(c, c) for c in woord)); klink = False; continue
        e = t[-1] + 1
        while e < len(woord) and (woord[e] in TEKENS or unicodedata.combining(woord[e]) or woord[e] == "ـ"): e += 1
        voor, kern, na = woord[:t[0]], woord[t[0]:e], woord[e:]; d = ontleed(kern)
        uit.append("".join(LEESTEKEN.get(c, c) for c in voor) + _woord(kern, S, klink and not voor) + "".join(LEESTEKEN.get(c, c) for c in na))
        klink = not na and (bool(d[-1][1] & {A, I, U}) or _lang(d, len(d) - 1) in ("aa", "ie", "oe"))
    return " ".join(uit)

if __name__ == "__main__":
    a = sys.argv[1:]; S = PRECIES if "--precies" in a else SPELLING
    for w in [x for x in a if x != "--precies"]:
        vak = " ".join(f"[{t}]" + "*" * dik for t, _, dik in hokjes(w)) if all(is_letter(c) for c, _ in ontleed(w)) else "geen los woord"
        print(w, "|", " ".join(letters(w)), "|", " ".join(f"{c}:{v}" for c, v in vormen(w)), "|", latijn(w, S), "|", vak, "| mist:", "; ".join(f"{c} ({n}): {r}" for n, c, r in mist(w)) or "niets")
