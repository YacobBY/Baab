# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 19 in echte tijd, met een vinger op het glas: van "Rana riep: hier!" tot het lichtje in de toren. Het is het volste hoofdstukje van het verhaal, met zes borden om te lezen.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(19)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 120.0 and r._gespeeld < 330.0, "hoogstens vijf en een halve minuut: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[19], {}], "uit")
	gelijk(["hut", "hokje_hij", "hokje_zij", "hokjesbord", "wasbord", "hutbord", "toren"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]),
		["hut#om", "hokje_hij#open", "hokje_zij#open", "hokjesbord#licht", "wasbord#licht", "hutbord#licht", "toren#licht"], "de hut ligt om, de deurtjes staan open, en alles geeft licht")
	gelijk([r.wereld.dier("baba").plaat, r.wereld.dier("rana").plaat], ["baba@nat", "rana@zwem"], "Baba is nog nat")
	gelijk(r._opschriften.values().filter(func(o: Opschrift) -> bool: return not o.is_wakker()).map(func(o: Opschrift) -> String: return o.woord), [], "en geen letter op het strand slaapt nog")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["sjien", "thaa", "zaaj", "haa"], "aan het eind zwaaien ze alle vier")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("haa"), h.regie.wereld.ding("hut")["naam"]], [19, Staat.BEGIN[19]["tas"], false, "hut#0"], "het begint weer vooraan, zonder Haa, en de hut staat")
	await _eind()

## Doet het kind niets bij de wasmand en de ogen in de hut, dan gebeurt het na een paar tellen toch, en zegt niemand er iets van.
func test_toekijken_mag() -> void:
	for q: Array in [["boten", "mand", "kleren"], ["hier_3", "rana", "zwem"], ["wieishet", "om", "kater"], ["teen", "spetter", "avond"]]:
		_met_microfoon("goed")
		await _in(19, H19Stand.na(q[0]))
		var r: Regie = h.regie
		var wachtte := [0.0, 0.0, tijd]
		await _wacht(func() -> bool:
			wachtte[0] = wachtte[0] + minf(tijd - wachtte[2], 0.5) if r._wacht["soort"] == "tik" else 0.0
			wachtte[2] = tijd
			wachtte[1] = maxf(wachtte[1], wachtte[0])
			return r.is_af(q[1]), "%s gebeurt" % q[1])
		waar(wachtte[1] > 4.0 and wachtte[1] < 12.0, "het verhaal wachtte bij %s een paar tellen op een tik: %.1f" % [q[1], wachtte[1]])
		gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint") or z == "tik_op_mij"), [], "en niemand zei er iets van: %s" % [zinnen])
		await _eind()

## Weet het kind niet meer hoe Thaa gaat, en doet het niets, dan zegt Stip vanzelf waar het kan spieken, en daarna waar het op kan tikken: dan ligt je boekje open.
func test_een_letter_uit_het_hoofd() -> void:
	_met_microfoon("goed")
	await _in(19, H19Stand.na("mand"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "het tekenvlak"):
		zinnen.clear()
		var open := [false]
		await _wacht(func() -> bool:
			open[0] = open[0] or r.paneel.boekje_is_open()
			return "hint_tik_op_de_letter" in zinnen and open[0], "allebei de hints: %s" % [zinnen])
		gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint")), ["hint_in_je_boekje", "hint_tik_op_de_letter"], "eerst waar, dan wat")
	await _eind()
