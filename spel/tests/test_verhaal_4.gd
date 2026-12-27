# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Past alles van verhaal 4 in elkaar? Elk bord heeft alles wat het spel ervan moet weten, wie er praat is bekend, en het begin van elk hoofdstukje klopt met wat het kind daarvoor las.
## En zolang er nog geen hoofdstuk16.gd is merkt een kind er niets van: geen deur, geen bordje, en geen raampjes.

const NOG_NIET := "res://tests/nep/nog_niet.gd"
const LETTERS := ["sjien", "thaa", "zaaj", "haa"]
## Wat het kind in verhaal 4 op een bord tegenkomt (docs/VERHAAL-4.md, "Borden met Arabisch"), met de hokjes eronder.
const BORDEN := {"sjaaj": "sjaa j", "sjams": "sja m s", "boem": "boe m", "thoem": "thoe m", "nawm": "na w m", "jawm": "ja w m", "kathier": "ka thie r", "kabier": "ka bie r", "doebb": "doe bb", "mawz": "ma w z", "lawz": "la w z",
	"karaz": "ka ra z", "zajtoen": "za j toe n", "soekkar": "soe kka r", "zajn": "za j n", "thiejaab": "thie jaa b", "hoenaa": "hoe naa", "hoewa": "hoe wa", "hieja": "hie ja", "hirr": "hi rr", "nahr": "na h r", "doekkaan": "doe kkaa n"}
const TWEE := {"anaa_hoenaa": ["anaa", "hoenaa"], "man_hoewa": ["man", "hoewa"], "hoewa_hirr": ["hoewa", "hirr"]}
## Wat de dieren zeggen, en wie.
const GROETEN := {"beer": ["man_anta", "man_anti", "sjoekran"], "wasbeer": ["marhaban", "wa_anta", "wa_anti"], "nabil": ["sabaahoe_n_noer", "sjoekran"], "baba": ["sabaahoe_l_chajr", "jaa_salaam", "man_hoewa", "toesbihoena_alaa_chajr"], "rana": ["anaa_hoenaa", "man_hoewa"]}

func test_elk_bord() -> void:
	for id: String in BORDEN:
		var w := Woorden.woord(id)
		waar(w.get("leesbaar", false), id + " is een leeswoord")
		if w.is_empty(): continue
		gelijk(w["hokjes"].map(func(h: Dictionary) -> String: return h["tekst"]), Array(BORDEN[id].split(" ")), id + ": de hokjes")
		for l: Dictionary in w["letters"]:
			waar(not Woorden.letter(l["wie"]).is_empty(), "%s: de letter %s is bekend" % [id, l["wie"]])
			for k: String in [l["klinker"], l.get("erbij", "")]: waar(k == "" or k in Staat.TEKENS, "%s: het teken %s is bekend" % [id, k])
	for l: String in LETTERS: waar(not Woorden.letter(l).is_empty(), l + " is een letter van het spel")
	gelijk(["doebb", "soekkar", "doekkaan", "hirr"].map(func(id: String) -> Array: return Woorden.woord(id)["letters"].filter(func(l: Dictionary) -> bool: return l["klinker"] == "dubbel").map(func(l: Dictionary) -> Array: return [l["wie"], l.get("erbij", "")])),
		[[["baa", ""]], [["kaaf", "streepje"]], [["kaaf", "streepje"]], [["raa", ""]]], "op wie het dubbel-teken staat, en wat er bovenop zit")
	gelijk([Woorden.woord("thiejaab")["hokjes"][0]["klank"], Woorden.woord("hieja")["hokjes"][0]["klank"], Woorden.woord("kathier")["hokjes"][1]["klank"]], ["stuk_thi", "stuk_hi", "stuk_thie"], "een korte ie is een andere opname dan een lange")

func test_twee_woorden_op_een_bord() -> void:
	for id: String in TWEE: gelijk(Woorden.woord(id).get("woorden", []).map(func(q: Dictionary) -> String: return q["woord"]), TWEE[id], id)

func test_wie_er_praat() -> void:
	for wie: String in GROETEN:
		waar(PratendPortret.figuren.has(wie), wie + " heeft een naam")
		for g: String in GROETEN[wie]:
			waar(not Woorden.groet(g).is_empty(), "%s: de groet %s staat in GROETEN.md" % [wie, g])
			waar(Praten.GEBAAR.has(g), "%s: en hij doet er iets bij" % g)

## Wat het kind volgens Staat.LEEST in een hoofdstukje leest is een bord dat er dan mag zijn: alleen letters en tekens die het aan het eind ervan kent.
func test_wat_het_leest_kan_het_lezen() -> void:
	for nr in range(16, 21):
		var na: Dictionary = Staat.BEGIN[mini(nr + 1, Staat.BEGIN.size())]
		for id: String in Staat.LEEST[nr]:
			waar(Woorden.woord(id).get("leesbaar", false), "%d: %s is een leeswoord" % [nr, id])
			for l: Dictionary in Woorden.woord(id).get("letters", []):
				waar(l["wie"] in na["thuis"], "%d: in %s staat %s, en die kent het kind dan" % [nr, id, l["wie"]])
				for k: String in [l["klinker"], l.get("erbij", "")]: waar(k == "" or k in na["tekens"], "%d: op %s staat het teken %s, en dat kent het kind dan" % [nr, id, k])

## Op de knikkerbaan kiest het kind zelf twee letters. Welke er naast elkaar mogen staat in woorden.json; waarom een paar er niet bij staat weet alleen gereedschap/woorden (arabisch_proef.py).
func test_twee_letters_op_de_knikkerbaan() -> void:
	gelijk([["zaaj", "alif"], ["baa", "raa"], ["haa", "haa"], ["zaaj", "baa"], ["baa", "zaaj"], ["sjien", "raa"], ["sjien", "zaaj"]].map(func(q: Array) -> bool: return Woorden.mag_naast(q[0], q[1])), [true, true, true, false, false, false, false], "wie er naast wie mag")
	for l: String in Staat.BEGIN[20]["thuis"]: waar(Staat.BEGIN[20]["thuis"].any(func(q: String) -> bool: return Woorden.mag_naast(l, q)), "naast %s mag er iemand" % l)
	waar(not Woorden.mag_naast("marboeta", "baa"), "een letter die alleen achteraan kan hoort er niet op")

## Zoals het nu is: verhaal 3 is uit, en 16 is er nog niet. De deur blijft die van verhaal 3.
func test_zolang_het_er_niet_is() -> void:
	await _deur([])
	gelijk([h.scherm._bord.woord, h.scherm._bordje.woord], ["kitaab", "baab"], "de deur van verhaal 3, en het bordje van het eerste")
	gelijk([Hoofd.verhaal_nu(), Hoofd.achter_de_deur()], [3, 11], "hij gaat weer naar het begin van verhaal 3")
	waar(h.scherm.get_node_or_null("raam16") == null, "en er is geen raampje van 16")
	await _klaar()

## En straks: dan staat het vierde op de deur, en is het na vier tikken op het bordje rond.
func test_vier_verhalen() -> void:
	await _deur([16])
	gelijk([h.scherm._verhaal, h.scherm._bord.woord, h.scherm._bordje.woord, Hoofd.achter_de_deur()], [4, "sjams", "baab", 16], "verhaal 3 is uit")
	waar(h.scherm.get_node_or_null("raam16") != null and h.scherm.get_node_or_null("raam20") != null, "met zijn eigen vijf raampjes")
	for q: Array in [["baab", "toet"], ["toet", "kitaab"], ["kitaab", "sjams"], ["sjams", "baab"]]:
		_tik_midden(h.scherm.get_node("ander_verhaal"))
		await _s(0.4)
		gelijk([h.scherm._bord.woord, h.scherm._bordje.woord], q, "een tik verder")
	await _klaar()

## Een kind dat hoofdstukje 1 tot en met 15 speelt wacht nooit op het pakket van verhaal 4: dat komt als laatste, en alleen 16 en verder vragen erom.
func test_niemand_wacht_op_het_vijfde_pakket() -> void:
	Straks.pakketten = [[2, 3, 4, 5], [6, 7, 8, 9, 10], [11, 12, 13, 14, 15], [16]]
	Straks.open = {0: true, 1: true, 2: true}
	Straks.weg = false
	for nr in range(2, 16): waar(Straks.open.has(Straks.pakket_van(nr)) and await Straks.kom(nr), "%d is er zonder het laatste" % nr)
	gelijk([Straks.pakket_van(16), Straks.heeft(16), Straks.heeft(17)], [3, true, false], "16 zit in het vijfde pakket (index.pck telt niet mee), en 17 is er nog niet")
	Straks.pakketten = []
	Straks.open = {}

## Wat hoofd.gd voor dit verhaal klaarzet is er, of het hoort bij een plek of een spelstuk dat nog gebouwd wordt.
const KOMT_NOG := ["res://plekken/strandpoort/strandpoort.gd"]
func test_wat_er_klaargezet_wordt() -> void:
	for pad: String in Hoofd.VERHAAL_4: waar(ResourceLoader.exists(pad) or pad in KOMT_NOG, "%s is er" % pad)

func _deur(er: Array) -> void:
	for nr in range(16, 36): Hoofd.boek[nr] = "res://tests/nep/hoofdstuk2.gd" if nr in er else NOG_NIET
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
	Staat.gegevens.merge({"klaar": range(1, 16), "hoofdstuk": 16}, true)
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}
