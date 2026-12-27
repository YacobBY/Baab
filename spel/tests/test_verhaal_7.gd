# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Past alles van verhaal 7 in elkaar? Net als test_verhaal_6.gd: de borden, de dikke letters, Jaa zonder lichtjes, wie er praat, wat het kind wanneer leest, de deur, en dat niemand op het achtste pakket wacht.

const NOG_NIET := "res://tests/nep/nog_niet.gd"
const LETTERS := ["saad", "taa_dik", "dhaa_dik", "daad", "jaa_kaal"]
const DUN := {"saad": "sien", "taa_dik": "taa", "dhaa_dik": "dhaal", "daad": "daal"}
## Wat het kind in verhaal 7 op een bord tegenkomt (docs/VERHAAL-7.md, "Borden met Arabisch"), met de hokjes eronder.
const BORDEN := {"boerdj": "boe r dj", "sajf": "sa j f", "saabir": "saa bi r", "matar": "ma ta r", "qitt": "qi tt", "tabl": "ta b l", "naddhaara": "na ddhaa ra", "alaa": "'a laa", "halwaa": "ha l waa", "dhill": "dhi ll", "dhaafir": "dhaa fi r",
	"chatt": "cha tt", "ilaa": "i laa", "noeqta": "noe q ta", "daw": "da w '", "dajf": "da j f", "ard": "a r d", "toesbihoena": "toe s bi hoe na", "misbaah": "mi s baa h", "alaa_chajr": "'a laa cha j r"}
const GROETEN := {"wachter": ["marhaban", "anaa_haaris", "sjoekran", "man_anti", "daw"], "baba": ["toesbihoena", "wa_anta_bichajr", "wa_anti_bichajr"], "nabil": ["sabaahoe_l_chajr"]}

func test_elk_bord() -> void:
	for id: String in BORDEN:
		var w := Woorden.woord(id)
		waar(w.get("leesbaar", false), id + " is een leeswoord")
		if w.is_empty(): continue
		gelijk([Woorden.id(w), w["hokjes"].map(func(h: Dictionary) -> String: return h["tekst"])], [id, Array(BORDEN[id].split(" "))], id + ": hoe het heet, en de hokjes")
		for i: int in w["letters"].size():
			var l: Dictionary = w["letters"][i]
			waar(not Woorden.letter(l["wie"]).is_empty(), "%s: de letter %s is bekend" % [id, l["wie"]])
			for k: String in [l["klinker"], l.get("erbij", "")]: waar(k == "" or k in Staat.TEKENS, "%s: het teken %s is bekend" % [id, k])
			gelijk(Schrift.zegt_hier(w, i) == "", l["wie"] == "marboeta", "%s: alleen de opgerolde Taa zegt niets (%s)" % [id, l["wie"]])
			waar(Schrijver.bron().has("%s_%s" % [l["wie"], l["vorm"]]), "%s: van %s %s zijn er streken" % [id, l["wie"], l["vorm"]])
	for l: String in LETTERS: waar(not Woorden.letter(l).is_empty(), l + " is een letter van het spel")

## In het hokje staat een dikke letter met dezelfde letters als zijn dunne broer, maar dik, en zijn opname is een andere. In de ballon staat hij ook dik: zijn naam, zijn klank en zijn stukjes.
func test_dik_en_dun() -> void:
	for l: String in DUN:
		var h: Array = [l, DUN[l]].map(func(q: String) -> Dictionary: return Schrift.klank(q, true, "streepje")["hokjes"][0])
		gelijk([h[0]["tekst"], h[0]["dik"], h[1]["dik"], h[0]["klank"]], [h[1]["tekst"], true, false, h[1]["klank"] + "_dik"], "%s en %s op de toeter" % [l, DUN[l]])
		gelijk(["naam_" + l, "klank_" + l, h[0]["klank"], "naam_" + DUN[l], "klank_" + DUN[l], h[1]["klank"]].map(Woorden.dik), [true, true, true, false, false, false], l + " in de ballon")
		waar(FileAccess.file_exists("res://geluid/letter_%s.ogg" % l) or ResourceLoader.exists("res://geluid/letter_%s.ogg" % l), l + " heeft een toon")
	gelijk(["naam_ajn", "klank_ajn", "stuk_a_ajn", "naam_haa_dik", "stuk_a_hamza", "woord_daw", "stuk_ba"].map(Woorden.dik), [false, true, true, true, false, false, false], "en verder zoals het was")
	gelijk(["naam_dhaa_dik", "klank_dhaa_dik", "stuk_ddhaa_dik", "stuk_tt_dik", "woord_naddhaara", "woord_daw", "woord_alaa"].map(func(q: String) -> String: return Woorden.zo_zeg_je(q)), ["dhaa", "dh", "ddhaa", "tt", "naddhaara", "daw'", "'alaa"], "Zaa is de dikke broer van Dhaal: dh, en geen z")

## Hij heet Jaa en zegt aa: daar zijn geen nieuwe opnames voor, en hij staat niet bij de achtentwintig. Op de toeter past hij niet: het is een letter die alleen achteraan kan.
func test_jaa_zonder_lichtjes() -> void:
	gelijk(["naam_jaa_kaal", "klank_jaa_kaal", "naam_jaa", "naam_hamza"].map(Woorden.naam_van), ["naam_jaa", "klank_alif", "naam_jaa", "klank_hamza"], "welke opname er klinkt")
	for q: Array in [["alaa", "eind"], ["ilaa", "eind"], ["halwaa", "los"]]:
		var l: Dictionary = Woorden.woord(q[0])["letters"][-1]
		gelijk([l["wie"], l["vorm"], l["zegt"], l["tekst"]], ["jaa_kaal", q[1], "klank_alif", "aa"], q[0])
	Staat.begin_van(35)
	gelijk([Staat.gegevens["thuis"].size(), "jaa_kaal" in Staat.gegevens["thuis"], "jaa_kaal" in Staat.tekens(), "jaa_kaal" in Bordwerk.new(Regie.new()).kent_tekens()], [28, false, true, false], "op de laatste avond zijn alle achtentwintig thuis, en Jaa zonder lichtjes is er geen van")
	gelijk(Woorden.woord("ilaa")["letters"][0], {"wie": "alif", "vorm": "los", "van": 0.0, "tot": 1.0, "zegt": "stuk_i", "tekst": "i", "klinker": "istreepje"}, "met het vogeltje onder zich is Alif gewoon Alif")

## De torendeur: geen enkel hokje, tot het kind om hulp vraagt.
func test_een_bord_zonder_hokjes() -> void:
	await hoofd()
	Hoofd.rust = false
	var b := Bord.new()
	b.size = Vector2(336, 260)
	_vp.add_child(b)
	b.zet("boerdj", ["goud", "goud", "goud"])
	b.zonder_hokjes()
	gelijk(b.toon_hokjes, false, "het kind leest zelf")
	await b.wijs_rij(0.01)
	gelijk(b.toon_hokjes, false, "ook als de letters een voor een oplichten")
	b.lees_voor(["stukjes"])
	gelijk(b.toon_hokjes, true, "leest het bord voor, dan hangen ze er weer")
	b.stop_voorlezen()
	b.zonder_hokjes()
	b.zet("sajf", ["goud", "goud", "goud"])
	gelijk(b.toon_hokjes, true, "en op een ander bord ook")
	b.free()
	ruim_op()

## De dikke Taa nooit vlak voor Haa, Sien of Sjien: zo beginnen hoofdstukken van de Koran.
func test_wie_er_naast_wie_mag() -> void:
	gelijk([["taa_dik", "haa"], ["taa_dik", "sien"], ["taa_dik", "sjien"], ["haa", "taa_dik"], ["sien", "taa_dik"], ["saad", "daad"], ["dhaa_dik", "haa"]].map(func(q: Array) -> bool: return Woorden.mag_naast(q[0], q[1])), [false, false, false, true, true, true, true], "op de knikkerbaan")

func test_wie_er_praat() -> void:
	gelijk([PratendPortret.figuren["wachter"]["naam"], PratendPortret.figuren["oma"]["naam"]], ["de wachter", "oma"], "hij heeft geen andere naam")
	for wie: String in GROETEN:
		waar(PratendPortret.figuren.has(wie), wie + " heeft een naam")
		for g: String in GROETEN[wie]:
			waar(not Woorden.groet(g).is_empty(), "%s: de groet %s staat in GROETEN.md" % [wie, g])
			waar(Praten.GEBAAR.has(g), "%s: en hij doet er iets bij" % g)

## Wat het kind volgens Staat.LEEST in een hoofdstukje leest is een bord dat er dan mag zijn: alleen letters en tekens die het aan het eind ervan kent. En het oor kent elk woord.
func test_wat_het_leest_kan_het_lezen() -> void:
	var oor := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../oor/kaartjes.json"))
	var kaart: Dictionary = JSON.parse_string(oor)["kaart"]
	for nr in range(31, 36):
		var na: Dictionary = Staat.BEGIN[mini(nr + 1, Staat.BEGIN.size())]
		for id: String in Staat.LEEST[nr]:
			waar(Woorden.woord(id).get("leesbaar", false), "%d: %s is een leeswoord" % [nr, id])
			waar(kaart.has("woord_" + id), "%d: het oor kent %s" % [nr, id])
			for l: Dictionary in Woorden.woord(id).get("letters", []):
				waar(l["wie"] in na["thuis"] + na["tekens"], "%d: in %s staat %s, en die kent het kind dan" % [nr, id, l["wie"]])
				for k: String in [l["klinker"], l.get("erbij", "")]: waar(k == "" or k in na["tekens"], "%d: op %s staat het teken %s, en dat kent het kind dan" % [nr, id, k])
	var leest: Array = range(31, 36).reduce(func(uit: Array, nr: int) -> Array: return uit + Staat.LEEST[nr], [])
	gelijk(BORDEN.keys().filter(func(id: String) -> bool: return not id in leest), ["saabir", "tabl", "dhill", "dhaafir", "dajf", "ard", "misbaah"], "en verder leest het elk bord een keer. (De rest zegt zichzelf)")
	for l: String in DUN:
		waar(kaart.has("naam_" + l), "het oor kent de naam " + l)
		waar(kaart["naam_" + DUN[l]]["zo"][0] in kaart["naam_" + l]["zo"], "%s telt bij %s als lijkt erop" % [DUN[l], l])
		waar(not kaart["naam_" + l]["naast"].keys().any(func(q: String) -> bool: return q in kaart["naam_" + DUN[l]]["zo"]), "en hij staat er niet naast")

## Zolang 31 er niet is blijft de deur die van het verhaal ervoor. En straks staat het zevende erop, en is het na zeven tikken op het bordje rond.
func test_zolang_het_er_niet_is() -> void:
	await _deur([16, 21, 26])
	gelijk([Hoofd.verhaal_nu(), h.scherm._bord.woord], [6, "bahr"], "de deur van verhaal 6")
	waar(h.scherm.get_node_or_null("raam31") == null, "en er is geen raampje van 31")
	await _klaar()

func test_zeven_verhalen() -> void:
	await _deur([16, 21, 26, 31])
	gelijk([h.scherm._verhaal, h.scherm._bord.woord, h.scherm._bordje.woord, Hoofd.achter_de_deur()], [7, "boerdj", "baab", 31], "verhaal 6 is uit")
	waar(h.scherm.get_node_or_null("raam31") != null and h.scherm.get_node_or_null("raam35") != null, "met zijn eigen vijf raampjes")
	for q: Array in [["baab", "toet"], ["toet", "kitaab"], ["kitaab", "sjams"], ["sjams", "choebz"], ["choebz", "bahr"], ["bahr", "boerdj"], ["boerdj", "baab"]]:
		_tik_midden(h.scherm.get_node("ander_verhaal"))
		await _s(0.4)
		gelijk([h.scherm._bord.woord, h.scherm._bordje.woord], q, "een tik verder")
	await _klaar()

func test_niemand_wacht_op_het_achtste_pakket() -> void:
	Straks.pakketten = [[2, 3, 4, 5], [6, 7, 8, 9, 10], [11, 12, 13, 14, 15], [16, 17, 18, 19, 20], [21, 22, 23, 24, 25], [26, 27, 28, 29, 30], [31]]
	Straks.open = {0: true, 1: true, 2: true, 3: true, 4: true, 5: true}
	Straks.weg = false
	for nr in range(2, 31): waar(Straks.open.has(Straks.pakket_van(nr)) and await Straks.kom(nr), "%d is er zonder het laatste" % nr)
	gelijk([Straks.pakket_van(31), Straks.heeft(31), Straks.heeft(32)], [6, true, false], "31 zit in het achtste pakket (index.pck telt niet mee), en 32 is er nog niet")
	Straks.pakketten = []
	Straks.open = {}

## Wat hoofd.gd voor dit verhaal klaarzet is er.
func test_wat_er_klaargezet_wordt() -> void:
	for pad: String in Hoofd.VERHAAL_7: waar(ResourceLoader.exists(pad), "%s is er" % pad)

func _deur(er: Array) -> void:
	for nr in range(16, 36): Hoofd.boek[nr] = "res://tests/nep/hoofdstuk2.gd" if nr in er else NOG_NIET
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
	Staat.gegevens.merge({"klaar": range(1, er.max() if er.size() > 3 else 31), "hoofdstuk": 31}, true)
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}
