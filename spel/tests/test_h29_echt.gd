# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 29 in echte tijd, met een vinger op het glas: van het grijs tot de schildpad die zwaait.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(29)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}
	var lichtjes: Array[int] = []      # zoveel lichtjes had Ghajn, na elkaar
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		if is_instance_valid(r_.figuur) and r_.figuur.letter == "ghajn" and (lichtjes.is_empty() or lichtjes[-1] != r_.figuur.toont): lichtjes.append(r_.figuur.toont)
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
	gelijk(lichtjes, [0, -1], "eerst staat Ajn er, en dan komt de druppel")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[29], {}], "uit")
	gelijk(["zeil", "rotsbord", "meeuw"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["zeil#bol", "rotsbord#licht", "meeuw#zit"], "het zeil staat bol, het bord geeft licht, en de meeuw zit weer op de mast")
	waar(str(r.wereld.ding("vlag")["naam"]).begins_with("vlag#blauw") and str(r.wereld.ding("nestlicht")["naam"]).begins_with("nestlicht#"), "de vlag is blauw, en boven op de toren brandt het nest")
	gelijk(r.reis.dieren["ooievaar"]["staplek"], "qamar_nest", "Qamar is thuis")
	gelijk(Zee.mist(r).hoe_dicht("ver"), 0.0, "en er is geen wolk meer")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("ghajn"), h.regie.wereld.ding("toren")["naam"]], [29, Staat.BEGIN[29]["tas"], false, "niets"], "het begint weer vooraan, zonder Ghajn, in de wolken")
	await _eind()

## Doet het kind niets bij de wolken, de meeuw en het zeil, dan gebeurt het na een poosje toch.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(29, H29Zwerver.gebleven("schaap"))
	var r: Regie = h.regie
	var begon := tijd
	if await _wacht(func() -> bool: return r.is_af("vegen"), "de wind blaast de wolken weg"): waar(tijd - begon < 40.0, "de wind doet er niet te lang over: %.0f tellen" % (tijd - begon))
	waar(not "tik_op_mij" in zinnen, "en niemand zei er iets van: %s" % [zinnen])
	await _eind()

## Elke haal over de wolken rolt er een weg, en je hoeft niet te wachten.
func test_vegen() -> void:
	_met_microfoon("goed")
	await _in(29, H29Zwerver.gebleven("schaap"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["wat"] == "wolken", "het kind mag vegen"):
		var begon := tijd
		var dichter: Array[float] = []
		while r._wacht["wat"] == "wolken" and tijd - begon < 40.0:
			dichter.append(Zee.mist(r).hoe_dicht("ver"))
			var t: Transform2D = h.regie.wereld.get_global_transform()
			_vinger(1, t * h.regie.wereld.op_scherm(Vector2(230, 170)), true)
			for i in 10:
				var e := InputEventScreenDrag.new()
				e.index = 1
				e.position = t * h.regie.wereld.op_scherm(Vector2(230 - i * 12, 170 + i * 3))
				_vp.push_input(e, true)
				await _beeld()
			_vinger(1, Vector2.ZERO, false)
			await _s(0.3)
		waar(tijd - begon < 14.0, "zeven halen, en ze zijn weg: %.1f tellen" % (tijd - begon))
		waar(dichter[0] > 0.8 and dichter[-1] < 0.6, "en je ziet het steeds helderder worden: %s" % [dichter])
		if await _wacht(func() -> bool: return str(r.wereld.ding("schapen")["naam"]).begins_with("schapen#"), "de laatste drie hebben pootjes"): gelijk(r.wereld.dier("walvis") != null, true, "en de walvis is er nog")
	await _eind()

## Een kind dat heel langzaam veegt, met kleine haaltjes, doet er veel langer over dan 25 tellen. Dan zit het verhaal niet vast.
func test_langzaam_vegen() -> void:
	_met_microfoon("goed")
	await _in(29, H29Zwerver.gebleven("schaap"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["wat"] == "wolken", "het kind mag vegen"):
		var begon := tijd
		while r._wacht["wat"] == "wolken" and tijd - begon < 90.0:
			var t: Transform2D = r.wereld.get_global_transform()
			_vinger(1, t * r.wereld.op_scherm(Vector2(200, 170)), true)
			var e := InputEventScreenDrag.new()
			e.index = 1
			e.position = t * r.wereld.op_scherm(Vector2(186, 170))
			_vp.push_input(e, true)
			_vinger(1, Vector2.ZERO, false)
			await _s(1.5)
		waar(tijd - begon > 30.0, "het duurt lang: %.0f tellen" % (tijd - begon))
		if await _wacht(func() -> bool: return r.is_af("vegen"), "en dan zijn ze weg"): gelijk(Zee.mist(r).hoe_dicht("ver"), 0.0, "allemaal")
	await _eind()

## Schrijft het kind alleen Ajn waar Ghajn hoort, dan blijft hij staan, en zegt Stip dat er nog een lichtje mist.
func test_alleen_ajn() -> void:
	_met_microfoon("goed")
	await _in(29, H29Zwerver.gebleven("oog"))
	var r: Regie = h.regie
	if await _tot("gorgel", "schrijf"):
		await _s(3.0)
		_schrijf(r.vlak)
		if await _wacht(func() -> bool: return "hoi_ajn_nog_een_lichtje" in zinnen, "Stip groet Ajn"): waar(not Staat.is_thuis("ghajn") and r._wacht["soort"] == "schrijf", "de letter staat er nog, en wacht op zijn lichtje")
	await _tot("klaar")
	await _eind()
