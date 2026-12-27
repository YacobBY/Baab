# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 21 in echte tijd, met een vinger op het glas: van de nacht tot de zon op is.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(21)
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
	waar(r._gespeeld > 80.0 and r._gespeeld < 330.0, "hoogstens vijf en een halve minuut: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[21], {}], "uit")
	gelijk(["luik", "deur", "haakbord", "bakkerbord", "zwartbrood", "toonbankbrood", "mand"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["luik#open", "deur#open", "haakbord#licht", "niets", "niets", "toonbankbrood", "niets"],
		"het bord hangt aan de haak, de deur is open, en de toonbank ligt vol")
	gelijk([r.wereld.dier("bakker").houding, Staat.tas, Dageraad.nu(r.wereld)], ["slaapt", Staat.BEGIN[22]["tas"], 1.0], "de bakker slaapt alweer, het brood zit in je tas, en het is dag")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["chaa"], "aan het eind zwaait alleen Chaa: de andere zitten in je boekje")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("chaa"), h.regie.wereld.ding("luik")["naam"], Dageraad.nu(h.regie.wereld)], [21, Staat.BEGIN[21]["tas"], false, "luik#kier", 0.0], "het begint weer vooraan, in de nacht, zonder Chaa, en het luik is weer dicht")
	await _eind()

## Doet het kind niets bij het luik, het zwarte brood en het bord, dan gebeurt het na een paar tellen toch, en zegt niemand er iets van.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(21)
	var r: Regie = h.regie
	var wachtte := [0.0, 0.0, tijd]
	await _wacht(func() -> bool:
		wachtte[0] = wachtte[0] + minf(tijd - wachtte[2], 0.5) if r._wacht["soort"] == "tik" else 0.0
		wachtte[2] = tijd
		wachtte[1] = maxf(wachtte[1], wachtte[0])
		return r.is_af("inkt"), "het bord zei inkt")
	waar(wachtte[1] > 2.0 and wachtte[1] < 12.0, "het verhaal wachtte een paar tellen op een tik: %.1f" % wachtte[1])
	gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint") or z == "tik_op_mij"), [], "en niemand zei er iets van: %s" % [zinnen])
	await _eind()

## Schrijft het kind de laatste letter van het brood zonder lichtje, dan is dat Raa. Hij groet, blijft staan, en Stip vraagt om zijn lichtje.
func test_raa_wordt_zaaj() -> void:
	_met_microfoon("goed")
	var staat := H21Stand.na("bord")
	staat["af"].append("brood_0")
	await _in(21, staat)
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "zaaj", "alleen de laatste letter nog"):
		gelijk(r.bord.stand()["standen"].slice(0, 2), ["goud", "goud"], "Chaa en Baa staan er al")
		await _s(3.0)
		_schrijf(r.vlak)
		if await _wacht(func() -> bool: return "hoi_raa_nog_een_lichtje" in zinnen, "Stip groet Raa"):
			waar(r._wacht["soort"] == "schrijf", "de letter staat er nog, en wacht op zijn lichtje")
	await _tot("deur")
	await _eind()
