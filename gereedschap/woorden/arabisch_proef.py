#!/usr/bin/env python3
"""Tests voor arabisch.py:  python3 arabisch_proef.py"""
import json, re, unicodedata, unittest
from pathlib import Path
from arabisch import *
import spel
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
    def test_stopt_als_het_niet_mag(self):
        for lees, reden in {"بَار":"staat niet in", "دَار":"letter daal", "نُور":"letter waaw", "باب":"geen klinkerteken", "بَنَات":"letter taa"}.items():
            with self.subTest(lees): self.assertTrue(any(reden in f for f in self.fouten(lees)), self.fouten(lees))
        self.assertTrue(any("'a' is dan nog niet" in f for f in self.fouten("رَنَا", "1.3")), "de korte a komt pas na de toeter")
        self.assertEqual(self.fouten("", "1.1", "بَيْت"), [], "een dof bord mag elke letter hebben"); self.assertTrue(self.fouten("", "1.1", "بيت"), "maar wel met alle tekens")
    def test_groeten(self):
        g, fout = spel.groeten(); self.assertEqual(fout, [])
        self.assertEqual(" ".join(g), "marhaban aasif sjoekran jaa_salaam anaa_hoenaa jaa_baabaa hajjaa laa anaa_ranaa ahlan_wasahlan anaa_noeraa anaa_jaaraa "
            "man_hoewa hoewa_nabiel man_antoem nahnoe_hoenaa sabaahoe_l_chajr toesbihoena_alaa_chajr wa_antoem_bichajr jaa_naas man_anta man_anti salaam anaa_asad anaa_diek anaa_nabiel tamr wasamak")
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
        self.assertEqual([spel.wie(c) for c in "طحظصضع"], ["taa_dik", "haa_dik", "zaa_dik", "saad", "daad", "ajn"]); self.assertEqual(len({spel.wie(c) for c in NAAM}), len(NAAM))
        for c in NAAM:
            with self.subTest(spel.wie(c)): self.assertTrue((wortel / f"spel/stem/ar/naam_{spel.wie(c)}.ogg").exists()); self.assertIn("naam_" + spel.wie(c), kaart)
if __name__ == "__main__": unittest.main()
