# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 34 in echte tijd, met een vinger op het glas: van de laatste trap tot het briefje van goud.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(34)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}
	var krijt := [0, 0]                # beelden met een Daad met ogen: zonder lichtje, en met
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		if is_instance_valid(r_.figuur) and r_.figuur.letter == "daad": krijt[0 if r_.figuur.toont == 0 else 1] += 1
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 100.0 and r._gespeeld < 480.0, "hoogstens acht minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	waar(krijt[0] > 10 and krijt[1] == 0, "boven Sabir komt een puntje van krijt, en geen lichtje: die zijn allemaal thuis (%s)" % [krijt])
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[34], {}], "uit")
	gelijk([Staat.gegevens["thuis"].size(), Staat.is_thuis("daad"), EigenBord.is_er("puntje")], [28, true, true], "alle achtentwintig letters zijn thuis, en Stip heeft een bordje")
	gelijk([r.wereld.dier("maatje").plaat if "plaat" in r.wereld.dier("maatje") else Stipje.nu(), PratendPortret.portret("stip")], ["stip@bordje", "stip@bordje"], "ze heeft het om")
	gelijk(["haak_0", "haak_1", "haak_2"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["haak_0#licht", "haak_1#licht", "haak_2#leeg"], "het laatste haakje blijft leeg")
	await _eind()

## Het lichtje dat niet komt: er klinkt niets sips, Stip zegt gauw wat er is, en het puntje van het kind blijft liggen waar het hoort. Doet het niets, dan gaat het vanzelf verder.
func _tot_het_puntje() -> bool:
	_met_microfoon("goed")
	await _in(34, H34Zwerver.gebleven("deur"))
	return await _tot("daad", "tik")

func test_er_komt_niets() -> void:
	_met_microfoon("goed")
	await _in(34, H34Zwerver.gebleven("deur"))
	var r: Regie = h.regie
	var toen := [-1.0, -1.0, false]    # het puntje ligt er, Stip zegt wat er is, en een geluid dat er niet hoort
	await _tot("goud", "", func(r_: Regie) -> void:
		if toen[0] < 0.0 and is_instance_valid(r_.vlak) and is_instance_valid(r_.vlak._donker_puntje): toen[0] = tijd
		if toen[0] >= 0.0 and toen[1] < 0.0 and r_._spreekt == "er_komt_geen_lichtje": toen[1] = tijd)
	waar(toen[0] > 0.0 and toen[1] - toen[0] < 3.0, "binnen drie tellen zegt Stip wat er is: %.1f" % (toen[1] - toen[0]))
	gelijk(zinnen.filter(func(z: String) -> bool: return z in ["er_komt_geen_lichtje", "er_staat_wat_ik_ben", "ik_ben_een_puntje", "stip", "klein_is_niet_niks"]), ["er_komt_geen_lichtje", "er_staat_wat_ik_ben", "ik_ben_een_puntje", "stip", "klein_is_niet_niks"], "en zo gaat het verder")
	waar(not zinnen.any(func(z: String) -> bool: return z in ["nog_een_lichtje", "lichtje_zoekt", "hoi_saad_nog_een_lichtje"]), "niemand vraagt het kind nog om een lichtje: %s" % [zinnen])
	waar(r.is_af("daad"), "Daad is thuis")
	await _eind()

## Een tik op Stip terwijl het puntje donker is: dan weet ze het meteen.
func test_een_tik_op_stip() -> void:
	if await _tot_het_puntje():
		var r: Regie = h.regie
		var stip: Stipje = r._zee_("torenwerk")._stip
		waar(is_instance_valid(stip), "ze zit op de rand van het tekenvlak")
		var begon := tijd
		if is_instance_valid(stip): _tik(stip.global_position - Vector2(0, 26))
		await _wacht(func() -> bool: return "ik_ben_een_puntje" in zinnen, "Ik ben een puntje!")
		waar(not "er_staat_wat_ik_ben" in zinnen and tijd - begon < 3.0, "ze hoeft er niet meer over na te denken: %s, %.1f" % [zinnen.slice(-4), tijd - begon])
		await _tot("klaar")
	await _eind()

## Steeds op het donkere puntje tikken: een zacht tikje, meer niet, en na vier tellen gaat het vanzelf verder. Aan zijn letter verandert niets.
func test_steeds_op_het_puntje() -> void:
	if await _tot_het_puntje():
		var r: Regie = h.regie
		var p: Vector2 = r.vlakken()["ding:donker_puntje"].get_center()
		var begon := tijd
		var ligt: Vector2 = r.vlak._donker_puntje.position
		while r._wacht["soort"] == "tik" and tijd - begon < 20.0:
			_tik(p)
			await _s(0.5)
		waar(tijd - begon < 6.0, "na vier tellen gaat het verder: %.1f" % (tijd - begon))
		waar(is_instance_valid(r.vlak) and r.vlak._donker_puntje.position == ligt, "het puntje ligt waar het lag")
		await _tot("klaar")
	waar("er_staat_wat_ik_ben" in zinnen, "en dan bedenkt Stip het zelf")
	await _eind()

## Alleen Saad, zonder lichtje: dan groet hij, en Stip zegt dat er nog een lichtje bij mag.
func test_alleen_saad() -> void:
	_met_microfoon("goed")
	await _in(34, H34Zwerver.gebleven("deur"))
	var r: Regie = h.regie
	if await _tot("daad", "schrijf"):
		await _s(3.0)
		_schrijf(r.vlak)
		if await _wacht(func() -> bool: return "hoi_saad_nog_een_lichtje" in zinnen, "Stip groet Saad"): waar(not Staat.is_thuis("daad") and r._wacht["soort"] == "schrijf", "de letter staat er nog, en wacht op zijn lichtje")
	await _tot("klaar")
	await _eind()

## Doet het kind nergens iets waar het alleen mag tikken, dan gebeurt het na een poosje toch.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(34, H34Zwerver.gebleven("pijl"))
	var r: Regie = h.regie
	var begon := tijd
	if await _wacht(func() -> bool: return r.is_af("boven"), "jullie gaan naar boven"): waar(tijd - begon < 35.0, "het duurt niet te lang: %.0f tellen" % (tijd - begon))
	await _wacht(func() -> bool: return r.is_af("muur"), "de muur licht op")
	await _wacht(func() -> bool: return r.is_af("briefje"), "het briefje komt uit de tas")
	await _wacht(func() -> bool: return r.is_af("aai"), "en Stip wordt geaaid")
	waar(not "tik_op_mij" in zinnen, "en niemand zei er iets van: %s" % [zinnen])
	await _eind()
