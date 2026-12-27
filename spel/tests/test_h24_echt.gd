# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 24 in echte tijd, met een vinger op het glas: van marhaban tot het potje gouden verf dat gloeit.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(24)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	var lichtjes := {}                 # stond de pet er nog toen Faa er al was?
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		if r_.op_plek() and is_instance_valid(r_.figuur) and r_.figuur.letter == "faa": lichtjes[r_.wereld.ding("pet")["naam"]] = true
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat or is_instance_valid(r_.groot) else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 80.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(lichtjes, {"niets": true}, "Faa heeft een lichtje, en niet ook nog de pet erboven")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[24], {}], "uit")
	gelijk(["raambord", "vlagbrood", "kist", "rolbrood"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["raambord#licht", "vlagbrood#kaal", "niets", "niets"], "het bordje geeft licht, het vlaggetje is uit het brood, en Nabil draagt de kist")
	gelijk(r.reis.dieren["bakker"]["plaat"], "bakker@vlag", "het zit in haar muts")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["chaa", "djiem", "dhaal", "faa"], "aan het eind zwaaien de letters van dit verhaal")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("faa"), h.regie.wereld.ding("kist")["naam"]], [24, Staat.BEGIN[24]["tas"], false, "kist#dicht"], "het begint weer vooraan, zonder Faa, en de kist is weer dicht")
	await _eind()

const TOT_DE_BAKPLAAT := {"af": ["begin", "dhaal", "lekker"], "plek": "bakkerij", "dicht": {"bakker": []}, "dieren": {"bakker": {"plek": "bakkerij", "staplek": "bakker"}}}

## Strooit het kind niets, dan doet de bakker het na tien tellen, en komt er een krab uit. Het verhaal wacht op geen enkel antwoord.
func test_strooien_hoeft_niet() -> void:
	_met_microfoon("goed")
	await _in(24, TOT_DE_BAKPLAAT)
	var r: Regie = h.regie
	var kwam := {}
	var begon := tijd
	await _wacht(func() -> bool:
		if is_instance_valid(r.groot) and r.groot is StrooiVlak: for b: Node2D in r.groot._plank: kwam[b.get_meta("wie", "")] = true
		return r.is_af("strooien"), "het verhaal gaat vanzelf verder")
	waar("krab" in kwam, "er kwam een krab uit de oven: %s" % [kwam.keys()])
	waar(tijd - begon < 60.0, "en het duurde niet lang: %.0f tellen" % (tijd - begon))
	await _eind()

## Schrijft het kind eerst alleen het rondje, dan is dat Haa. Hij blijft staan, en Stip vraagt om twee lichtjes.
func test_alleen_het_rondje() -> void:
	_met_microfoon("goed")
	await _in(24, {"af": ["begin", "dhaal", "lekker", "strooien", "fff", "kist", "pet", "slurf", "faa", "bord", "fie", "fiel", "moe"], "plek": "bakkerij", "dicht": {"bakker": []}, "thuis": Staat.BEGIN[25]["thuis"],
		"beelden": {"bakkerij/rolbrood": ["rolbrood#rond", false]}, "dieren": {"bakker": {"plek": "bakkerij", "staplek": "bakker"}, "nabil": {"plek": "bakkerij", "staplek": "nabil", "plaat": "nabil"}}})
	var r: Regie = h.regie
	if await _tot("slaapt", "schrijf"):
		await _s(3.0)
		_schrijf(r.vlak)
		if await _wacht(func() -> bool: return "nog_twee_lichtjes_erboven" in zinnen, "Stip vraagt om de lichtjes"): waar(r._wacht["soort"] == "schrijf", "het rondje staat er nog, en wacht")
	await _tot("klaar")
	await _eind()
