# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Past alles van verhaal 5 in elkaar? Net als test_verhaal_4.gd: de borden, wie er praat, wat het kind wanneer leest, het deeg van het strooien, de deur, en dat niemand op het zesde pakket wacht.

const NOG_NIET := "res://tests/nep/nog_niet.gd"
const LETTERS := ["chaa", "djiem", "dhaal", "faa", "marboeta"]
const NIET_ZELF := ["alifje"]              ## het kleine Alifje springt mee met Haa: het kind schrijft het nooit, dus het staat niet in Staat.TEKENS
## Wat het kind in verhaal 5 op een bord tegenkomt (docs/VERHAAL-5.md, "Borden met Arabisch"), met de hokjes eronder. Onder hadieja staat "die", maar de i is er kort.
const BORDEN := {"choebz": "choe b z", "chajr": "cha j r", "chajra": "cha j ra", "djisr": "dji s r", "djabal": "dja ba l", "djaras": "dja ra s", "dhahaba": "dha ha ba", "dhahab": "dha ha b", "haadhaa": "haa dhaa",
	"maadhaa": "maa dhaa", "ladhiedh": "la dhie dh", "fie": "fie", "fiel": "fie l", "findjaan": "fi n djaa n", "manaara": "ma naa ra", "hadieja": "ha die ja"}
const GROETEN := {"bakker": ["sabaahoe_l_chajr", "marhaban"], "goudsmid": ["ajna_anaa", "maadhaa", "sjoekran"], "nabil": ["ladhiedh"], "baba": ["jaa_salaam", "manaara", "toesbihoena_alaa_chajr"], "rana": ["anaa_hoenaa"]}

func test_elk_bord() -> void:
	for id: String in BORDEN:
		var w := Woorden.woord(id)
		waar(w.get("leesbaar", false), id + " is een leeswoord")
		if w.is_empty(): continue
		gelijk(w["hokjes"].map(func(h: Dictionary) -> String: return h["tekst"]), Array(BORDEN[id].split(" ")), id + ": de hokjes")
		for l: Dictionary in w["letters"]:
			waar(not Woorden.letter(l["wie"]).is_empty(), "%s: de letter %s is bekend" % [id, l["wie"]])
			for k: String in [l["klinker"], l.get("erbij", "")]: waar(k == "" or k in Staat.TEKENS + NIET_ZELF, "%s: het teken %s is bekend" % [id, k])
			gelijk(Schrift.zegt_hier(w, w["letters"].find(l)) == "", l["wie"] == "marboeta", "%s: alleen de opgerolde Taa zegt niets (%s)" % [id, l["wie"]])
	for l: String in LETTERS: waar(not Woorden.letter(l).is_empty(), l + " is een letter van het spel")
	gelijk(Woorden.woord("haadhaa_dhahab")["woorden"].map(func(q: Dictionary) -> String: return q["woord"]), ["haadhaa", "dhahab"], "twee woorden op een bord")
	gelijk(["fie", "findjaan", "hadieja", "ladhiedh"].map(func(id: String) -> Array: return Woorden.woord(id)["hokjes"].map(func(h: Dictionary) -> String: return h["klank"])),
		[["stuk_fie"], ["stuk_fi", "klank_noen", "stuk_djaa", "klank_noen"], ["stuk_ha", "stuk_di", "stuk_ja"], ["stuk_la", "stuk_dhie", "klank_dhaal"]], "kort en lang zijn twee opnames")

## Hij heeft een naam, maar geen klank en geen hokje: in het hokje staat hij bij de letter voor hem. In de ballon staat zijn hele naam.
func test_de_opgerolde_taa() -> void:
	gelijk([Woorden.zo_zeg_je("naam_marboeta"), Woorden.letter("marboeta")["hokje"]], ["taa marboeta", ""], "zo heet hij")
	for id: String in ["chajra", "manaara", "hadieja"]:
		var w := Woorden.woord(id)
		gelijk([w["letters"][-1]["wie"], w["letters"][-1]["zegt"], w["hokjes"][-1]["letters"].size()], ["marboeta", "naam_marboeta", 2], id)
	Staat.begin_van(25)
	var r := Regie.new()
	waar("marboeta" in Staat.tekens() and not "marboeta" in Bordwerk.new(r).kent_tekens(), "het kind kent hem, maar op de toeter is het geen klinkerteken")

func test_een_bord_dat_zichzelf_zegt() -> void:
	var w := Woorden.woord("hibr")
	gelijk([w["leesbaar"], w["plaatje"], w["letters"].map(func(l: Dictionary) -> String: return l["wie"])], [false, "inktpot", ["haa_dik", "baa", "raa"]], "hibr leest het kind niet zelf")
	var o := Opschrift.maak("hibr", {"midden": [100, 100], "breed": 44, "hoog": 20, "helling": 0.0})
	o.wek(1)
	gelijk(o.standen, ["dof", "goud", "dof"], "maar er kan wel iemand op wakker worden")
	o.free()

## De rompen van deeg: wie het wordt zegt het puntjesoordeel dat er al is, en wat naast wat mag liggen weet alleen gereedschap/woorden (arabisch_proef.py).
func test_het_deeg() -> void:
	gelijk(Woorden.bron()["deeg"].keys(), ["kop", "sprong", "glijbaan", "boot", "hobbels", "rondje", "slurf"], "zeven vormen")
	for vorm: String in Woorden.bron()["deeg"]:
		var d := Woorden.deeg(vorm)
		for k: String in d["letters"]:
			var l := Woorden.letter(d["letters"][k])
			gelijk(k, "0" if int(l["puntjes"]) == 0 else str(l["waar"]) + str(int(l["puntjes"])), "%s met %s is %s" % [vorm, k, d["letters"][k]])
		for b: String in d["naast"]: waar(not Woorden.deeg(b).is_empty(), "%s mag naast %s" % [b, vorm])
	gelijk([["glijbaan", "sprong"], ["sprong", "kop"], ["kop", "sprong"], ["kop", "glijbaan"]].map(func(q: Array) -> bool: return q[1] in Woorden.deeg(q[0])["naast"]), [true, true, false, false], "de eerste plaat ligt van rechts naar links: glijbaan, sprong, kop")
	gelijk([["chaa", "daal"], ["chaa", "dhaal"], ["djiem", "noen"], ["djiem", "chaa"], ["dhaal", "faa"]].map(func(q: Array) -> bool: return Woorden.mag_naast(q[0], q[1])), [false, false, false, true, true], "en de broden voor het raam")

func test_wie_er_praat() -> void:
	for wie: String in GROETEN:
		waar(PratendPortret.figuren.has(wie), wie + " heeft een naam")
		for g: String in GROETEN[wie]:
			waar(not Woorden.groet(g).is_empty(), "%s: de groet %s staat in GROETEN.md" % [wie, g])
			waar(Praten.GEBAAR.has(g), "%s: en hij doet er iets bij" % g)

## Wat het kind volgens Staat.LEEST in een hoofdstukje leest is een bord dat er dan mag zijn: alleen letters en tekens die het aan het eind ervan kent.
func test_wat_het_leest_kan_het_lezen() -> void:
	for nr in range(21, 26):
		var na: Dictionary = Staat.BEGIN[mini(nr + 1, Staat.BEGIN.size())]
		for id: String in Staat.LEEST[nr]:
			waar(Woorden.woord(id).get("leesbaar", false), "%d: %s is een leeswoord" % [nr, id])
			for l: Dictionary in Woorden.woord(id).get("letters", []):
				waar(l["wie"] in na["thuis"] + na["tekens"], "%d: in %s staat %s, en die kent het kind dan" % [nr, id, l["wie"]])
				for k: String in [l["klinker"], l.get("erbij", "")]: waar(k == "" or k in na["tekens"] + NIET_ZELF, "%d: op %s staat het teken %s, en dat kent het kind dan" % [nr, id, k])

## Zoals het nu is: verhaal 3 is uit, en 16 en 21 zijn er nog niet. De deur blijft die van verhaal 3. En met 16 erbij blijft hij van verhaal 4.
func test_zolang_het_er_niet_is() -> void:
	await _deur([16])
	gelijk([Hoofd.verhaal_nu(), h.scherm._bord.woord], [4, "sjams"], "de deur van verhaal 4")
	waar(h.scherm.get_node_or_null("raam21") == null, "en er is geen raampje van 21")
	await _klaar()

## En straks: dan staat het vijfde op de deur, en is het na vijf tikken op het bordje rond.
func test_vijf_verhalen() -> void:
	await _deur([16, 21])
	gelijk([h.scherm._verhaal, h.scherm._bord.woord, h.scherm._bordje.woord, Hoofd.achter_de_deur()], [5, "choebz", "baab", 21], "verhaal 4 is uit")
	waar(h.scherm.get_node_or_null("raam21") != null and h.scherm.get_node_or_null("raam25") != null, "met zijn eigen vijf raampjes")
	for q: Array in [["baab", "toet"], ["toet", "kitaab"], ["kitaab", "sjams"], ["sjams", "choebz"], ["choebz", "baab"]]:
		_tik_midden(h.scherm.get_node("ander_verhaal"))
		await _s(0.4)
		gelijk([h.scherm._bord.woord, h.scherm._bordje.woord], q, "een tik verder")
	await _klaar()

## Een kind dat hoofdstukje 1 tot en met 20 speelt wacht nooit op het pakket van verhaal 5: dat komt als laatste, en alleen 21 en verder vragen erom.
func test_niemand_wacht_op_het_zesde_pakket() -> void:
	Straks.pakketten = [[2, 3, 4, 5], [6, 7, 8, 9, 10], [11, 12, 13, 14, 15], [16, 17, 18, 19, 20], [21]]
	Straks.open = {0: true, 1: true, 2: true, 3: true}
	Straks.weg = false
	for nr in range(2, 21): waar(Straks.open.has(Straks.pakket_van(nr)) and await Straks.kom(nr), "%d is er zonder het laatste" % nr)
	gelijk([Straks.pakket_van(21), Straks.heeft(21), Straks.heeft(22)], [4, true, false], "21 zit in het zesde pakket (index.pck telt niet mee), en 22 is er nog niet")
	Straks.pakketten = []
	Straks.open = {}

## Wat hoofd.gd voor dit verhaal klaarzet is er, of het hoort bij een plek of een spelstuk dat nog gebouwd wordt. Is het er, haal het dan hier weg.
const KOMT_NOG: Array[String] = []
func test_wat_er_klaargezet_wordt() -> void:
	for pad: String in Hoofd.VERHAAL_5: waar(ResourceLoader.exists(pad) or pad in KOMT_NOG, "%s is er" % pad)

func _deur(er: Array) -> void:
	for nr in range(16, 36): Hoofd.boek[nr] = "res://tests/nep/hoofdstuk2.gd" if nr in er else NOG_NIET
	await _begin({"kent_stip": true, "weet_van_stip": true, "zonder_mic": true, "zag_film": true})
	Staat.gegevens.merge({"klaar": range(1, 21), "hoofdstuk": 21}, true)
	h.ga("titel")
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")

func _klaar() -> void:
	await _eind()
	Hoofd.boek = {}
