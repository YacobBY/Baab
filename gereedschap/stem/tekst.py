# SPDX-License-Identifier: GPL-3.0-or-later
"""Tekst: wat hetzelfde klinkt, wat anders verstaan is, en hoe het model een zin te lezen krijgt. Alleen de standaardbibliotheek. Uit Leesspel (gereedschap/stemmen/tekst.py).
    spreek("Hij heet Alif.")  ->  "Hij heet Allif."        fouten("Hij heet Alif.", "Hij heet Aliv.")  ->  0        lettergrepen("Van boven naar beneden.")  ->  7"""
import os, re, json, difflib, hashlib
HIER = os.path.dirname(os.path.abspath(__file__)); WORTEL = os.path.abspath(HIER + "/../..")
WERK = os.path.abspath(os.environ.get("STEM_WERK", WORTEL + "/tmp/stem-werk"))
STIP = json.load(open(HIER + "/stip.json"))

_GETAL = "nul een twee drie vier vijf zes zeven acht negen tien elf twaalf".split()
def norm(t):
    """Kleine letters, geen leestekens, getallen als woord, een spelling voor wat hetzelfde klinkt."""
    t = t.lower().replace("’", "'").replace("…", " ").replace("é", "e").replace("ë", "e").replace("è", "e")
    t = re.sub(r"\b(\d+)\b", lambda m: _GETAL[int(m[1])] if int(m[1]) <= 12 else m[1], t)
    t = re.sub(r"\s+", " ", re.sub(r"[^\w\s]", " ", t)).strip()
    for vormen in STIP["gelijk"]: t = re.sub(r"\b(%s)\b" % "|".join(sorted(map(re.escape, vormen), key=len, reverse=True)), vormen[0], t)
    return t
def klank(t):
    """Grof hoe het klinkt: de eind-d is een t, ij = ei, au = ou, een dubbele medeklinker telt een keer."""
    t = re.sub(r"d\b|dt\b", "t", t); t = re.sub(r"b\b", "p", t).replace(" ", "")
    for a, b in (("ij", "ei"), ("auw", "ou"), ("ouw", "ou"), ("au", "ou"), ("ph", "f"), ("ck", "k"), ("cc", "k"), ("y", "ie"), ("x", "ks")): t = t.replace(a, b)
    return re.sub(r"([^aeou])\1", r"\1", re.sub(r"c(?!h)", "k", t))
def verschil(doel, gehoord):
    """Woorden die anders verstaan zijn: [(bedoeld, gehoord), ...]. Los of aan elkaar geschreven telt niet ("op zee", "opzee")."""
    a, b = norm(doel).split(), norm(gehoord).split(); uit = []
    if "".join(a) == "".join(b): return []
    for wat, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if wat != "equal": uit.append((" ".join(a[i:j]), " ".join(b[k:m])))
    def zelfde(x, y):
        k, l = klank(x), klank(y)
        if len(x.split()) != len(y.split()): k, l = [re.sub(r"([aeou])\1", r"\1", v) for v in (k, l)]
        return k == l
    return [(x, y) for x, y in uit if not zelfde(x, y)]
def fouten(doel, gehoord): return sum(max(len(x.split()), len(y.split())) for x, y in verschil(doel, gehoord))
def spreek(tekst):
    """De tekst zoals het model hem krijgt (de tekst in beeld verandert niet)."""
    tekst = STIP["zin"].get(tekst, tekst)
    for w, z in STIP["spreek"].items(): tekst = re.sub(rf"\b{w}\b", z, tekst)
    return tekst.replace("…", "...")
def lettergrepen(tekst): return sum(max(1, len(re.findall(r"aai|ooi|oei|eeu|ieu|aa|ee|oo|uu|ie|oe|eu|ui|ei|ij|ou|au|[aeiouyéèëïöü]", w))) for w in norm(tekst).split())
def kenmerk(*delen): return hashlib.sha256("\0".join(map(str, delen)).encode()).hexdigest()[:16]
