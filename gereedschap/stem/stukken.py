# SPDX-License-Identifier: GPL-3.0-or-later
"""Een zin met een plek voor de Arabische stem: "Hij heet {Baa}." De Nederlandse stem zegt daar alleen "Hij heet" van (net als spel/kern/zinnen.gd hem in stukken verdeelt).
    Z = Zin("Dan komt {Alif}. Schrijf jij hem?");  Z.nl -> ["Dan komt", "Schrijf jij hem?"];  Z.rust -> [(0.02, 0.08), (0.34, 0.07)]      hoeveel stilte er voor en na elk stukje hoort
    Z.draag(0) -> "Dan komt... Alif. Schrijf jij hem?"      dit zegt de stem;      Z.knip(geluid, sr, lijn, 0) -> [geluid, geluid], of None als er iets van de naam aan vastzit
Los ingesproken klinkt "Hij heet" alsof de zin uit is, en "is thuis." alsof hij net begint. Daarom zegt de stem de hele zin, met de naam erin; die knippen we eruit. Met een korte rust om de naam:
zegt iemand "heet Baa" aan een stuk door, dan hoort de t al bij de b, en dan blijft er na het knippen "hee" over. Hoe de naam in deze zin klinkt maakt niet uit: die hoort niemand. (maak.py geeft hem in het Arabisch te lezen, net als Baba en Nabil.)
De rust na een punt ("{Baab}. Dat is een deur.") zit in de opname van het stukje erna, en die voor een letter in het stukje ervoor. Het spel speelt de opnames zonder rust ertussen."""
import re, numpy as np
PLEK = re.compile(r"\{([^{}|]*)(?:\|([^{}]*))?\}")
RUST = {"punt": .36, "komma": .20, "niets": .08}                   # s stilte op de grens met de Arabische stem. Die klinkt zelf nog 0,05 tot 0,2 s uit, en het spel doet er een beeld over om de volgende te starten
BEGIN, EIND = .02, .07                                             # en zoals bij elke zin: aan het begin en aan het eind
VORMEN = ("...", ",")                                              # zo staat de rust om de naam in de tekst die de stem te lezen krijgt. Zonder rust ("Hij heet Baa.") zat de naam in 38 van de 48 pogingen vast aan het Nederlands; met een rust in 7 van de 96
STIL, KLOOF = -44, .05                                             # stil = zoveel dB onder de stem; zo lang (s) moet het minstens stil zijn tussen het Nederlands en de naam
def soort(leestekens): return "punt" if re.search(r"[.!?…]", leestekens) else "komma" if re.search(r"[,:;]", leestekens) else "niets"
class Zin:
    def __init__(z, tekst):
        z.tekst = tekst; z.kaal = PLEK.sub(r"\1", tekst); z.delen = []; rest = tekst; eerst = True              # delen = [["nl", woorden, leestekens ervoor] of ["ar", naam, opname]]
        while rest:
            m = PLEK.search(rest); stuk = rest[:m.start()] if m else rest; voor = re.match(r"[\s.,!?:;…]*", stuk)[0]; woorden = stuk[len(voor):].strip()
            if woorden: z.delen.append(["nl", woorden, "" if eerst else voor.strip()])
            elif z.delen and z.delen[-1][0] == "ar" and voor.strip(): z.delen[-1].append(voor.strip())           # alleen leestekens: die horen bij de naam ervoor
            if not m: break
            z.delen.append(["ar", m[1], m[2] or "naam_" + m[1].lower()]); rest = rest[m.end():]; eerst = False
        z.heel = all(d[0] == "nl" for d in z.delen); z.nl = [d[1] for d in z.delen if d[0] == "nl"]; z.rust = []
        for i, d in enumerate(z.delen):
            if d[0] == "nl": z.rust.append((BEGIN if i == 0 else round(max(.03, RUST[soort(d[2])] - .02), 2), EIND if i == len(z.delen) - 1 else round(RUST[soort(d[1][-1])] + (.0 if d[1][-1] in ".!?…" else 0), 2)))
    def woorden(z, vorm=0):
        """De zin zoals de stem hem zegt: [(woord, nummer van het Nederlandse stukje, of -1, -2 ... voor de eerste, tweede naam), ...]. Een naam mag twee woorden zijn ("Man anta")."""
        r, W, nr = VORMEN[vorm], [], -1
        for i, d in enumerate(z.delen):
            volgt = z.delen[i + 1] if i + 1 < len(z.delen) else None
            if d[0] == "nl": nr += 1; w = d[1].split(); w[-1] += r if volgt and w[-1][-1].isalpha() else ""; W += [(x, nr) for x in w]
            else: na = d[3] if len(d) > 3 else volgt[2] if volgt and volgt[0] == "nl" else ""; W += [(x, -1 - i) for x in (d[1] + (na or (r if volgt else "."))).split()]
        return W
    def draag(z, vorm=0): return re.sub(r"\.\.\.\.", "...", " ".join(w for w, _ in z.woorden(vorm)).replace("…", "..."))
    def knip(z, w, sr, lijn, vorm=0):
        """Haalt de namen eruit. lijn(geluid16k, tekst) zegt waar elk woord zit. -> [geluid per Nederlands stukje, met een klein randje], of None"""
        from stem import naar16
        W = z.woorden(vorm); tijd, _ = lijn(naar16(w, sr), " ".join(x for x, _ in W)); d = peil(w, sr); knipt = {}
        if any(t is None for t in tijd): return None
        for i in range(1, len(W)):
            if W[i][1] == W[i - 1][1]: continue
            k = kloof(d, tijd[i - 1], tijd[i])                                                             # ook tussen twee namen: dan weten we meteen dat er geen stukje naam blijft staan
            if k is None: return None
            knipt[i] = k
        uit = []
        for nr in range(len(z.nl)):
            I = [i for i, (_, n) in enumerate(W) if n == nr]; a = knipt[I[0]][1] if I[0] in knipt else 0.; b = knipt[I[-1] + 1][0] if I[-1] + 1 in knipt else len(w) / sr; uit.append(np.array(w[int(max(0, a - .012) * sr):int((b + .012) * sr)]))
        return uit
def peil(w, sr):
    """dB per 5 ms, onder het gewone spraakniveau"""
    n = int(.005 * sr); k = len(w) // n; d = 10 * np.log10(np.mean(np.asarray(w[:k * n], np.float64).reshape(k, n) ** 2, 1) + 1e-12); return d - np.percentile(d, 92)
def kloof(d, links, rechts):
    """De stilte vlak voor het rechterwoord: (begin, eind) in s, of None als die er niet is. links en rechts = waar die woorden zitten."""
    j = min(len(d) - 1, int((rechts[0] + .06) / .005)); laag = int(max(links[0] + .06, links[1] - .12) / .005); stil = d < STIL; n = 0
    while j > laag:
        n = n + 1 if stil[j] else 0
        if n >= KLOOF / .005:                                                                              # gevonden: nu nog zo ver terug als het stil blijft
            eind = j + n; a = j
            while a > 0 and stil[a - 1]: a -= 1
            return a * .005, eind * .005
        j -= 1
    return None
if __name__ == "__main__":                                         # stukken.py      kijkt of elke zin met accolades goed uit elkaar valt, en laat zien wat de stem te lezen krijgt
    import sys; from tekst import *
    woorden, n, mis = lambda t: re.findall(r"[^\W\d_]+", t), 0, 0
    for i, r in json.load(open(WORTEL + "/spel/verhaal/zinnen.json"))["zinnen"].items():
        if "{" not in r["tekst"]: continue
        Z = Zin(r["tekst"]); goed = woorden(" ".join(d[1] for d in Z.delen)) == woorden(Z.kaal) and all(woorden(Z.draag(v)) == woorden(Z.kaal) for v in range(len(VORMEN))) and len(Z.rust) == len(Z.nl) > 0; n += 1; mis += not goed
        print(f"{'     ' if goed else 'FOUT '}{i:26} {' | '.join(Z.nl):50} {Z.rust}  {Z.draag(0)}  /  {Z.draag(1)}")
    print(f"{n} zinnen, {mis} fout"); sys.exit(bool(mis))
