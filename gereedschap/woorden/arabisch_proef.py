#!/usr/bin/env python3
"""Tests voor arabisch.py:  python3 arabisch_proef.py"""
import json, re, unicodedata, unittest
from itertools import permutations, product
from pathlib import Path
from arabisch import *
import puntjes, spel
class Proef(unittest.TestCase):
    def lat(self, paren):
        for w, goed in paren.items():
            with self.subTest(w): self.assertEqual(latijn(w), goed)
    def test_gewoon(self): self.lat({"بَاب":"baab", "دُبّ":"doebb", "بَيْت":"bajt", "يَوْم":"jawm", "شَمْس":"sjams", "خُبْز":"choebz", "جَمَل":"djamal", "غُرَاب":"ghoeraab", "كَتَبَ":"kataba", "نَحْنُ":"nahnoe"})
    def test_lang(self): self.lat({"فِيل":"fiel", "نُور":"noer", "نَار":"naar", "بُومَة":"boema", "طَاوُوس":"taawoes", "بَابَا":"baabaa", "سَرِير":"sarier"})
    def test_sjadda(self): self.lat({"قِطَّة":"qitta", "سُكَّر":"soekkar", "تُفَّاح":"toeffaah", "دَجَّال":"daddjaal", "نَشَّال":"nassjaal", "سَيَّارَة":"sajjaara", "بُنِّيّ":"boennie", "كُرْسِيّ":"koersie", "هَدِيَّة":"hadieja", "شَمَّ":"sjamma"})
    def test_soekoen_en_tanwien(self): self.lat({"شُكْرًا":"sjoekran", "شُكْراً":"sjoekran", "غَدًا":"ghadan", "بَابٌ":"baaboen", "بَابٍ":"baabin", "شَجَرَةً":"sjadjaratan", "هُدًى":"hoedan"})
    def test_hamza(self): self.lat({"أَسَد":"asad", "أُمّ":"oemm", "إِبْرَة":"ibra", "رَأْس":"ra's", "بِئْر":"bi'r", "لُؤْلُؤ":"loe'loe'", "مَاء":"maa'", "ضَوْء":"daw'", "شَيْء":"sjaj'", "طَائِر":"taa'ir", "قَرَأَ":"qara'a", "فَأْر":"fa'r", "إِيمَان":"iemaan", "أُوتَاد":"oetaad", "اِبْن":"ibn"})
    def test_madda(self): self.lat({"آلَة":"aala", "مِرْآة":"mir'aa", "آب":"aab"})
    def test_marboeta_en_maqsoera(self): self.lat({"وَرْدَةٌ":"wardatoen", "فَتَاة":"fataa", "عَلَى":"'alaa", "حَلْوَى":"halwaa", "بَكَى":"bakaa", "فِي":"fie"})
    def test_klein_alifje(self): self.lat({"هٰذَا":"haadhaa", "هَٰذَا":"haadhaa", "رَحْمٰن":"rahmaan"})
    def test_lidwoord(self): self.lat({"الشَّمْس":"asj-sjams", "الْقَمَر":"al-qamar", "اَلْبَاب":"al-baab", "ٱلنَّهْر":"an-nahr", "اللَّيْل":"al-lajl", "وَالْقَمَر":"wal-qamar", "بِالشَّمْس":"bisj-sjams", "لِلشَّمْس":"lisj-sjams", "لِلْبَيْت":"lil-bajt", "الْأَسَد":"al-asad", "التِّين":"at-tien"})
    def test_geen_lidwoord(self): self.lat({"وَالِد":"waalid", "أَلْوَان":"alwaan", "أَلَم":"alam", "بَالُون":"baaloen", "اِلْتَقَى":"iltaqaa"})
    def test_zinnetje(self): self.lat({"فِي الْبَيْت":"fie l-bajt", "هٰذَا الْكَلْب":"haadhaa l-kalb", "مِنَ الْبَيْت":"mina l-bajt", "بَاب كَبِير":"baab kabier"})
    def test_streepje_tussen_losse_klanken(self): self.lat({"أَدْهَم":"ad-ham", "كَهْف":"kahf", "فَتْحَة":"fat-ha", "هَدْيُ":"had-joe", "ذَهَب":"dhahab", "زُهُور":"zoehoer"})
    def test_stille_alif(self): self.lat({"كَتَبُوا":"kataboe"})
    def test_uitrekken(self): self.assertEqual((letters("بَـيْـت"), latijn("بَـيْـت"), vormen("بَـيْـت")), (letters("بَيْت"), "bajt", vormen("بَيْت")))
    def test_letters(self):
        self.assertEqual(letters("أَسَد"), list("أسد")); self.assertEqual(basis("أَسَد"), list("اسد"))
        self.assertEqual(basis("قِطَّة"), list("قطه")); self.assertEqual(letters("مَاء"), list("ماء")); self.assertEqual(bijzonder("مِرْآة"), list("آة"))
        self.assertEqual(len(letters("سُكَّر")), 3); self.assertEqual(len(ALLE), 28)
    def test_vormen(self):
        v = lambda w: [x for _, x in vormen(w)]
        self.assertEqual(v("بَاب"), ["begin", "eind", "los"]); self.assertEqual(v("بَيْت"), ["begin", "midden", "eind"]); self.assertEqual(v("دَار"), ["los"] * 3)
        self.assertEqual(v("شَيْء"), ["begin", "eind", "los"]); self.assertEqual(v("بِئْر"), ["begin", "midden", "eind"]); self.assertEqual(v("فَأْر"), ["begin", "eind", "los"])
        self.assertEqual(v("فِي الْبَيْت"), ["begin", "eind", "los", "begin", "midden", "midden", "eind"])
    def test_hokjes(self):
        for w, goed in {"بَاب":"baa 0 1 | b 2", "رَنَا":"ra 0 | naa 1 2", "كِتَاب":"ki 0 | taa 1 2 | b 3", "بِنْت":"bi 0 | n 1 | t 2", "بَابَا":"baa 0 1 | baa 2 3", "نُور":"noe 0 1 | r 2", "بَيْت":"ba 0 | j 1 | t 2",
                        "مَنَارَة":"ma 0 | naa 1 2 | ra 3 4", "سُكَّر":"soe 0 | kka 1 | r 2", "هَدِيَّة":"ha 0 | die 1 | ja 2 3", "كُرْسِيّ":"koe 0 | r 1 | sie 2 3", "شُكْرًا":"sjoe 0 | k 1 | ran 2 3", "أَدْهَم":"a 0 | d- 1 | ha 2 | m 3", "سَلَام":"sa 0 | laa 1 2 | m 3"}.items():
            with self.subTest(w): self.assertEqual(" | ".join(" ".join([t] + list(map(str, n))) for t, n, _ in hokjes(w)), goed)
        with self.assertRaises(ValueError): hokjes("فِي الْبَيْت")
    def test_hokjes_zijn_samen_de_ondertitel(self):
        ws = [r.split("\t")[0] for f in ("woorden.tsv", "namen.tsv") for r in (Path(__file__).parent / f).read_text().splitlines()[1:]]
        self.assertGreaterEqual(len(ws), 408)
        for w in ws:
            with self.subTest(w): self.assertEqual(("".join(t for t, _, _ in hokjes(w)), [i for _, n, _ in hokjes(w) for i in n]), (latijn(w), list(range(len(letters(w))))))
    def test_hokjes_dik(self): self.assertEqual({w: "".join("*" if d else "." for _, _, d in hokjes(w)) for w in ("بَاب", "حِصَان", "شَارِع", "قِطَّة", "ضَوْء", "ظَرْف")}, {"بَاب":"..", "حِصَان":"**.", "شَارِع":"..*", "قِطَّة":".*", "ضَوْء":"*..", "ظَرْف":"*.."})
    def test_lamalif(self): self.assertEqual((lamalif("لَا"), lamalif("هِلَال"), lamalif("سَلَام"), lamalif("لَوْن"), lamalif("الْأَسَد")), ([0], [1], [1], [], [1]))
    def test_de_lijst_van_125(self):
        """elk woord heeft al zijn klinkertekens en staat er een keer in; en wat ook in de woordenbank staat heeft daar 125 staan"""
        hier = Path(__file__).parent; ws = [unicodedata.normalize("NFC", r) for r in (hier / "lijst125.txt").read_text().splitlines() if r.strip() and r[0] != "#"]
        self.assertEqual([w for w in ws if mist(w)], []); self.assertEqual(len(ws), len(set(ws)))
        rij = [r.split("\t") for r in (hier / "woorden.tsv").read_text().splitlines()]; self.assertEqual(rij[0][-1], "lijst"); self.assertEqual({len(r) for r in rij}, {11})
        self.assertEqual({r[0] for r in rij[1:] if r[-1] == "125"}, {r[0] for r in rij[1:]} & set(ws))
    def test_mist_niets(self):
        for w in "بَاب بَيْت دُبّ سُكَّر قِطَّة مَاء مِرْآة هٰذَا عَلَى حَلْوَى فِي شُكْرًا غَدًا الشَّمْس الْقَمَر وَالْقَمَر لِلْبَيْت كَتَبُوا كُرْسِيّ شَيْء لُؤْلُؤ طَاوُوس آلَة اِبْن قَرَأَ بَابٌ يَا".split():
            with self.subTest(w): self.assertEqual(mist(w), [])
    def test_mist_wel(self):
        for w, plek in {"بيت":[1, 2], "بَيت":[2], "بنْت":[1], "سُكّر":[2], "باب":[1, 2], "قِطّة":[2, 3], "كلْب":[1], "شَجرَة":[2], "إَبْرَة":[1]}.items():
            with self.subTest(w): self.assertEqual([n for n, _, _ in mist(w)], plek)
    def test_precies_houdt_alles_uit_elkaar(self):
        self.assertEqual(len({PRECIES[c] for c in ALLE if c != "ا"}), 27); self.assertNotEqual(latijn("سَيْف", PRECIES), latijn("صَيْف", PRECIES))
    def test_tabel_is_te_veranderen(self): self.assertEqual(latijn("قَلْب", dict(SPELLING, **{"ق":"k"})), "kalb")
    # hieronder: gevallen die bij het nakijken fout gingen of nog niet getest waren
    def test_twee_voorvoegsels(self): self.lat({"وَلِلْبَيْت":"walil-bajt", "وَبِالْبَيْت":"wabil-bajt", "وَكَالشَّمْس":"wakasj-sjams", "وَلِلَّيْل":"walil-lajl", "لِلَّيْل":"lil-lajl", "كَالْقَمَر":"kal-qamar"})
    def test_lidwoord_met_sjadda_op_de_lam(self): self.lat({"الَّذِي":"alladhie", "الَّتِي":"allatie", "وَالَّذِي":"walladhie", "هٰذَا الَّذِي":"haadhaa lladhie"})
    def test_lidwoord_en_hamza(self): self.lat({"الْآن":"al-aan", "الْإِبْرَة":"al-ibra", "لِلْأَب":"lil-ab", "الِاسْم":"al-ism", "الْأُمّ":"al-oemm"})
    def test_stille_alif_na_voorvoegsel(self): self.lat({"وَاسْم":"wasm", "بِاسْم":"bism", "فَاسْتَمَعَ":"fastama'a", "وَاحِد":"waahid", "كَافَّة":"kaaffa", "وَالِد":"waalid", "فَالِح":"faalih", "وَبَاب":"wabaab"})
    def test_sjadda_met_kasra(self): self.lat({"مُعَلِّم":"moe'allim", "سَيِّد":"sajjid", "كَسِّرْ":"kassir", "الرِّجْل":"ar-ridjl", "السِّ\u0651نّ":"as-sinn", "طَي\u0650\u0651ب":"tajjib"})
    def test_hamza_lastig(self): self.lat({"جُزْءًا":"djoez'an", "شَيْئًا":"sjaj'an", "رُؤُوس":"roe'oes", "قُرْآن":"qoer'aan", "مُبْتَدِئ":"moebtadi'", "لَآلِئ":"la'aali'", "اِمْرَأَة":"imra'a", "بِيئَة":"bie'a"})
    def test_alif_maqsoera_met_klein_alifje(self): self.lat({"عَلَىٰ":"'alaa", "مُوسَىٰ":"moesaa"})
    def test_leestekens(self): self.lat({"أَيْنَ الْبَيْت؟":"'ajna l-bajt?".replace("'", ""), "«الْبَاب»، يَا وَلَد!":'"al-baab", jaa walad!', "":"", "؟":"?"})
    def test_lamalif_als_een_teken(self): self.assertEqual((latijn("سَلَ\ufe8eم"), letters("\ufefb"), lamalif("\ufefb"), latijn("بِلَا"), latijn("لِأَنَّ")), ("salaam", ["ل", "ا"], [0], "bilaa", "li'anna"))
    def test_mist_lastig(self):
        for w in "وَلِلْبَيْت وَبِالْبَيْت الَّذِي وَالَّذِي عَلَىٰ بِاسْم الِاسْم الْآن لِلَّيْل مُعَلِّم".split():
            with self.subTest(w): self.assertEqual(mist(w), [])
        self.assertEqual([n for n, _, _ in mist("أِبْرَة")], [1])
    def test_volgorde_zonder_spaties(self):
        from volgorde import ontleed_volgorde
        self.assertEqual(ontleed_volgorde("ابدر | و ن"), [list("ابدر"), list("ون")])
        with self.assertRaises(SystemExit): ontleed_volgorde("ا ب | ب x")
class ProefToeval(unittest.TestCase):
    """Losse letters die ergens naast elkaar hangen lees je samen ook als een woord. Dat mag nooit iets uit grof.txt zijn."""
    GROF = {r.split("\t")[0] for r in (Path(__file__).parent / "grof.txt").read_text().splitlines() if r.strip() and r[0] != "#"}
    LETTER = {spel.wie(c): c for c in NAAM}
    def test_het_wachtvel(self):
        web = Path(__file__).resolve().parents[2] / "spel/web"
        rijtjes = re.findall(r"'([a-z_ ]+)'", re.search(r"RIJTJES = \[(.*?)\]", (web / "wachtspel.js").read_text(), re.S)[1])
        er = {l["naam"] for l in json.loads(re.search(r"LETTERS = (\[.*?\]);\n", (web / "wachtletters.js").read_text())[1])}
        self.assertGreater(len(rijtjes), 3); self.assertEqual({n for r in rijtjes for n in r.split()}, er)
        for r in rijtjes:
            w = "".join(self.LETTER[n] for n in r.split())
            with self.subTest(r): self.assertEqual((len(w), len(set(w)), [g for g in self.GROF if g in w]), (3, 3, []))
class ProefKiezen(unittest.TestCase):
    """Waar het kind in verhaal 4 zelf een letter of zijn puntjes kiest (docs/VERHAAL-4.md, "Wat er kan ontstaan"): elke uitkomst mag gezien worden"""
    KEN = {c for r in spel.TABEL for c in r[1].split()} - set(spel.ANDERS); GROF = ProefToeval.GROF
    def test_het_bed_van_de_beer(self):
        """vijf uitkomsten: vier zijn woorden en gebeuren allemaal, en met Taa komt hij alleen kijken"""
        uit = puntjes.uitkomsten("نَوْم", self.KEN); self.assertEqual([v for v, _, n in uit if n], []); self.assertEqual({v for v, _, _ in uit}, {"بوم", "توم", "ثوم", "نوم", "يوم"})
        self.assertEqual({v for v, b, _ in uit if b}, {puntjes.kaal(w) for w in "بُوم ثُوم نَوْم يَوْم".split()})
        borden = spel.maak()[0]["woorden"]; self.assertTrue(all(borden[w]["leesbaar"] for w in ("boem", "thoem", "nawm", "jawm")))
    def test_de_ijskar(self):
        """alleen de tweede letter is los. En zelfs als de derde dat ook was stond er niets naars"""
        uit = puntjes.uitkomsten("كَبِير", self.KEN); self.assertEqual([v for v, _, n in uit if n], [])
        self.assertEqual({v for v, _, _ in uit if v[0] == "ك" and v[2:] == "ير"}, {"كبير", "كثير", "كنير", "كتير", "كيير"})
    def test_het_kaartje_bij_het_ijsje(self):
        """in het eerste gat springen alleen Miem en Laam, ook zolang Zaaj zijn lichtje nog niet heeft. Baa mag daar niet: dat stond in grof.txt"""
        for v in "موز لوز مور لور مو لو".split():
            with self.subTest(v): self.assertNotIn(v, self.GROF)
        self.assertIn("بوز", self.GROF)
    def test_de_hokjes(self): self.assertEqual([v for v in ("هو", "هي") if v in self.GROF], [])
    def test_wat_het_kind_schrijft_is_nooit_onderweg_iets_naars(self):
        """op elk bord van verhaal 4, met andere puntjes, en met de letters die al wakker zijn terwijl de rest nog slaapt. In soekkar en karaz zit een stukje dat los niet mag: die worden in een keer wakker"""
        borden = [w for r in spel.TABEL if r[0][0] == "4" for w in r[3].split()]; naar = {w for w, *_ in puntjes.gevaar()}; self.assertEqual([w for w in borden if w in naar], [])
        stuk = lambda k: [k[i:j] for i in range(len(k)) for j in range(i + 2, len(k) + 1) if k[i:j] in self.GROF]
        self.assertEqual({latijn(w) for w in borden if stuk(puntjes.kaal(w))}, {"karaz", "soekkar"})
    def test_de_knikkerbaan(self):
        """twee letters naast elkaar: wat samen iets naars wordt mag niet, en ook niet wat dat onderweg is. En verder mag bijna alles, ook twee keer dezelfde"""
        p = spel.paren(); self.assertEqual(p, json.loads(spel.UIT.read_text())["paren"]); self.assertEqual({*p}, {spel.wie(c) for c in self.KEN}); van = {spel.wie(c): c for c in self.KEN}
        self.assertEqual([(a, b) for a in p for b in p[a] if van[a] + van[b] in self.GROF], [])
        self.assertEqual({(a, b) for a in p for b in p if b not in p[a]}, {("zaaj", "baa"), ("baa", "zaaj"), ("zaaj", "kaaf"), ("kaaf", "sien"), ("kaaf", "raa"), ("sjien", "raa"), ("raa", "baa"), ("daal", "miem"), ("jaa", "sien"),
            ("kaaf", "sjien"), ("kaaf", "zaaj"), ("sjien", "zaaj"), ("jaa", "sjien"),
            ("chaa", "daal"), ("chaa", "dhaal"), ("djiem", "noen"),
            ("haa_dik", "raa"), ("haa_dik", "zaaj"),
            ("taa_dik", "haa"), ("taa_dik", "sien"), ("taa_dik", "sjien")}, "en sinds verhaal 5: Chaa voor Daal of Dhaal, en Djiem voor Noen; sinds verhaal 6 de diepe Haa voor Raa of Zaaj; sinds verhaal 7 de dikke Taa voor Haa, Sien of Sjien")
        self.assertTrue(all(len(x) >= 12 for x in p.values()), "elke letter houdt genoeg over")
    def test_letters_naast_elkaar(self):
        """wat er in dit verhaal los naast elkaar hangt: in de tas en het boekje, op zee, bij het strand en op de potten; van rechts naar links, en ook andersom"""
        for rij in ("ش ث ز ه", "ش ز ث ه", "ش ز", "ل م"):
            for w in (rij.replace(" ", ""), rij.replace(" ", "")[::-1]):
                with self.subTest(rij): self.assertEqual([g for g in self.GROF if g in w], [])
class ProefKiezen5(unittest.TestCase):
    """En in verhaal 5 (docs/VERHAAL-5.md, "Wat er kan ontstaan"): het vlaggetje, het strooien, het bord van de goudsmid, en de borden waar een lichtje te veel op kan komen"""
    KEN = {c for r in spel.TABEL if r[0][0] <= "5" for c in r[1].split()} - set(spel.ANDERS); GROF = ProefToeval.GROF
    uit = lambda self, w: puntjes.uitkomsten(w, self.KEN)
    def test_het_vlaggetje(self):
        """Chaa staat vast, het tandje heeft er een onder, en er zweeft er nog een. Twee uitkomsten, en allebei zijn ze een bord. Zonder dat lichtje staat er *nieuws*: dat zegt het vlaggetje niet"""
        self.assertEqual([(v, n) for v, _, n in self.uit("خَيْر") if n], [], "ook met alles los"); self.assertEqual(puntjes.romp("خَيْر"), puntjes.romp("خُبْز")); self.assertEqual(puntjes.romp("خَيْر"), puntjes.romp("حِبْر"))
        self.assertEqual({v: bool(b) for v, b, _ in self.uit("خَيْر") if v in ("خبر", "خبز", "خير")}, {"خبر": True, "خبز": True, "خير": True})
        borden = spel.maak()[0]["woorden"]; self.assertTrue(borden["chajr"]["leesbaar"] and borden["choebz"]["leesbaar"]); self.assertNotIn("chabar", borden)
    def test_het_bord_van_de_goudsmid(self):
        """met andere puntjes staat er geen ander woord, en het streepje dat het kind wegveegt is het enige verschil tussen de twee borden"""
        uit = self.uit("ذَهَبَ"); self.assertEqual((len(uit), [v for v, b, _ in uit if b], [v for v, _, n in uit if n]), (6, ["ذهب"], []))
        met, zonder = (spel.bord(w, "", True) for w in ("ذَهَبَ", "ذَهَب")); los = [{k: l[k] for k in ("wie", "vorm", "klinker")} for l in met["letters"]]; los[-1]["klinker"] = ""
        self.assertEqual(los, [{k: l[k] for k in ("wie", "vorm", "klinker")} for l in zonder["letters"]]); self.assertEqual(met["letters"][-1]["klinker"], "streepje")
        self.assertEqual([h["klank"] for h in met["hokjes"]][:2], [h["klank"] for h in zonder["hokjes"]][:2])
        for w in ("ذه", "هب", "ده", "دهب"): self.assertNotIn(w, self.GROF, "onderweg, als er nog een slaapt of als Dhaal nog Daal is")
    def test_elk_bord(self):
        """alles wat met de letters die het kind kent op de borden van verhaal 5 kan staan mag, en van *fiel* mag alleen Qaaf met Taa niet: een Faa met twee lichtjes springt er nooit in"""
        borden = [w for r in spel.TABEL if r[0][0] == "5" for w in r[3].split()]; self.assertEqual([(latijn(w), v) for w in borden for v, _, n in self.uit(w) if n], [])
        self.assertEqual([(latijn(w), x) for w, _, x, _ in puntjes.gevaar() if w in borden], [("fiel", "قتل")])
        stuk = lambda k: [k[i:j] for i in range(len(k)) for j in range(i + 2, len(k) + 1) if k[i:j] in self.GROF]
        self.assertEqual({latijn(w): stuk(puntjes.kaal(w)) for w in borden if stuk(puntjes.kaal(w))}, {"choebz": ["بز"]}, "op het bord van de bakker wordt Chaa dus voor Zaaj goud")
    def test_strooien(self):
        """een letter tegelijk, maar op de plaat liggen er drie naast elkaar: met welke lichtjes ook, van rechts naar links staat er nooit iets naars"""
        d = spel.deeg(); self.assertEqual(d, json.loads(spel.UIT.read_text())["deeg"]); self.assertEqual({k: v["letters"] for k, v in d.items()}, {"kop": {"boven1": "chaa", "onder1": "djiem"}, "sprong": {"0": "daal", "boven1": "dhaal"},
            "glijbaan": {"0": "raa", "boven1": "zaaj"}, "boot": {"onder1": "baa", "boven2": "taa", "boven3": "thaa"}, "hobbels": {"0": "sien", "boven3": "sjien"}, "rondje": {"0": "haa", "boven2": "marboeta"}, "slurf": {"boven1": "faa", "boven2": "qaaf"}})
        rijen = [(a, b, c) for a in d for b in d[a]["naast"] for c in d[b]["naast"]]; self.assertGreater(len(rijen), 100)
        for rij in rijen:
            for x in product(*(spel.DEEG[k] for k in rij)):
                w = "".join(x); self.assertEqual([g for g in self.GROF if g in w], [], rij)
        self.assertIn("sprong", d["glijbaan"]["naast"]); self.assertIn("kop", d["sprong"]["naast"]); self.assertNotIn("sprong", d["kop"]["naast"], "de eerste plaat: van rechts naar links glijbaan, sprong, kop. Andersom staat er iets naars")
        self.assertTrue(all(len(v["naast"]) >= 4 for v in d.values()), "er is altijd genoeg keus voor een nieuw stuk deeg")
    def test_het_halve_bord_en_de_kaartjes(self):
        """*fie* wordt *fiel*, *chajr* wordt *chajra*, en *maa* en *dhaa* worden *maadhaa*: ook wat er halverwege staat mag"""
        for w in "في فيل خير خيرة ما ذا ماذا هذا هدا ماد ماذ هدي هدية هد هاد".split():
            with self.subTest(w): self.assertNotIn(w, self.GROF)
    def test_letters_naast_elkaar(self):
        """in de tas, het boekje, op zee en in de haven: Chaa, Djiem, Dhaal, Faa. Bij de goudsmid op zee Chaa en Djiem. Op zee mag alles, behalve Chaa vlak voor Dhaal"""
        for rij in ("خجذف", "فذجخ", "خج", "جخ"):
            with self.subTest(rij): self.assertEqual([g for g in self.GROF if g in rij], [])
        for rij in map("".join, permutations("خجذف")): self.assertEqual([g for g in self.GROF if g in rij], ["خذ"] * ("خذ" in rij), rij)
class ProefKiezen6(unittest.TestCase):
    """En in verhaal 6 (docs/VERHAAL-6.md, "Wat er kan ontstaan"): de honingpot, de kist, de paal op de rots, de mand, de sleep achter de boot, en wat er naast elkaar hangt"""
    KEN = {c for r in spel.TABEL if r[0][0] <= "6" for c in r[1].split()} - {"ة"}; GROF = ProefToeval.GROF
    los = lambda self, w, i: {v for v, _, _ in puntjes.uitkomsten(w, self.KEN) if all(a == b for j, (a, b) in enumerate(zip(v, puntjes.kaal(w))) if j != i)}      # alleen letter i is los
    def goed(self, vs):
        for v in vs:
            with self.subTest(v): self.assertEqual([g for g in self.GROF if g == v], [])
    def test_de_drie_borden_met_een_los_lichtje(self):
        """op elk bord zijn er twee uitkomsten een woord dat het kind leest, en de andere komen alleen kijken"""
        borden = {puntjes.kaal(w["ar"]) for w in spel.maak()[0]["woorden"].values() if w["leesbaar"]}
        for w, i, uit, lees in (("نَحْل", 1, {"نحل", "نخل", "نجل"}, {"نحل", "نخل"}), ("حَبْل", 0, {"حبل", "خبل", "جبل"}, {"حبل", "جبل"}), ("غَنَم", 1, {"غنم", "غيم", "غبم", "غتم", "غثم"}, {"غنم", "غيم"})):
            self.assertEqual((self.los(w, i), self.los(w, i) & borden), (uit, lees)); self.goed(uit)
    def test_de_mand(self): self.goed(("قلب", "كلب", "فلب", "لب"))
    def test_elk_bord(self):
        """met de letters die het kind kent, en hoe de lichtjes ook vallen. En op drie borden staat er een stukje in dat los niet mag: daar hoort een volgorde bij"""
        borden = [w for r in spel.TABEL if r[0][0] == "6" for w in (r[3] + " " + r[4]).split()] + ["قَمَر"]; self.assertEqual(len(borden), 24)
        self.assertEqual([(latijn(w), v) for w in borden for v, _, n in puntjes.uitkomsten(w, self.KEN | {"ء"}) if n], [])
        stuk = lambda k: [k[i:j] for i in range(len(k)) for j in range(i + 2, len(k) + 1) if k[i:j] in self.GROF]
        self.assertEqual({latijn(w): stuk(puntjes.kaal(w)) for w in borden if stuk(puntjes.kaal(w))}, {"bahr": ["حر"], "sjoekran": ["كر"], "qaarib": ["رب"]},
            "bahr: Baa is wakker voor de diepe Haa er is. sjoekran: Sjien voor Kaaf en Raa. qaarib: Raa en Baa niet allebei wakker zolang Qaaf nog slaapt")
    def test_de_sleep(self):
        """acht letters, in elke volgorde, ook dubbel: geen enkel woord uit grof.txt is er helemaal van te maken. Met Raa erbij wel"""
        acht = set("حقعغمنفا"); f = spel.UIT.parent / "regie/sleep.gd"
        if f.exists(): self.assertEqual({ProefToeval.LETTER[n] for n in re.findall(r'"([a-z_]+)"', re.search(r"^const LETTERS\b[^=]*=\s*\[(.*?)\]", f.read_text(), re.M | re.S)[1])}, acht, "de letters van Sleep.LETTERS")
        self.assertEqual([g for g in self.GROF if set(g) <= acht], []); self.assertNotEqual([g for g in self.GROF if set(g) <= acht | {"ر"}], [])
    def test_letters_naast_elkaar(self):
        """in de tas en het boekje, op zee en in de haven, in elke volgorde; en in de mist Qaaf en Faa. Op de huizen staat Ajn nooit vlak voor Jaa en Raa"""
        for rij in [*map("".join, permutations("حقعغ")), "قف", "فق"]: self.assertEqual([g for g in self.GROF if g in rij], [], rij)
        self.assertIn("عير", self.GROF)
class ProefKiezen7(unittest.TestCase):
    """En in verhaal 7 (docs/VERHAAL-7.md, "Wat er kan ontstaan"): nu met alle achtentwintig letters. Het kind kiest er nergens zelf de puntjes, maar er kan er altijd een te veel of te weinig op"""
    KEN = {c for r in spel.TABEL for c in r[1].split()} - {"ة"}; GROF = ProefToeval.GROF
    BORDEN = [w for r in spel.TABEL if r[0][0] == "7" for w in r[3].split()] + [w for v, w in spel.NAMEN if v[0] == "7"]
    def test_alle_letters_zijn_er(self): self.assertEqual({c for r in spel.TABEL for c in r[1].split()} & set(NAAM), set(NAAM), "na 7.4 kent het kind ze alle achtentwintig"); self.assertEqual([r[1] for r in spel.TABEL if r[0] == "7.5"], [""])
    def test_elk_bord(self):
        """hoe de lichtjes ook vallen, en in welke volgorde de letters ook wakker worden: er staat nergens iets naars. Dus op geen bord van dit verhaal hoort een volgorde"""
        self.assertEqual(len(self.BORDEN), 19); self.assertEqual([(latijn(w), v) for w in self.BORDEN for v, _, n in puntjes.uitkomsten(w, self.KEN | {"ء", "ة"}) if n], [])
        stuk = lambda k: [k[i:j] for i in range(len(k)) for j in range(i + 2, len(k) + 1) if k[i:j] in self.GROF]
        self.assertEqual({latijn(w): stuk(puntjes.kaal(w)) for w in self.BORDEN if stuk(puntjes.kaal(w))}, {}); self.assertEqual([x for x in puntjes.gevaar() if x[0] in self.BORDEN], [])
    def test_zomer_wordt_gast(self):
        """een lichtje maakt het verschil, en allebei zijn ze een bord"""
        self.assertEqual(puntjes.romp("صَيْف"), puntjes.romp("ضَيْف")); self.assertEqual({v for v, b, _ in puntjes.uitkomsten("صَيْف") if b}, {"صيف", "ضيف"}); b = spel.maak()[0]["woorden"]; self.assertTrue(b["sajf"]["leesbaar"] and b["dajf"]["leesbaar"])
    def test_letters_naast_elkaar(self):
        """in de tas en het boekje, en op zee in elke volgorde; en in de mist Qaaf en Djiem. De dikke Taa mag nooit vlak voor Haa of Sien, en met een tandje en Zaaj erachter ook niet"""
        for rij in [*map("".join, permutations("صطظض")), "قج", "جق"]: self.assertEqual([g for g in self.GROF if g in rij], [], rij)
        for w in ("طه", "طس", "طيز"): self.assertIn(w, self.GROF)
class ProefSpel(unittest.TestCase):
    """spel.py, dat spel/kern/woorden.json maakt"""
    def fouten(self, lees, waar="1.4", dof=""): return spel.maak([r if r[0] != waar else r[:3] + (lees, dof) for r in spel.TABEL])[1]
    def test_het_bestand_klopt_nog(self):
        uit, fout = spel.maak(); self.assertEqual(fout, []); self.assertEqual(spel.UIT.read_text(), spel.tekst(uit), "draai spel.py opnieuw")
    def test_baab(self):
        b = spel.maak()[0]["woorden"]["baab"]
        self.assertEqual((b["ar"], b["teken"], b["nl"]), ("بَاب", "بَـاب", "deur"))
        self.assertEqual([(l["wie"], l["vorm"], b["teken"][l["van"]:l["tot"] + 1], l["zegt"]) for l in b["letters"]], [("baa", "begin", "بَـ", "stuk_ba"), ("alif", "eind", "ا", "klank_alif"), ("baa", "los", "ب", "klank_baa")])
        self.assertEqual([(h["tekst"], h["letters"], h["klank"]) for h in b["hokjes"]], [("baa", [0, 1], "stuk_baa"), ("b", [2], "klank_baa")])
    def test_streepjes(self):
        for w, goed in {"كِتَاب":"كِـتَـاب", "رَنَا":"رَنَـا", "دَار":"دَار", "سَلَام":"سَـلَام", "بِنْت":"بِـنْـت", "دُكَّان":"دُكَّـان"}.items():
            b = spel.bord(w, "", True)
            with self.subTest(w): self.assertEqual((b["teken"], latijn(b["teken"]), vormen(b["teken"]), b["letters"][-1]["tot"]), (unicodedata.normalize("NFC", goed), latijn(w), vormen(w), len(b["teken"]) - 1))
    def test_lang_is_iets_anders_dan_kort(self): self.assertEqual([spel.tekens(w) for w in ("بَاب", "رَنَا", "نُور", "كِتَاب", "دُبّ", "بَيْت", "شُكْرًا")], [{"aa"}, {"a", "aa"}, {"lange oe"}, {"i", "aa"}, {"oe", "dubbel"}, {"a", "stil"}, {"oe", "stil", "an"}])
    def test_wat_een_letter_zegt(self): self.assertEqual([[l["zegt"] for l in spel.bord(w, "", True)["letters"]] for w in ("نُور", "فِيل", "بِنْت")], [["stuk_noe", "stuk_oeoe", "klank_raa"], ["stuk_fi", "stuk_ie", "klank_laam"], ["stuk_bi", "klank_noen", "klank_taa"]])
    def test_een_lange_oe_is_een_andere_opname(self):
        """toe en toeoe lees je allebei als toe: de opname zegt hoe lang hij is, en tekst wat er in de ballon staat"""
        b = spel.bord("تُوت", "", True)
        self.assertEqual([(h["tekst"], h["klank"]) for h in b["hokjes"]], [("toe", "stuk_toeoe"), ("t", "klank_taa")])
        self.assertEqual([(l["zegt"], l["tekst"], l["klinker"]) for l in b["letters"]], [("stuk_toe", "toe", "krul"), ("stuk_oeoe", "oe", ""), ("klank_taa", "t", "")])
        self.assertEqual([(l["tekst"], l["klinker"]) for l in spel.bord("بَرِيد", "", True)["letters"]], [("ba", "streepje"), ("ri", "istreepje"), ("ie", ""), ("d", "")])
    def test_een_korte_ie_en_een_lange(self):
        """thie-jaab en ka-thie-r: onder het bord staat hetzelfde, maar in het eerste is de i kort, want Jaa zegt daar zijn eigen klank. Dat zijn twee opnames"""
        klank = lambda w: [(h["tekst"], h["klank"]) for h in spel.bord(w, "", True)["hokjes"]]
        self.assertEqual(klank("ثِيَاب"), [("thie", "stuk_thi"), ("jaa", "stuk_jaa"), ("b", "klank_baa")])
        self.assertEqual(klank("كَثِير"), [("ka", "stuk_ka"), ("thie", "stuk_thie"), ("r", "klank_raa")])
        self.assertEqual(klank("هِيَ"), [("hie", "stuk_hi"), ("ja", "stuk_ja")]); self.assertEqual(klank("كُرْسِيّ")[2:], [("sie", "stuk_sie")], "achteraan is hij lang")
        self.assertEqual(spel.bord("ثِيَاب", "", True)["letters"][0]["tekst"], "thi", "en wat Thaa zelf zegt was al kort")
    def test_het_dubbel_teken(self):
        """een hokje, met de letter er twee keer in. Het kind schrijft het dubbel-teken; een streepje erbovenop springt mee, en heet `erbij`"""
        teken = lambda w: [(l["tekst"], l["klinker"], l.get("erbij", "")) for l in spel.bord(w, "", True)["letters"]]
        self.assertEqual(teken("دُبّ"), [("doe", "krul", ""), ("bb", "dubbel", "")]); self.assertEqual(teken("سُكَّر"), [("soe", "krul", ""), ("kka", "dubbel", "streepje"), ("r", "", "")])
        self.assertEqual([(h["tekst"], h["klank"], h["letters"]) for h in spel.bord("دُكَّان", "", True)["hokjes"]], [("doe", "stuk_doe", [0]), ("kkaa", "stuk_kkaa", [1, 2]), ("n", "klank_noen", [3])])
        self.assertTrue(any("'dubbel' is dan nog niet" in f for f in self.fouten("كَثِير دُبّ مَوْز", "4.2")), "het komt pas in 4.3")
    def test_de_opgerolde_taa(self):
        """hij staat bij de letters, zegt niets, heeft geen eigen hokje, en wie op hem tikt hoort zijn naam. In hadieja is de i kort en houdt Jaa zijn dubbel-teken: ha-dij-ja"""
        for w in ("خَيْرَة", "مَنَارَة", "هَدِيَّة"):
            b = spel.bord(w, "", True); self.assertEqual({k: b["letters"][-1][k] for k in ("wie", "zegt", "tekst", "klinker")}, {"wie": "marboeta", "zegt": "naam_marboeta", "tekst": "", "klinker": ""}); self.assertEqual(len(b["hokjes"][-1]["letters"]), 2)
        self.assertEqual([(h["tekst"], h["klank"]) for h in spel.bord("هَدِيَّة", "", True)["hokjes"]], [("ha", "stuk_ha"), ("die", "stuk_di"), ("ja", "stuk_ja")]); self.assertEqual([spel.bord("هَدِيَّة", "", True)["letters"][2][k] for k in ("klinker", "erbij", "zegt")], ["dubbel", "streepje", "stuk_jja"])
        uit = spel.maak()[0]; self.assertEqual(uit["letters"]["marboeta"]["naam"], "taa marboeta"); o = spel.opnames(uit); self.assertIn("naam_marboeta", o); self.assertFalse([x for x in o if x in ("klank_marboeta", "stuk_marboeta")])
        self.assertTrue(any("letter marboeta" in f for f in self.fouten("خَيْرَة", "5.3")), "hij komt pas in 5.4")
    def test_het_kleine_alifje(self):
        """het maakt de a van Haa lang, en komt pas in 5.3"""
        self.assertEqual([(l["wie"], l["zegt"], l["klinker"]) for l in spel.bord("هٰذَا", "", True)["letters"]], [("haa", "stuk_haa", "alifje"), ("dhaal", "stuk_dha", "streepje"), ("alif", "klank_alif", "")])
        self.assertEqual([h["klank"] for h in spel.bord("هٰذَا", "", True)["hokjes"]], ["stuk_haa", "stuk_dhaa"]); self.assertIn("klein alifje", spel.tekens("هٰذَا"))
        self.assertEqual([r[0] for r in spel.TABEL if "klein alifje" in r[2]], ["5.3"]); self.assertEqual([w for r in spel.TABEL for w in r[3].split() if "klein alifje" in spel.tekens(w)], ["هٰذَا"], "en alleen daar")
    def test_een_bord_dat_zichzelf_zegt(self):
        """*hibr* heeft een letter van later: het kind leest het niet, maar het bord zegt het hele woord"""
        uit = spel.maak()[0]; b = uit["woorden"]["hibr"]; self.assertEqual((b["leesbaar"], b["hokjes"], b["plaatje"], b["letters"][0]["wie"]), (False, [], "inktpot", "haa_dik")); self.assertIn("woord_hibr", spel.opnames(uit)); self.assertNotIn("plaatje", uit["woorden"]["daw"])
    def test_de_dikke_letters(self):
        """in het hokje dezelfde letters als hun dunne broer, maar dik, en elk een eigen opname. ظ is de dikke broer van ذ: dh, en geen z"""
        h = lambda w: [(h["tekst"], h["klank"], h["dik"]) for h in spel.bord(w, "", True)["hokjes"]]
        self.assertEqual(latijn("ظِلّ نَظَّارَة ظَافِر مِظَلَّة حَظّ"), "dhill naddhaara dhaafir midhalla haddh")
        self.assertEqual([h(w)[0] for w in ("صَيْف", "صَابِر", "طَبْل", "ظِلّ", "ضَوْء")], [("sa", "stuk_sa_dik", True), ("saa", "stuk_saa_dik", True), ("ta", "stuk_ta_dik", True), ("dhi", "stuk_dhi_dik", True), ("da", "stuk_da_dik", True)])
        self.assertEqual([h("نَظَّارَة")[1], h("قِطّ")[1], h("أَرْض")[2], h("ذَهَب")[0]], [("ddhaa", "stuk_ddhaa_dik", True), ("tt", "stuk_tt_dik", True), ("d", "klank_daad", True), ("dha", "stuk_dha", False)])
        for dik, dun in zip("صضطظ", "سدتذ"): self.assertEqual(SPELLING[dik], SPELLING[dun]); self.assertNotEqual(PRECIES[dik], PRECIES[dun])
    def test_jaa_zonder_lichtjes(self):
        """hij heet Jaa en zegt aa, net als Alif: geen nieuwe opname. Hij komt pas in 7.3, staat altijd achteraan, en mag ook los staan, na een letter die geen hand geeft"""
        for w, vorm, klank in (("عَلَى", "eind", "stuk_laa"), ("إِلَى", "eind", "stuk_laa"), ("حَلْوَى", "los", "stuk_waa")):
            b = spel.bord(w, "", True); self.assertEqual({k: b["letters"][-1][k] for k in ("wie", "vorm", "zegt", "tekst", "klinker")}, {"wie": "jaa_kaal", "vorm": vorm, "zegt": "klank_alif", "tekst": "aa", "klinker": ""}); self.assertEqual((b["hokjes"][-1]["klank"], len(b["hokjes"][-1]["letters"])), (klank, 2))
        uit = spel.maak()[0]; self.assertEqual(uit["letters"]["jaa_kaal"], {"ar": "ى", "naam": "jaa", "hokje": "aa", "puntjes": 0, "waar": ""}); self.assertFalse([o for o in spel.opnames(uit) if "jaa_kaal" in o])
        self.assertTrue(any("letter jaa_kaal" in f for f in self.fouten("عَلَى", "7.2")), "hij komt pas in 7.3")
    def test_het_vogeltje_onder_alif(self):
        """in *ilaa* is het gewoon Alif met een i-streepje: dezelfde opname als in *ism*, en hij komt pas in 7.4"""
        self.assertEqual([spel.bord("إِلَى", "", True)["letters"][0][k] for k in ("wie", "zegt", "klinker")], ["alif", "stuk_i", "istreepje"]); self.assertEqual(spel.bord("اِسْم", "", True)["letters"][0]["zegt"], "stuk_i")
        self.assertTrue(any("letter alif_vogel_onder" in f for f in self.fouten("إِلَى", "7.3")))
    def test_een_leeswoord_uit_een_groet(self):
        """*toesbihoena* is los geen woord en staat niet in de bank: het mag alleen omdat de hele groet in GROETEN.md staat, met bron"""
        b = spel.bank(); self.assertEqual([*spel.UIT_EEN_GROET], ["تُصْبِحُونَ"]); self.assertIn(unicodedata.normalize("NFC", "تُصْبِحُونَ"), b); self.assertNotIn("تُصْبِحُونَ", [r.split("\t")[0] for r in (Path(__file__).parent / "woorden.tsv").read_text().splitlines()])
        for w, (groet, _) in spel.UIT_EEN_GROET.items(): self.assertIn(groet, (Path(__file__).parent / "GROETEN.md").read_text().split("## In het spel")[1].split("\n## ")[0])
        self.assertEqual([(h["tekst"], h["klank"]) for h in spel.bord("تُصْبِحُونَ", "", True)["hokjes"]], [("toe", "stuk_toe"), ("s", "klank_saad"), ("bi", "stuk_bi"), ("hoe", "stuk_hoeoe_dik"), ("na", "stuk_na")])
    def test_kort_en_lang_in_verhaal_5(self):
        klank = lambda w: [h["klank"] for h in spel.bord(w, "", True)["hokjes"]]
        self.assertEqual([klank(w) for w in ("فِي", "فِيل", "فِنْجَان", "لَذِيذ", "جَبَل")], [["stuk_fie"], ["stuk_fie", "klank_laam"], ["stuk_fi", "klank_noen", "stuk_djaa", "klank_noen"], ["stuk_la", "stuk_dhie", "klank_dhaal"], ["stuk_dja", "stuk_ba", "klank_laam"]])
    def test_een_naam_heeft_geen_haakje(self):
        """Ajn en het hikje schrijf je met een haakje, maar in een naam van een woord of een opname staat dat nooit: daar kan ander gereedschap niet tegen"""
        uit = spel.maak()[0]; self.assertEqual([k for k in [*uit["woorden"], *spel.opnames(uit)] if not re.fullmatch("[a-z_]+", k)], [])
        self.assertEqual({k: w["latijn"] for k, w in uit["woorden"].items() if "id" in w and "woorden" not in w and "'" in w["latijn"]}, {"maa_hamza": "maa'", "daw": "daw'", "ajn_oog": "'ajn", "ma_a": "ma'a", "samaa": "samaa'", "oessj": "'oessj", "djaa_a": "djaa'a", "alaa": "'alaa", "as_samaa_oe": "as-samaa'oe", "al_maa_oe": "al-maa'oe", "la_iba": "la'iba", "laa_ib": "laa'ib", "mal_ab": "mal'ab", "sana_a": "sana'a", "saani": "saani'", "masnoe": "masnoe'", "masna": "masna'", "alima": "'alima", "aalim": "'aalim", "ma_loem": "ma'loem"})
        self.assertEqual({*uit["woorden"]} & {*uit["letters"]}, set(), "een woord heet nooit zoals een letter: Opschrift kent ze allebei")
        self.assertEqual((uit["woorden"]["maa"]["ar"], uit["woorden"]["maa_hamza"]["nl"]), ("مَا", "water"))
    def test_ajn_en_het_hikje(self):
        """in het hokje allebei een haakje, dik bij Ajn en dun bij het hikje, en twee opnames"""
        h = lambda w: [(h["tekst"], h["klank"], h["dik"]) for h in spel.bord(w, "", True)["hokjes"]]; self.assertEqual(h("مَعَ")[1], ("'a", "stuk_a_ajn", True)); self.assertEqual(h("جَاءَ")[1], ("'a", "stuk_a_hamza", False)); self.assertEqual(h("مَاء"), [("maa", "stuk_maa", False), ("'", "klank_hamza", False)])
        l = spel.bord("سَمَاء", "", True)["letters"][-1]; self.assertEqual([l[k] for k in ("wie", "vorm", "zegt", "tekst", "klinker")], ["hamza", "los", "klank_hamza", "'", ""]); self.assertEqual(spel.bord("جَاءَ", "", True)["letters"][-1]["tekst"], "'a")
        uit = spel.maak()[0]; self.assertEqual(uit["letters"]["hamza"]["hokje"], "'"); self.assertNotIn("naam_hamza", spel.opnames(uit)); self.assertTrue(any("letter hamza" in f for f in self.fouten("غَيْم سَمَاء", "6.3")), "hij komt pas in 6.4")
    def test_twee_streepjes(self):
        """an: het teken heet anstreepjes, en de Alif erachter zegt niets. Wie op hem tikt hoort zijn naam"""
        for w, i, zegt in (("شُكْرًا", 2, "stuk_ran"), ("مَرْحَبًا", 3, "stuk_ban")):
            b = spel.bord(w, "", True); self.assertEqual([b["letters"][i][k] for k in ("klinker", "zegt")] + [b["letters"][i+1][k] for k in ("zegt", "tekst", "klinker")], ["anstreepjes", zegt, "naam_alif", "", ""]); self.assertEqual((b["hokjes"][-1]["klank"], b["hokjes"][-1]["letters"]), (zegt, [i, i + 1]))
        self.assertTrue(any("'an' is dan nog niet" in f for f in self.fouten("شُكْرًا", "6.1")), "het komt pas in 6.2")
    def test_kort_en_lang_in_verhaal_6(self):
        klank = lambda w: [h["klank"] for h in spel.bord(w, "", True)["hokjes"]]
        self.assertEqual([klank(w)[0] for w in ("حُوت", "حَبْل", "قَارِب", "قَلْب", "جَاءَ", "جَبَل")], ["stuk_hoeoe_dik", "stuk_ha_dik", "stuk_qaa", "stuk_qa", "stuk_djaa", "stuk_dja"])
        b = spel.maak()[0]["woorden"]; self.assertEqual([h["klank"] for h in b["nahnoe_hoenaa"]["hokjes"]], ["stuk_na", "klank_haa_dik", "stuk_noe", "stuk_hoe", "stuk_naa"]); self.assertEqual([h["dik"] for h in b["nahnoe_hoenaa"]["hokjes"]], [False, True, False, False, False])
        self.assertTrue(b["qamar"]["naam"] and "plaatje" not in b["qamar"]); self.assertEqual(b["qamar"]["nl"], "Qamar", "en niet maan")
    def test_stopt_als_het_niet_mag(self):
        for lees, reden in {"بَار":"staat niet in", "دَار":"letter daal", "نُور":"letter waaw", "باب":"geen klinkerteken", "بَنَات":"letter taa"}.items():
            with self.subTest(lees): self.assertTrue(any(reden in f for f in self.fouten(lees)), self.fouten(lees))
        self.assertTrue(any("'a' is dan nog niet" in f for f in self.fouten("رَنَا", "1.3")), "de korte a komt pas na de toeter")
        self.assertEqual(self.fouten("", "1.1", "بَيْت"), [], "een dof bord mag elke letter hebben"); self.assertTrue(self.fouten("", "1.1", "بيت"), "maar wel met alle tekens")
    def test_groeten(self):
        g, fout = spel.groeten(); self.assertEqual(fout, [])
        self.assertEqual(" ".join(g), "marhaban aasif sjoekran jaa_salaam anaa_hoenaa jaa_baabaa hajjaa laa anaa_ranaa ahlan_wasahlan anaa_noeraa anaa_jaaraa "
            "man_hoewa hoewa_nabiel man_antoem nahnoe_hoenaa sabaahoe_l_chajr toesbihoena_alaa_chajr wa_antoem_bichajr jaa_naas man_anta man_anti salaam anaa_asad anaa_diek anaa_nabiel tamr wasamak sabaahoe_n_noer wa_anta wa_anti ladhiedh ajna_anaa maadhaa manaara anaa_haaris daw toesbihoena wa_anta_bichajr wa_anti_bichajr")
        self.assertEqual(g["man_hoewa"]["latijn"], "man hoewa?", "het vraagteken staat in de ballon, en niet in de naam van de opname")
        self.assertEqual(g["jaa_salaam"], {"ar": unicodedata.normalize("NFC", "يَا سَلَام"), "latijn": "jaa salaam", "nl": "tjonge!"})
        self.assertIn("groet_marhaban", spel.opnames(spel.maak()[0]))
    def test_en_zit_vast_aan_het_woord_erna(self):
        """وَ schrijf je nooit los: "en Yara" is een woord op het bord, en het mag zodra het kind Waaw, de a en de naam kent"""
        w = "وَيَارَا"; b = spel.bank(); self.assertEqual((spel.betekent(unicodedata.normalize("NFC", w), b), spel.betekent("وَبَار", b)), ("en Yara", None))
        self.assertEqual([(h["tekst"], h["klank"]) for h in spel.bord(w, "", True)["hokjes"]], [("wa", "stuk_wa"), ("jaa", "stuk_jaa"), ("raa", "stuk_raa")])
        self.assertTrue(any("letter waaw" in f for f in self.fouten(w)), self.fouten(w))
    def test_een_groet_die_niet_klopt(self):
        for rij, reden in {"مرحبا | marhaban | hallo | Nabil | W": "geen klinkerteken", "مَرْحَبًا | marhaba | hallo | Nabil | W": "zo zeg je hem niet", "مَرْحَبًا | marhaban | hallo | Nabil |": "geen bron"}.items():
            with self.subTest(reden): self.assertTrue(any(reden in f for f in spel.groeten(f"| woord | zeg | betekenis | wie | bron |\n|---|---|---|---|---|\n| {rij} |")[1]))
    def test_twee_letters_met_een_opname(self):
        """Taa en de dikke Taa schrijf je in het hokje hetzelfde, maar je hoort iets anders: elk zijn eigen opname"""
        uit, fout = spel.maak([("1.1", "ت م ر ط ب ل", ["a", "stil"], "تَمْر طَبْل", "")]); self.assertEqual(fout, [])
        self.assertEqual([[(h["tekst"], h["klank"], h["dik"]) for h in uit["woorden"][w]["hokjes"][:1]] for w in ("tamr", "tabl")], [[("ta", "stuk_ta", False)], [("ta", "stuk_ta_dik", True)]])
        self.assertEqual(uit["woorden"]["tabl"]["letters"][0]["zegt"], "stuk_ta_dik")
    def test_elke_letter_heeft_overal_dezelfde_naam(self):
        """alle 28: zijn opname en zijn kaartje voor het oor heten zoals het spel hem noemt. Anders blijft het stil als hij aan de beurt is, of hoort het oor hem nooit"""
        wortel = Path(__file__).resolve().parents[2]; kaart = json.loads((wortel / "oor/kaartjes.json").read_text())["kaart"]
        self.assertEqual([spel.wie(c) for c in "طحظصضع"], ["taa_dik", "haa_dik", "dhaa_dik", "saad", "daad", "ajn"]); self.assertEqual(len({spel.wie(c) for c in NAAM}), len(NAAM))
        for c in NAAM:
            with self.subTest(spel.wie(c)): self.assertTrue((wortel / f"spel/stem/ar/naam_{spel.wie(c)}.ogg").exists()); self.assertIn("naam_" + spel.wie(c), kaart)
if __name__ == "__main__": unittest.main()
