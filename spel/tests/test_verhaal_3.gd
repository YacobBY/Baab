# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Past alles van verhaal 3 in elkaar? De plekken hebben elk ding waar de hoofdstukjes op rekenen, elk bord heeft alles wat het spel ervan moet weten, en wie er praat is bekend. En zolang
## er nog geen hoofdstuk11.gd is merkt een kind er niets van: geen lege deur, en geen bordje.

const Boekplekken := preload("res://tests/nep/boekplekken.gd")
const NOG_NIET := "res://tests/nep/nog_niet.gd"
const LETTERS := ["kaaf", "laam", "miem", "sien"]
## Wat het kind in verhaal 3 op een bord tegenkomt (docs/VERHAAL-3.md, "Borden met Arabisch"), met de hokjes eronder.
const BORDEN := {"kitaab": "ki taa b", "laa": "laa", "lajl": "la j l", "jawm": "ja w m", "namir": "na mi r", "tamr": "ta m r", "samak": "sa ma k", "maa": "maa", "ism": "i s m", "man": "ma n", "anta": "a n ta",
	"anti": "a n ti", "antoem": "a n toe m", "anaa": "a naa", "arnab": "a r na b", "diek": "die k", "nabiel": "na bie l", "asad": "a sa d", "jamien": "ja mie n", "jasaar": "ja saa r", "aw": "a w", "sarier": "sa rie r"}
const TWEE := {"man_anta": ["man", "anta"], "man_anti": ["man", "anti"], "man_antoem": ["man", "antoem"], "anaa_arnab": ["anaa", "arnab"]}
## Wat de dieren zeggen, en wie.
const GROETEN := {"leeuw": ["salaam", "man_anta", "man_anti", "sabaahoe_l_chajr", "anaa_asad"], "haan": ["jaa_naas", "tamr", "wasamak", "anaa_diek"], "nabil": ["anaa_nabiel"], "rana@vol": ["anaa_hoenaa"],
	"baba": ["man_hoewa", "toesbihoena_alaa_chajr"]}

func test_elke_plek_heeft_alles() -> void:
	for plek: String in Boekplekken.PLEKKEN: if Boekplekken.is_er(plek): gelijk(Boekplekken.mist(plek), [], "dit mist er op " + plek)

func test_elk_bord() -> void:
	for id: String in BORDEN:
		var w := Woorden.woord(id)
		waar(w.get("leesbaar", false), id + " is een leeswoord")
		if w.is_empty(): continue
		gelijk(w["hokjes"].map(func(h: Dictionary) -> String: return h["tekst"]), Array(BORDEN[id].split(" ")), id + ": de hokjes")
		for l: Dictionary in w["letters"]:
			waar(not Woorden.letter(l["wie"]).is_empty(), "%s: de letter %s is bekend" % [id, l["wie"]])
			waar(l["klinker"] == "" or l["klinker"] in Staat.TEKENS, "%s: het teken %s is bekend" % [id, l["klinker"]])
	for l: String in LETTERS: waar(not Woorden.letter(l).is_empty(), l + " is een letter van het spel")
	gelijk(["anta", "aw", "ism", "raa"].map(func(id: String) -> String: return Woorden.woord(id).get("letters", [{}])[0].get("klinker", "")), ["vogeltje", "vogeltje", "istreepje", ""], "Alif vooraan: met het vogeltje, of op een streepje")
	gelijk(Woorden.woord("lajl")["letters"][1]["klinker"], "rondje", "en Jaa met een rondje")

## Twee woorden op een bord zijn samen een bord: alles van het eerste, en dan alles van het tweede.
func test_twee_woorden_op_een_bord() -> void:
	for id: String in TWEE:
		var w := Woorden.woord(id)
		waar(w.has("woorden"), id + " heeft twee woorden")
		if not w.has("woorden"): continue
		gelijk(w["woorden"].map(func(q: Dictionary) -> String: return q["woord"]), TWEE[id], id)
		var n := 0
		var h := 0
		for q: Dictionary in w["woorden"]:
			var los := Woorden.woord(q["woord"])
			gelijk([q["letters"], q["hokjes"]], [range(n, n + los["letters"].size()), range(h, h + los["hokjes"].size())], "%s: %s begint waar het vorige ophield" % [id, q["woord"]])
			for i: int in q["letters"]:
				var l: Dictionary = w["letters"][i]
				var hier: Dictionary = los["letters"][i - n]
				gelijk(str(w["teken"]).substr(l["van"], l["tot"] - l["van"] + 1), str(los["teken"]).substr(hier["van"], hier["tot"] - hier["van"] + 1), "%s: letter %d is die van %s" % [id, i, q["woord"]])
			n += los["letters"].size()
			h += los["hokjes"].size()
		gelijk([n, h], [w["letters"].size(), w["hokjes"].size()], id + ": en meer staat er niet")

## Welke letter het kind ook moet schrijven, op welk bord ook: hij ligt helemaal onder zijn hand, en de pijl begint nooit naast het vlak.
func test_elke_letter_past_onder_de_hand() -> void:
	for maat: Vector2 in [Vector2(344, 352), Vector2(464, 330)]:
		for id: String in BORDEN:
			var ls: Array = Woorden.woord(id)["letters"]
			for i in ls.size():
				var v := TekenVlak.new()
				boom().root.add_child(v)
				v.size = maat
				v.leg_bord(id, ls.map(func(_l: Dictionary) -> String: return "dof"), {"schrijft": [i]})
				v.vraag_letter(i, "pijlen")
				v.bord.lig_stil()
				var hier: Transform2D = v.bord.past(i)
				var om := Schrijver.kader(Schrijver.romp("%s_%s" % [ls[i]["wie"], ls[i]["vorm"]]).map(func(q: PackedVector2Array) -> PackedVector2Array: return hier * q))
				waar(Rect2(v.bord.position, v.bord.size).encloses(om), "%s op %s: letter %d (%s) ligt op %s, en het vlak is %s" % [id, maat, i, ls[i]["wie"], om, Rect2(v.bord.position, v.bord.size)])
				v.free()

func test_wie_er_praat() -> void:
	for wie: String in GROETEN:
		waar(PratendPortret.figuren.has(wie.get_slice("@", 0)), wie + " heeft een naam en een portret")
		for g: String in GROETEN[wie]:
			waar(not Woorden.groet(g).is_empty(), "%s: de groet %s staat in GROETEN.md" % [wie, g])
			waar(Praten.GEBAAR.has(g), "%s: en hij doet er iets bij" % g)

## Zoals het nu is: verhaal 2 is uit, en 11 is er nog niet. De deur blijft die van verhaal 2, met het bordje van het eerste.
func test_zolang_het_er_niet_is() -> void:
	await _deur([])
	gelijk([h.scherm._bord.woord, h.scherm._bordje.woord], ["toet", "baab"], "de deur van verhaal 2, en het bordje van het eerste")
	gelijk([Hoofd.verhaal_nu(), Hoofd.achter_de_deur()], [2, 6], "hij gaat weer naar het begin van verhaal 2")
	waar(h.scherm.get_node_or_null("raam11") == null, "en er is geen raampje van 11")
	await _klaar()

## En straks: dan staat het derde op de deur. Op het bordje staat steeds het volgende, en na drie tikken is het rond.
func test_drie_verhalen() -> void:
	await _deur([11])
	gelijk([h.scherm._verhaal, h.scherm._bord.woord, h.scherm._bordje.woord, Hoofd.achter_de_deur()], [3, "kitaab", "baab", 11], "verhaal 2 is uit")
	waar(h.scherm.get_node_or_null("raam11") != null and h.scherm.get_node_or_null("raam15") != null, "met zijn eigen vijf raampjes")
	for q: Array in [["baab", "toet"], ["toet", "kitaab"], ["kitaab", "baab"]]:
		_tik_midden(h.scherm.get_node("ander_verhaal"))
		await _s(0.4)
		gelijk([h.scherm._bord.woord, h.scherm._bordje.woord], q, "een tik verder")
	await _klaar()

func _deur(er: Array) -> void:
	for nr in range(11, 16): Hoofd.boek[nr] = "res://tests/nep/hoofdstuk2.gd" if nr in er else NOG_NIET
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
	Staat.gegevens.merge({"klaar": range(1, 11), "hoofdstuk": 11}, true)
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}
