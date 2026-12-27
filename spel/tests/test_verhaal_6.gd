# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Past alles van verhaal 6 in elkaar? Net als test_verhaal_5.gd: de borden, Ajn en het hikje, de an-streepjes, wie er praat, wat het kind wanneer leest, de deur, en dat niemand op het zevende pakket wacht.

const NOG_NIET := "res://tests/nep/nog_niet.gd"
const LETTERS := ["haa_dik", "qaaf", "ajn", "ghajn", "hamza"]
## Wat het kind in verhaal 6 op een bord tegenkomt (docs/VERHAAL-6.md, "Borden met Arabisch"), met de hokjes eronder.
const BORDEN := {"bahr": "ba h r", "nachl": "na ch l", "nahl": "na h l", "nahnoe": "na h noe", "nahnoe_hoenaa": "na h noe hoe naa", "sjoekran": "sjoe k ran", "laqlaq": "la q la q", "qaarib": "qaa ri b", "qalb": "qa l b", "kalb": "ka l b",
	"qamar": "qa ma r", "djabal": "dja ba l", "habl": "ha b l", "fataha": "fa ta ha", "miftaah": "mi f taa h", "ajn_oog": "'a j n", "hoet": "hoe t", "ma_a": "ma 'a", "ghajm": "gha j m", "ghanam": "gha na m", "samaa": "sa maa '", "oessj": "'oe ssj",
	"maa_hamza": "maa '", "djaa_a": "djaa 'a", "marhaban": "ma r ha ban"}
const GROETEN := {"ooievaar": ["sjoekran", "hajjaa"], "baba": ["sabaahoe_l_chajr", "jaa_salaam", "toesbihoena_alaa_chajr", "manaara"], "nabil": ["marhaban"]}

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
			gelijk(Schrift.zegt_hier(w, i) == "", i > 0 and w["letters"][i - 1]["klinker"] == "anstreepjes", "%s: alleen de Alif achter de an-streepjes zegt niets (%s)" % [id, l["wie"]])
			waar(Schrijver.bron().has("%s_%s" % [l["wie"], l["vorm"]]), "%s: van %s %s zijn er streken" % [id, l["wie"], l["vorm"]])
	for l: String in LETTERS: waar(not Woorden.letter(l).is_empty(), l + " is een letter van het spel")
	for id: String in Woorden.bron()["woorden"]: gelijk(Woorden.id(Woorden.woord(id)), id, "elk woord weet hoe het heet")
	waar(not Staat.LEEST.keys().any(func(nr: int) -> bool: return nr < 31 and "boerdj" in Staat.LEEST[nr]), "de deur van de toren leest het kind pas in verhaal 7")

## In een hokje en in de ballon staat voor allebei een haakje, bij Ajn een dik; in de naam van een opname kan dat niet.
func test_ajn_en_het_hikje() -> void:
	gelijk(["klank_ajn", "klank_hamza", "stuk_a_ajn", "stuk_a_hamza", "stuk_oeoe_ajn", "stuk_ha_dik", "woord_ma_a", "woord_ajn_oog", "woord_man_anta", "naam_ajn"].map(func(q: String) -> String: return Woorden.zo_zeg_je(q)),
		["'", "'", "'a", "'a", "'oe", "ha", "ma'a", "'ajn", "man anta", "ajn"], "wat er in de ballon staat")
	gelijk([Woorden.woord("ma_a")["hokjes"][1]["dik"], Woorden.woord("djaa_a")["hokjes"][1]["dik"]], [true, false], "dik bij Ajn, dun bij het vogeltje")
	gelijk([Woorden.naam_van("naam_hamza"), Woorden.naam_van("naam_baa")], ["klank_hamza", "naam_baa"], "het vogeltje heeft geen naam: dat hikt")

## De toeter vraagt dezelfde opnames als de borden: een dikke letter klinkt anders dan zijn dunne broer.
func test_op_de_toeter() -> void:
	gelijk([["haa_dik", false, "streepje"], ["haa_dik", true, "krul"], ["haa", false, "streepje"], ["ajn", false, "streepje"], ["ajn", true, "streepje"], ["qaaf", true, "streepje"], ["ghajn", false, "streepje"], ["raa", false, "anstreepjes"], ["haa_dik", false, "rondje"]].map(func(q: Array) -> Array:
		var h: Dictionary = Schrift.klank(q[0], q[1], q[2])["hokjes"][0]
		return [h["tekst"], h["klank"], h["dik"]]),
		[["ha", "stuk_ha_dik", true], ["hoe", "stuk_hoeoe_dik", true], ["ha", "stuk_ha", false], ["'a", "stuk_a_ajn", true], ["'aa", "stuk_aa_ajn", true], ["qaa", "stuk_qaa", false], ["gha", "stuk_gha", false], ["ran", "stuk_ran", false], ["h", "klank_haa_dik", true]], "wat de toeter zegt")

## Achter de an-streepjes staat een Alif die niets zegt: hij maakt niets lang, en wie erop tikt hoort zijn naam. Het kind kent ze op de toeter; het vogeltje alleen is daar geen teken.
func test_de_an_streepjes() -> void:
	for q: Array in [["sjoekran", 2, "stuk_ran"], ["marhaban", 3, "stuk_ban"]]:
		var w := Woorden.woord(q[0])
		gelijk([Schrift.klinker(w, q[1]), w["letters"][q[1]]["zegt"], w["letters"][q[1] + 1]["zegt"], w["hokjes"][-1]["letters"]], ["anstreepjes", q[2], "naam_alif", [q[1], q[1] + 1]], q[0])
	Staat.begin_van(30)
	var ken: Array = Bordwerk.new(Regie.new()).kent_tekens()
	waar("anstreepjes" in ken and "hamza" in Staat.tekens() and not "hamza" in ken, "wat het kind in de nacht kent: %s" % [ken])

func test_wie_er_praat() -> void:
	gelijk([PratendPortret.figuren["ooievaar"]["naam"], PratendPortret.figuren["ooievaar@kriebel"]["naam"]], ["Qamar", "de ooievaar"], "eerst weet het kind nog niet hoe ze heet")
	for wie: String in GROETEN:
		waar(PratendPortret.figuren.has(wie), wie + " heeft een naam")
		for g: String in GROETEN[wie]:
			waar(not Woorden.groet(g).is_empty(), "%s: de groet %s staat in GROETEN.md" % [wie, g])
			waar(Praten.GEBAAR.has(g), "%s: en hij doet er iets bij" % g)

## Wat het kind volgens Staat.LEEST in een hoofdstukje leest is een bord dat er dan mag zijn: alleen letters en tekens die het aan het eind ervan kent. En het oor kent elk woord.
func test_wat_het_leest_kan_het_lezen() -> void:
	var oor := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../oor/kaartjes.json"))
	var kaart: Dictionary = JSON.parse_string(oor)["kaart"]
	for nr in range(26, 31):
		var na: Dictionary = Staat.BEGIN[mini(nr + 1, Staat.BEGIN.size())]
		for id: String in Staat.LEEST[nr] + (["kalb"] if nr == 27 else []):
			waar(Woorden.woord(id).get("leesbaar", false), "%d: %s is een leeswoord" % [nr, id])
			waar(kaart.has("woord_" + id), "%d: het oor kent %s" % [nr, id])
			for l: Dictionary in Woorden.woord(id).get("letters", []):
				waar(l["wie"] in na["thuis"] + na["tekens"], "%d: in %s staat %s, en die kent het kind dan" % [nr, id, l["wie"]])
				for k: String in [l["klinker"], l.get("erbij", "")]: waar(k == "" or k in na["tekens"], "%d: op %s staat het teken %s, en dat kent het kind dan" % [nr, id, k])
	var leest: Array = range(26, 31).reduce(func(uit: Array, nr: int) -> Array: return uit + Staat.LEEST[nr], [])
	gelijk(BORDEN.keys().filter(func(id: String) -> bool: return not id in leest), ["nahnoe", "kalb", "qamar", "djabal", "miftaah", "hoet"], "en verder leest het elk bord een keer. (djabal kent het al, kalb is de andere keus, en de rest zegt zichzelf)")
	for l: String in ["haa_dik", "qaaf", "ajn", "ghajn"]: waar(kaart.has("naam_" + l), "het oor kent de naam " + l)

## Zolang 26 er niet is blijft de deur die van het verhaal ervoor. En straks staat het zesde erop, en is het na zes tikken op het bordje rond.
func test_zolang_het_er_niet_is() -> void:
	await _deur([16, 21])
	gelijk([Hoofd.verhaal_nu(), h.scherm._bord.woord], [5, "choebz"], "de deur van verhaal 5")
	waar(h.scherm.get_node_or_null("raam26") == null, "en er is geen raampje van 26")
	await _klaar()

func test_zes_verhalen() -> void:
	await _deur([16, 21, 26])
	gelijk([h.scherm._verhaal, h.scherm._bord.woord, h.scherm._bordje.woord, Hoofd.achter_de_deur()], [6, "bahr", "baab", 26], "verhaal 5 is uit")
	waar(h.scherm.get_node_or_null("raam26") != null and h.scherm.get_node_or_null("raam30") != null, "met zijn eigen vijf raampjes")
	for q: Array in [["baab", "toet"], ["toet", "kitaab"], ["kitaab", "sjams"], ["sjams", "choebz"], ["choebz", "bahr"], ["bahr", "baab"]]:
		_tik_midden(h.scherm.get_node("ander_verhaal"))
		await _s(0.4)
		gelijk([h.scherm._bord.woord, h.scherm._bordje.woord], q, "een tik verder")
	await _klaar()

func test_niemand_wacht_op_het_zevende_pakket() -> void:
	Straks.pakketten = [[2, 3, 4, 5], [6, 7, 8, 9, 10], [11, 12, 13, 14, 15], [16, 17, 18, 19, 20], [21, 22, 23, 24, 25], [26]]
	Straks.open = {0: true, 1: true, 2: true, 3: true, 4: true}
	Straks.weg = false
	for nr in range(2, 26): waar(Straks.open.has(Straks.pakket_van(nr)) and await Straks.kom(nr), "%d is er zonder het laatste" % nr)
	gelijk([Straks.pakket_van(26), Straks.heeft(26), Straks.heeft(27)], [5, true, false], "26 zit in het zevende pakket (index.pck telt niet mee), en 27 is er nog niet")
	Straks.pakketten = []
	Straks.open = {}

## Wat hoofd.gd voor dit verhaal klaarzet is er, of het hoort bij een plek of een spelstuk dat nog gebouwd wordt. Is het er, haal het dan hier weg.
const KOMT_NOG := ["res://plekken/zeepoort/zeepoort.gd", "res://plekken/steiger/steiger.gd", "res://plekken/zee/zee.gd", "res://plekken/plein/pleinavond.gd", "res://plekken/kade/kadenacht6.gd", "res://kern/regie/zeespel.gd", "res://kern/regie/schelpen.gd", "res://kern/regie/sleep.gd", "res://kern/regie/straal.gd"]
func test_wat_er_klaargezet_wordt() -> void:
	for pad: String in Hoofd.VERHAAL_6: waar(ResourceLoader.exists(pad) or pad in KOMT_NOG, "%s is er" % pad)

func _deur(er: Array) -> void:
	for nr in range(16, 36): Hoofd.boek[nr] = "res://tests/nep/hoofdstuk2.gd" if nr in er else NOG_NIET
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
	Staat.gegevens.merge({"klaar": range(1, er.max() if er.size() > 2 else 26), "hoofdstuk": 26}, true)
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}

## Wat de Arabische stem in een zin zegt is een opname die er kan zijn: nooit met een haakje in zijn naam, en een woord is er een uit woorden.json.
func test_elke_opname_in_een_zin() -> void:
	for id: String in Zinnen.alle():
		if not Zinnen.alle()[id] is Dictionary: continue
		for d: Array in Zinnen.stukken(str(Zinnen.van(id).get("tekst", ""))):
			if d[0] != "ar": continue
			waar(not "'" in str(d[1]), "%s: er staat een haakje in %s" % [id, d[1]])
			if str(d[1]).begins_with("woord_"): waar(not Woorden.woord(Woorden.wie(d[1])).is_empty() or Zinnen.is_er("ar/" + str(d[1])), "%s: %s is een woord" % [id, d[1]])
