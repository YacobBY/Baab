# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 23 in echte tijd, met een vinger op het glas: van een winkel waar niemand is tot de pet van Nabil.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(23)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): fout("te veel dieren: %s" % [r_.wereld.dieren().keys()])
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 80.0 and r._gespeeld < 330.0, "hoogstens vijf en een halve minuut: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"], Staat.tas], [[23], {}, Staat.BEGIN[24]["tas"]], "uit, met de gouden verf in de tas")
	gelijk(["losstreepje", "goudbord", "watbord", "gat", "bal", "potje"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["niets", "goudbord#licht", "watbord#licht", "gat#kleed", "bal#weg", "niets"],
		"het streepje is weg, de borden geven licht, het gat is dicht, en de bal is van Dana")
	gelijk(r._opschriften.keys().filter(func(b: String) -> bool: return is_instance_valid(r._opschriften[b])).map(func(b: String) -> String: return r._opschriften[b].woord), ["dhahab", "haadhaa_dhahab", "maadhaa"], "wat er op de borden staat")
	gelijk(r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"]), ["goudsmid"], "de goudsmid is thuis")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("dhaal"), h.regie.wereld.ding("losstreepje")["naam"]], [23, Staat.BEGIN[23]["tas"], false, "losstreepje"], "het begint weer vooraan, zonder Dhaal, en het streepje hangt er weer")
	await _eind()

## Doet het kind niets, dan gebeurt het in de winkel, bij het streepje, de bril en het potje na een poosje toch.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(23, {"af": ["begin", "winkel", "spons", "trapje", "plons", "dana", "dhaal", "bord"], "plek": "goudsmid", "tas": Staat.BEGIN[23]["tas"] + ["spons"], "thuis": Staat.BEGIN[24]["thuis"], "beelden": {"goudsmid/trapje": ["trapje"], "goudsmid/dana": ["dana#weg"]}})
	var r: Regie = h.regie
	await _wacht(func() -> bool: return "dat_streepje_is_te_veel" in zinnen, "Stip vraagt of je veegt")
	await _s(16.0)
	await _wacht(func() -> bool: return r._wacht["soort"] in ["roep", "zelf"], "het streepje ging vanzelf weg")
	waar("fluister:dhahab:goudbord" in zinnen and "hint_het_laatste_streepje" in zinnen, "de winkel zei het nog eens, en Stip ook: %s" % [zinnen])
	gelijk(r.bord.woord if is_instance_valid(r.bord) else "", "dhahab", "en er staat goud")
	await _eind()

## Schrijft het kind alleen de sprong, dan is dat Daal. Hij blijft staan, en Stip vraagt om nog een lichtje.
func test_alleen_daal() -> void:
	_met_microfoon("goed")
	await _in(23, {"af": ["begin", "winkel", "spons", "trapje", "plons", "dana"], "plek": "goudsmid", "tas": Staat.BEGIN[23]["tas"] + ["spons"], "beelden": {"goudsmid/bal": ["bal#weg"], "goudsmid/trapje": ["trapje"], "goudsmid/dana": ["dana#weg"]}})
	var r: Regie = h.regie
	if await _tot("dhaal", "schrijf"):
		await _s(3.0)
		_schrijf(r.vlak)                                     # alleen de romp: het lichtje komt er pas bij de volgende keer bij
		if await _wacht(func() -> bool: return "hoi_daal_nog_een_lichtje" in zinnen, "Stip groet Daal"):
			waar(not Staat.is_thuis("dhaal") and r._wacht["soort"] == "schrijf", "de letter staat er nog, en wacht op zijn lichtje")
	await _tot("klaar")
	await _eind()

## Roept het kind eerst Djiem, dan is die te ver: Stip wijst eerst naar het andere, en de spons komt van Chaa.
func test_eerst_djiem() -> void:
	_met_microfoon("goed")
	Oor.antwoorden = [{"soort": "goed", "wie": "naam_djiem"}]
	await _in(23, {"af": ["begin", "winkel"], "plek": "goudsmid"})
	await _wacht(func() -> bool: return h.regie.is_af("spons"), "de spons is binnen")
	gelijk([zinnen.count("een_bootje_is_dichtbij"), "spons" in Staat.tas, h.regie.bootjes.any(func(b: Variant) -> bool: return is_instance_valid(b) and b.letter == "djiem")], [2, true, true], "ze zegt het nog eens, de spons is er, en Djiem wacht nog op zee")
	await _eind()
