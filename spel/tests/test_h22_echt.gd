# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 22 in echte tijd, met een vinger op het glas: van de broodmand tot het spoor door de stad.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(22)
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
	waar(r._gespeeld > 100.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[22], {}], "uit")
	gelijk(["belbord", "hoopje", "spoor"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["belbord#licht", "hoopje#gat", "spoor#5"], "het bord geeft licht, het hoopje is leeg, en het spoor loopt door de stad")
	gelijk(r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"]), [], "Rana is naar het brood, en de mol is weg")
	waar(r.bel().hangt() and r.bel().spel.luiken == 15, "de bel hangt er nog, en de hele stad is wakker")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["chaa", "djiem"], "aan het eind zwaaien de letters van dit verhaal")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("djiem"), h.regie.reis.plek, h.regie.wereld.ding("brug")["naam"]], [22, Staat.BEGIN[22]["tas"], false, "brug", "brug#op"], "het begint weer vooraan, zonder Djiem, en de brug staat weer omhoog")
	await _eind()

## Doet het kind niets bij de broodmand, de brug die er ligt en het bordje, dan gebeurt het na een paar tellen toch, en zegt niemand er iets van.
func test_toekijken_mag() -> void:
	for q: Array in [["mand", "mand"], ["over", "over"], ["pad", "pad"], ["spoor", "spoor"]]:
		_met_microfoon("goed")
		await _in(22, H22Stand.bij(q[0]))
		var r: Regie = h.regie
		await _wacht(func() -> bool: return r.is_af(q[1]) or r._stap == "klaar", "%s gebeurt vanzelf" % q[0])
		gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint") or z == "tik_op_mij"), [], "en niemand zei er iets van: %s" % [zinnen])
		await _eind()

## Trekt het kind niet, dan doet Stip het een keer, en de stad wordt net zo goed wakker. Het touw blijft hangen.
func test_wie_niet_trekt() -> void:
	_met_microfoon("goed")
	await _in(22, H22Stand.bij("touw"))
	var r: Regie = h.regie
	var wie := []
	if await _wacht(func() -> bool: return r.bel().hangt(), "de bel hangt er"):
		r.bel().spel.klinkt.connect(func(_b: int, lang: bool, door: String) -> void: wie.append([door, lang]))
		await _wacht(func() -> bool: return "rana_ze_worden_wakker" in zinnen, "de stad is wakker")
		gelijk(wie.slice(0, 1), [["stip", true]], "Stip trok, en lang: %s" % [wie])
		waar(wie.any(func(w: Array) -> bool: return w[0] == "berg"), "en de berg begon")
		waar(r.bel().hangt() and r.bel().spel.luiken == 15, "het touw hangt er nog, en alles is open")
	await _eind()

## Het hoopje wacht zolang het kind luidt: de bel is van hem.
func test_vrij_luiden() -> void:
	_met_microfoon("goed")
	await _in(22, H22Stand.bij("mol"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r.bel().hangt(), "het hoopje is er, en de bel ook"):
		for i in 8:
			_tik_op("touw")
			await _s(5.0)
		waar(r._wacht["soort"] == "tik" and r.wereld.dier("goudsmid") == null, "veertig tellen luiden, en de mol wacht")
		_tik_op("hoopje")
		await _wacht(func() -> bool: return "goudsmid_is_dit_mijn_winkel" in zinnen, "en met een tik komt hij")
	await _eind()

## Zet het kind op het bord het lichtje van Djiem boven zijn kop, dan is dat Chaa: hij komt kijken, Stip zegt wie het bord zoekt, en er staat nooit een ander woord. (In de gleuf valt het vanzelf in zijn buik.)
func test_het_lichtje_boven_zijn_kop() -> void:
	for q: Array in [["djisr", "bord_wacht_op_djiem"]]:
		_met_microfoon("goed")
		await _in(22, H22Stand.bij(q[0]), Vector2i(390, 844))
		var r: Regie = h.regie
		if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "schrijven"):
			zinnen.clear()
			var deed := [false]
			await _wacht(func() -> bool:
				var v: TekenVlak = r.vlak if r.vlak != null and is_instance_valid(r.vlak) else null
				if v != null and not v._romp and not deed[0]: _schrijf(v)
				elif v != null and v._romp and v._lichtjes.is_empty() and not deed[0] and v._fase == "schrijft":
					deed[0] = true
					var p: Vector2 = v._vrij_gat()
					var top: float = Array(v._punt).map(func(k: Vector2) -> float: return k.y).min()
					_pen_neer(v, Vector2(p.x, maxf(8.0, top - 56.0)))
					_pen_op(v)
				return "hoi_chaa_kijken" in zinnen, "%s: hoi Chaa" % q[0])
			await _wacht(func() -> bool: return zinnen[-1] == q[1], "%s: %s" % q)
			waar(r._wacht["soort"] == "schrijf" and r._wacht["wat"] == "djiem", "%s: en het vlak wacht nog op Djiem" % q[0])
			await _wacht(func() -> bool:
				if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht["soort"] != "schrijf", "%s: en dan staat hij er" % q[0])
		await _eind()
