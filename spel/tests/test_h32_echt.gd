# SPDX-License-Identifier: GPL-3.0-or-later
extends H32Echt
## Hoofdstukje 32 in echte tijd, met een vinger op het glas: van de golf door het raam tot het gebrom boven je hoofd.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(32)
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
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[32], {}], "uit")
	gelijk(["raam", "raamlijst", "raambord", "luikbord", "zonstreep"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["raam#zon", "raamlijst#dicht", "raambord#licht", "luikbord#weg", "zonstreep"], "het raam is dicht, de zon schijnt, en Baba heeft zijn bordje")
	gelijk(r.reis.dieren["baba"]["plaat"], "baba@bol", "en Baba is zo rond als een bal")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("taa_dik"), Staat.is_thuis("saad"), h.regie.wereld.ding("raamlijst")["naam"]], [32, Staat.BEGIN[32]["tas"], false, true, "raamlijst#openspoor"], "het begint weer vooraan, zonder de dikke Taa, en het raam staat weer open")
	await _eind()

## Een kind dat alleen toekijkt: bij de druppels zegt Stip een keer dat de plank kan rijden, en dan duwt ze zelf. Het wijsje klinkt, en het verhaal gaat door tot waar het kind schrijft of roept.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(32, H32Stand.bij("druppels"))
	var r: Regie = h.regie
	var tot := tijd + 120.0
	var af := [0.0, 0.0]
	while tijd < tot and not r.is_af("roep"):
		await _beeld()
		if af[0] == 0.0 and r.is_af("druppels"): af[0] = tijd
	waar(r.is_af("druppels") and r.is_af("roep"), "het komt voorbij de druppels en begint aan het raam: %s" % [r.stand()])
	gelijk([zinnen.count("hint_rijd_met_de_plank"), zinnen.count("wachter_dan_trommel_ik"), zinnen.filter(func(z: String) -> bool: return z.begins_with("hint")).size()], [1, 1, 1], "Stip zegt het een keer, en meer niet: %s" % [zinnen])
	await _eind()

## Een kind dat alleen tikt: op het glas, en op de trommel. Zo vallen ze ook, en waar het tikte.
func test_alleen_tikken() -> void:
	_met_microfoon("goed")
	await _in(32, H32Stand.bij("druppels"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["wat"] == "plank" and r.wachten.wacht_nu, "de plank"): _tik_op("plank")
	if await _wacht(func() -> bool: return r.groot is DruppelVang, "de druppels"):
		var v: DruppelVang = r.groot
		var kant := 0
		var tot := tijd + 90.0
		var had := 0
		while is_instance_valid(v) and v.gevallen.size() < 8 and tijd < tot:
			if v.hangt() and v._druppel["t"] > 0.5 and not v._laat_los and v.nr == kant:
				_tik((v.vlak_trommel() if kant % 2 else v.vlak_glas()).get_center())
				kant += 1
			had = maxi(had, v.gevallen.size())
			await _beeld()
		gelijk(v.gevallen.map(func(q: Dictionary) -> bool: return q["dik"]) if is_instance_valid(v) else [], [false, true, false, true, false, true, false, true], "elke druppel valt waar het kind tikte")
		waar(not "hint_rijd_met_de_plank" in zinnen, "en niemand zegt dat het anders moet")
	await _wacht(func() -> bool: return r.is_af("druppels"), "het wijsje, en de wachter")
	await _eind()

## Een lichtje bij de dikke Taa: dat is Zaa, van het volgende hoofdstukje. En een dunne Taa op het bord van het luikje komt alleen even kijken.
func test_als_het_anders_loopt() -> void:
	_met_microfoon("goed")
	await _in(32, H32Stand.bij("dik"))
	var r: Regie = h.regie
	if await _tot("dik", "schrijf"):
		await _wacht(func() -> bool: return r._spreekt == "", "Stip is uitgepraat")
		r._andere("later", "dhaa_dik")
		await _wacht(func() -> bool: return "jij_hebt_haast" in zinnen, "Stip zegt dat het nog even wacht")
		waar(not "die_komt_later" in zinnen, "en niets anders: %s" % [zinnen])
	await _eind()
	_met_microfoon("goed")
	await _in(32, H32Stand.bij("qitt"))
	r = h.regie
	if await _wacht(func() -> bool:
			if r._wacht["wat"] == "qaaf" and r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r._wacht["wat"] == "taa_dik" and r._wacht["soort"] == "schrijf" and r._spreekt == "", "nu de dikke Taa"):
		r._andere("bekend", "taa")
		await _wacht(func() -> bool: return "bord_wacht_op_taa_dik" in zinnen, "dit bord wacht nog op de dikke Taa")
	await _eind()
