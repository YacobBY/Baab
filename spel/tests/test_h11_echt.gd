# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 11 in echte tijd, met een vinger op het glas: van het boekje van Baba tot de leeuw in de deur staat.

const KIJKT := 19.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(11)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	var portret := {}                  # wie er naast de ballon stond als het stemmetje iets zei
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		if r_._spreekt.begins_with("leeuw_") or r_._spreekt.begins_with("groet:leeuw"): portret[r_._spreekt] = r_.paneel.hoofd.wie
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 90.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(portret, {"groet:leeuw:man_anta": "leeuw@ogen", "leeuw_eerst_lezen": "leeuw@ogen", "leeuw_dat_wil_ik_opschrijven": "leeuw@ogen", "leeuw_in_mijn_boek_slaapt_alles": "leeuw@ogen", "leeuw_kom_maar_binnen": "leeuw"},
		"wie er praat blijft een geheim tot hij in de deur staat")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[11], {}], "uit")
	gelijk([r.wereld.ding("boekdeur")["naam"], r.wereld.ding("boekdeurbord")["naam"], r.wereld.ding("kar")["naam"]], ["boekdeur#open", "boekdeurbord#licht", "kar#leeg"], "de deur is open, haar bord geeft licht, en de kar is leeg")
	gelijk([r.wereld.dier("leeuw").plaat, r.wereld.dier("leeuw").houding], ["leeuw@deur", "sst"], "de leeuw staat in de deur, met een poot op zijn lippen")
	var jij: Node2D = r.wereld.dier("speler")
	var zij: Node2D = r.wereld.dier("maatje")
	waar(zij.staart_weg and zij.z_index < jij.z_index and zij.voet().distance_to(jij.voet()) < 40.0, "Stip zit achter jouw oren, met haar staart achter haar rug: %s bij %s" % [zij.voet(), jij.voet()])
	waar(not jij.vlak().grow(-6.0).intersects(r.wereld.dier("leeuw").gezicht()), "en jij staat niet voor zijn gezicht")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["kaaf"], "aan het eind zwaait alleen Kaaf: de andere zitten in je boekje")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.gegevens["thuis"].size()], [11, ["kwast", "briefje"], 8], "het begint weer vooraan, zonder boekje, en zonder Kaaf")
	await _eind()

## Doet het kind niets, dan krijgt het zijn boekje toch, en klopt het toch aan. Dat duurt maar een paar tellen, en niemand zegt er iets van.
func test_toekijken_mag() -> void:
	await _in(11)
	var r: Regie = h.regie
	var wachtte := [0.0, 0.0, tijd]
	await _wacht(func() -> bool:
		wachtte[0] = wachtte[0] + minf(tijd - wachtte[2], 0.5) if r._wacht["soort"] == "tik" and r._stap != "klop" else 0.0
		wachtte[2] = tijd
		wachtte[1] = maxf(wachtte[1], wachtte[0])
		return r._stap == "klop", "het stemmetje is geweest")
	gelijk(Staat.tas, ["kwast", "briefje", "boekje"], "het boekje zit in de tas")
	waar(wachtte[1] > 2.0 and wachtte[1] < 8.0, "het verhaal wachtte een paar tellen op een tik: %.1f" % wachtte[1])
	gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint") or z == "tik_op_mij"), [], "en niemand zei er iets van: %s" % [zinnen])
	await _eind()

## Tikt het kind op het eind nog op iets anders, dan loopt je dier erheen met Stip op zijn rug: ze springt er niet vanaf.
func test_stip_blijft_zitten() -> void:
	_met_microfoon("goed")
	await _in(11, {"af": ["boekje", "baba_klopt", "klop", "wakker", "timmeren", "kar", "in_je_boekje", "deur", "letter_0", "letter_1", "bord"], "plek": "grotetrap", "tas": ["kwast", "briefje", "boekje"], "thuis": Staat.BEGIN[12]["thuis"],
		"dieren": {"rana": {"plek": "grotetrap", "staplek": "rana"}}, "beelden": {"grotetrap/kar": ["kar#leeg"]}, "dicht": {"leeszaal": [], "markt": ["straks_eerst_het_boek"]}})
	var r: Regie = h.regie
	if await _tot("open", "tik"):
		_tik_op("dier:leeuw")
		if await _wacht(func() -> bool: return r._spreekt == "dat_is_geen_muis", "de leeuw staat in de deur"):
			var jij: Node2D = r.wereld.dier("speler")
			var zij: Node2D = r.wereld.dier("maatje")
			for wat: String in ["wijzer", "kar", "dier:rana"]:
				_tik_op(wat)
				for i in 4:
					await _s(0.3)
					waar(zij.staart_weg and zij.z_index == jij.z_index - 1 and zij.voet().distance_to(jij.voet()) < 40.0, "na een tik op %s zit ze nog achter jouw oren: %s bij %s" % [wat, zij.voet(), jij.voet()])
	await _tot("klaar")
	await _eind()
