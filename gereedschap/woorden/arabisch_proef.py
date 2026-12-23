#!/usr/bin/env python3
"""Tests voor arabisch.py:  python3 arabisch_proef.py"""
import unittest
from arabisch import *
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
    def test_lamalif(self): self.assertEqual((lamalif("لَا"), lamalif("هِلَال"), lamalif("سَلَام"), lamalif("لَوْن"), lamalif("الْأَسَد")), ([0], [1], [1], [], [1]))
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
if __name__ == "__main__": unittest.main()
