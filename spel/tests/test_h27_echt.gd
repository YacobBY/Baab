# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 27 in echte tijd, met een vinger op het glas: van de klap tegen de mast tot het gerommel in de kist.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(27)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	var dubbel := {}                   # vier lichtjes in plaats van twee: haar sterretjes en die van Qaaf
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		var zij: Node2D = r_.wereld.dier("ooievaar") if r_.op_plek() else null
		if is_instance_valid(r_.figuur) and r_.figuur.letter == "qaaf" and r_.figuur.modulate.a > 0.98 and zij != null and zij.houding in ["rust", "duizel"]: dubbel[zij.houding] = true
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 120.0 and r._gespeeld < 420.0, "hoogstens zeven minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(dubbel, {}, "ligt Qaaf over haar heen, dan zijn haar sterretjes weg: anders telt een kind er vier")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[27], {}], "uit")
	gelijk(["boot", "paalbord", "mand", "kistdoek", "honingpot"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["boot#water_licht", "paalbord#licht", "mand#licht", "kistdoek#0", "niets"],
		"de boot ligt in het water, twee borden geven licht, en er staat iets onder een doek")
	gelijk(r.reis.dieren["ooievaar"]["staplek"], "qamar_vooraan", "Qamar gaat mee")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["haa_dik", "qaaf"], "aan het eind zwaaien de diepe Haa en Qaaf")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("qaaf"), h.regie.wereld.ding("boot")["naam"]], [27, Staat.BEGIN[27]["tas"], false, "boot#blok"], "het begint weer vooraan, zonder Qaaf, en met honing")
	await _eind()

## Doet het kind niets, dan gebeurt het na een paar tellen toch, en zegt niemand er iets van.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(27)
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return "vogel" in r.stappen, "de ooievaar kucht"): gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint")), [], "en niemand zei er iets van: %s" % [zinnen])
	await _eind()

## Hart of hond: een tik op Kaaf, en het bord fluistert kalb, met Kaaf in de gleuf; een tik op Qaaf, en het is qalb. Wat het kind schrijft staat er, en niemand zegt dat het anders moest.
func test_hart_of_hond() -> void:
	for q: Array in [["kaaf", "kalb", "hond"], ["qaaf", "qalb", "hart"]]:
		_met_microfoon("goed")
		await _in(27, H27Zwerver.gebleven("plons"))
		var r: Regie = h.regie
		if await _tot("mand", "schrijf"):
			var andere: String = "qaaf" if q[0] == "kaaf" else "kaaf"
			await _wacht(func() -> bool: return r._boven.has_node("kies_" + q[0]) and r._boven.has_node("kies_" + andere), "Kaaf en Qaaf zitten ernaast")
			await _s(0.8)
			for l: String in [andere, q[0]]:
				if r._boven.has_node("kies_" + l): _tik_midden(r._boven.get_node("kies_" + l))
				await _s(0.5)
				gelijk(Schrijver.letter(r.vlak.teken), l, "de pijlen zijn nu van " + l)
			await _s(3.0)
			if await _tot("zeil"):
				gelijk([r._opschriften["mand"].woord, Staat.heeft("mand_kalb"), r.wereld.ding("mand")["naam"]], [q[1], q[0] == "kaaf", "mand#licht"], "op de mand staat wat het kind schreef")
				waar(("%s_dat_is_een_%s" % [q[1], q[2]]) in zinnen, "en Stip zegt wat het is: %s" % [zinnen])
		await _eind()
