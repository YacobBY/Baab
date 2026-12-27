# SPDX-License-Identifier: GPL-3.0-or-later
extends H31Echt
## Hoofdstukje 31 in echte tijd, met een vinger op het glas: van de mist tot het getik boven je hoofd.

const KIJKT := 19.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 8.0                      ## s: langer zegt er nooit niemand iets (het langst is de wandeling de toren in)

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(31)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	var per := {}                      # stap -> hoe lang hij hoogstens alleen kijkt
	await _tot("klaar", "", func(r_: Regie) -> void:
		if h._wisselt:                                       # het doek is dicht: tien keer zo snel duurt inlezen ook tien keer zo lang
			k._was = tijd
			stil[2] = tijd
			return
		k.van(r_, tijd)
		per[r_._stap] = maxf(per.get(r_._stap, 0.0), k.nu)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		stil[0] = 0.0 if r_._spreekt != "" or r_._wacht["soort"] != "" or r_._bord_praat else stil[0] + minf(tijd - stil[2], 0.5)
		stil[2] = tijd
		if stil[0] > stil[1]:
			stil[1] = stil[0]
			stil[3] = r_._stap)
	print("het duurt %.0f tellen; de langste stilte is %.1f, bij %s; het kind kijkt hoogstens %.1f tellen achter elkaar, tot in %s: %s" % [r._gespeeld, stil[1], stil[3], k.langst, k.waar, per])
	waar(k.langst < KIJKT, "het kind kan steeds gauw weer iets doen: %.1f tellen niet, tot in %s" % [k.langst, k.waar])
	waar(r._gespeeld > 100.0 and r._gespeeld < 400.0, "hoogstens zes en een halve minuut: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[31], {}], "uit")
	gelijk(["zomerdeur", "zomerbord", "slak"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["zomerdeur#open", "zomerbord#licht", "slak"], "de deur van de zomer is open")
	gelijk(r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"]), ["baba"], "Baba zit binnen")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["saad"], "aan het eind zwaait alleen Saad: de andere zitten in je boekje")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("saad"), h.regie.wereld.ding("torendeur")["naam"]], [31, Staat.BEGIN[31]["tas"], false, "torendeur#dicht"], "het begint weer vooraan, zonder Saad, en de torendeur is weer dicht")
	await _eind()

## Roept het kind eerst Djiem, dan komt de mand eerst, en Nabil daarna. En andersom.
func test_welk_bootje_eerst() -> void:
	for eerst: String in ["qaaf", "djiem"]:
		_met_microfoon("goed")
		await _met(["begin"])
		var r: Regie = h.regie
		if await _wacht(func() -> bool: return r._wacht["soort"] == "roep", "Stip vraagt om de bootjes"):
			var ander := "djiem" if eerst == "qaaf" else "qaaf"
			r.roep.keus = [eerst]
			r.roep._nu = eerst
			Oor.antwoorden = [{"soort": "goed", "wie": "naam_" + eerst}]
			await _wacht(func() -> bool: return r.is_af(eerst) or r.is_af(ander), "er komt een bootje")
			if r.is_af(eerst) and not r.is_af(ander): gelijk([_dier_is_er(r, "nabil"), r.wereld.ding("mand")["naam"] != "niets"], [eerst == "qaaf", eerst == "djiem"], "na %s: Nabil, of de mand" % eerst)
			await _wacht(func() -> bool: return r.is_af("bootjes"), "en daarna het andere")
			gelijk([_dier_is_er(r, "nabil"), r.wereld.ding("mand")["naam"]], [true, "mand#los"], "allebei")
		await _eind()

func _dier_is_er(r: Regie, wie: String) -> bool: return r.wereld.dier(wie) != null

## De wachter zegt zijn zin over het lampje terwijl hij boven hangt, naast het bord; en gaat het kind daar weg, dan hangt hij er straks nog.
func test_hij_praat_in_de_mand() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_MAND)
	var r: Regie = h.regie
	if await _tot("mee", "tik"):
		await _wacht(func() -> bool: return r._spreekt == "wachter_neem_mijn_lampje_mee", "neem mijn lampje mee")
		await _s(0.5)
		waar(r.wereld.dier("wachter").offset_lucht.y < -75.0, "hij hangt naast het bord terwijl hij praat: %s" % r.wereld.dier("wachter").offset_lucht)
	await _eind()

## Zet het kind op het bord van de zomer een lichtje boven Saad, dan is dat Daad: hij kijkt om de hoek, en Stip zegt dat het nog even wacht. En daarna is het weer gewoon «Die komt later.»
func test_jij_hebt_haast() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_ZOMER + ["zomer"])
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r._spreekt == "", "schrijven"):
		zinnen.clear()
		r._andere("later", "daad")
		await _wacht(func() -> bool: return "jij_hebt_haast" in zinnen, "Stip zegt dat het nog even wacht")
		waar("naam_daad" in zinnen and not "die_komt_later" in zinnen, "hij zegt zijn naam: %s" % [zinnen])
	await _tot("kamer")
	gelijk(r.later, "", "en daarna is het weer gewoon")
	await _eind()

## Kreeg de wachter in hoofdstukje 25 het pakje, dan hangt het belletje aan zijn lampje.
func test_het_gouden_belletje() -> void:
	for kreeg: bool in [true, false]:
		_met_microfoon("goed")
		await _begin({"kent_stip": true, "weet_van_stip": true, "belletje_toren": kreeg})
		Staat.gegevens["gebleven"] = {"hoofdstuk": 31, "tot": "deur"}.merged(zo_staat_het(TOT_DE_DEUR + ["deur"]))
		h.speel(31)
		var klonk: Array[String] = []
		var hoor := func(naam: String, _db: float) -> void: klonk.append(naam)
		Geluid.begint.connect(hoor)
		await _tot("tree")
		Geluid.begint.disconnect(hoor)
		gelijk([str(h.regie.wereld.ding("lampje")["naam"]).begins_with("lampje#bel"), klonk.any(func(k: String) -> bool: return k.begins_with("belletje_klein"))], [kreeg, kreeg], "het belletje, %s" % kreeg)
		await _eind()

## Wie in de spelletjes niets doet komt ook verder: het lampje draait zelf, Stip doet de snuiten voor, en de wachter komt zelf zijn tree op.
func test_wie_niets_doet() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_MAND)
	var r: Regie = h.regie
	await _wacht_lang(func() -> bool: return r.is_af("dun"), "van de tree tot het trapgat, zonder een tik")
	await _eind()

func _wacht_lang(klaar: Callable, wat: String) -> void:
	for i in 8: if not klaar.call(): await _s(25.0)
	await _wacht(klaar, wat)
