# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 16 in echte tijd, met een vinger op het glas: van goedemorgen tot de zucht uit het hutje.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(16)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	var lichtjes: Array[int] = []      # zoveel lichtjes had de letter met ogen, na elkaar
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		if is_instance_valid(r_.figuur) and r_.figuur.letter == "sjien" and (lichtjes.is_empty() or lichtjes[-1] != r_.figuur.toont): lichtjes.append(r_.figuur.toont)
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 80.0 and r._gespeeld < 330.0, "hoogstens vijf en een halve minuut: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(lichtjes, [0, 1, 2, 3, -1], "eerst staat Sien er, en dan landen er een, twee, drie lichtjes")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[16], {}], "uit")
	gelijk(["strandpoort", "poortbord", "parasol", "glas", "strandparasol_0", "strandparasol_2"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["strandpoort#open", "poortbord#licht", "parasol#weg", "glas#leeg", "strandparasol_0#open", "strandparasol_2#open"],
		"de poort is open, haar bord geeft licht, en je glas is leeg")
	gelijk(r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"]), ["baba"], "Nabil is naar het strand")
	var jij: Node2D = r.wereld.dier("speler")
	var zij: Node2D = r.wereld.dier("maatje")
	waar(zij.z_index > jij.z_index and zij.voet().y < jij.voet().y - 20.0 and absf(zij.voet().x - jij.voet().x) < 16.0, "Stip zit op jouw hoofd: %s bij %s" % [zij.voet(), jij.voet()])
	waar(jij.kijkt == 0, "en jij kijkt naar het kind")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["sjien"], "aan het eind zwaait alleen Sjien: de andere zitten in je boekje")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("sjien"), h.regie.wereld.ding("strandpoort")["naam"]], [16, Staat.BEGIN[16]["tas"], false, "strandpoort#dicht"], "het begint weer vooraan, zonder Sjien, en de poort is weer dicht")
	await _eind()

## Doet het kind niets bij de pan en de emmer, dan gebeurt het na een paar tellen toch, en zegt niemand er iets van.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(16)
	var r: Regie = h.regie
	var wachtte := [0.0, 0.0, tijd]
	await _wacht(func() -> bool:
		wachtte[0] = wachtte[0] + minf(tijd - wachtte[2], 0.5) if r._wacht["soort"] == "tik" else 0.0
		wachtte[2] = tijd
		wachtte[1] = maxf(wachtte[1], wachtte[0])
		return r.is_af("druppels") or r._wacht["soort"] == "schrijf", "de druppels zijn gevallen")
	waar(wachtte[1] > 4.0 and wachtte[1] < 12.0, "het verhaal wachtte een paar tellen op een tik: %.1f" % wachtte[1])
	gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint") or z == "tik_op_mij"), [], "en niemand zei er iets van: %s" % [zinnen])
	await _eind()

## Schrijft het kind alleen de pan, dan is dat Sien. Hij blijft staan, en Stip zegt hoeveel lichtjes er nog missen; zet het er een, dan nog twee.
func test_alleen_de_pan() -> void:
	_met_microfoon("goed")
	await _in(16, {"af": ["begin", "pan", "moenier", "schep", "druppels"], "plek": "strandpoort", "dicht": {"strand": []},
		"dieren": {"baba": {"plek": "strandpoort", "staplek": "baba", "houding": "zit"}, "nabil": {"plek": "strandpoort", "staplek": "nabil"}}})
	var r: Regie = h.regie
	if await _tot("sjien", "schrijf"):
		await _s(3.0)
		_schrijf(r.vlak)                                    # alleen de romp: de lichtjes komen er pas bij de volgende keer bij
		if await _wacht(func() -> bool: return "hoi_sien_nog_drie_lichtjes" in zinnen, "Stip groet Sien"):
			waar(not Staat.is_thuis("sjien") and r._wacht["soort"] == "schrijf", "de letter staat er nog, en wacht op zijn lichtjes")
	await _tot("klaar")
	await _eind()
