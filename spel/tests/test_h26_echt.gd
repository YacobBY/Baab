# SPDX-License-Identifier: GPL-3.0-or-later
extends H26Echt
## Hoofdstukje 26 in echte tijd, met een vinger op het glas: van «Weet je nog hoe de stad heet?» tot het geklapper boven je hoofd.

const KIJKT := 17.5                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(26)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	var per := {}                      # stap -> hoe lang hij hoogstens alleen kijkt
	await _tot("klaar", "", func(r_: Regie) -> void:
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
	waar(r._gespeeld > 100.0 and r._gespeeld < 360.0, "hoogstens zes minuten: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[26], {}], "uit")
	gelijk(["zeepoort", "poortbord", "haak", "honingpot", "boot", "theeglas"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["zeepoort#leeg", "poortbord#licht", "niets", "honingpot#licht", "boot#licht", "theeglas#parel"],
		"de poort is open, de boot heeft zijn zeil, en er ligt een parel in het glas")
	gelijk(r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"]), ["nabil", "rana"], "Baba is naar huis")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["haa_dik"], "aan het eind zwaait alleen de diepe Haa: de andere zitten in je boekje")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("haa_dik"), h.regie.wereld.ding("zeepoort")["naam"]], [26, Staat.BEGIN[26]["tas"], false, "zeepoort#dicht"], "het begint weer vooraan, zonder de diepe Haa, en de poort is weer dicht")
	await _eind()

## De twee Haa's: tikt het kind niet, dan doet Stip ze zelf om en om, en staat de diepe er aan het eind weer. Tikt het op het kaartje, dan hoort het de andere.
func test_de_twee_haas() -> void:
	for tikt: bool in [false, true]:
		_met_microfoon("goed")
		await _met(TOT_DE_HAAK)
		var r: Regie = h.regie
		if await _tot("haak", "tik"): _tik_op("haak")
		if await _wacht(func() -> bool: return r.groot is Snuit and (r.groot as Snuit).wat == "keel_haa_dik" and not (r.groot as Snuit).bezig(), "ze deed de diepe voor"):
			zinnen.clear()
			var s := r.groot as Snuit
			if tikt: _tik(s.global_position + s.kaartje().get_center())
			await _wacht(func() -> bool: return "je_keel_wordt_smal" in zinnen, "en dan gaat ze verder")
			gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("klank_")), ["klank_haa", "klank_haa_dik"], "ze klinken na elkaar, %s" % ("met een tik op het kaartje" if tikt else "ook als het kind niets doet"))
			gelijk(s.wat, "keel_haa_dik", "en de diepe staat er weer")
		await _eind()

## Het koper beslaat zolang het kind geluid maakt: hoe langer, hoe groter. Maakt het geen geluid, dan toch een vlek.
func test_adem_op_de_haak() -> void:
	_met_microfoon("goed")
	Oor.antwoorden = [{"soort": "weg", "wie": ""}]
	await _met(TOT_DE_HAAK + ["haak"])
	var r: Regie = h.regie
	var gezien: Array = []
	Oor.tijdens = func() -> void:
		Oor.sterkte = 0.6
	await _wacht(func() -> bool:
		var nu: String = r.wereld.ding("adem")["naam"]
		if gezien.is_empty() or gezien[-1] != nu: gezien.append(nu)
		return "haa" in r.stappen, "het gaat verder")
	waar("adem#klein" in gezien, "er kwam een vlek op het koper: %s" % [gezien])
	gelijk(gezien[-1], "niets", "en die trok weer weg")
	await _eind()

## Legt het lichtje eerst weer boven de letter: dan staat er weer nachl, en haalt Nabil nog een palmboom.
func test_nog_een_palmboom() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_POT)
	var r: Regie = h.regie
	if await _tot("honing", "tik"): _tik_op("honingpot")
	for keer in 2:
		if not await _wacht(func() -> bool: return r._wacht["wat"] == "lichtje" and r._spreekt == "" and r.groot is LichtjeLos.Loslaag, "het lichtje zit los, keer %d" % keer): break
		await _s(0.8)
		zinnen.clear()
		var los: LichtjeLos.Loslaag = r._zeespel["lichtjelos"].los
		await _pak_lichtje(los.plek + Vector2(0, -20))
		await _wacht(func() -> bool: return "nabil_nog_eentje" in zinnen, "Nabil haalt er nog een, keer %d" % keer)
		if keer == 0: await _wacht(func() -> bool: return r.wereld.ding("kar")["naam"] == "kar#palm2", "en de kar zakt door")
		else: await _wacht(func() -> bool: return "kijk_eens_naar_de_diepe_haa" in zinnen, "en na de tweede keer komt de diepe Haa kijken")
	await _tot("klaar")
	gelijk(r._opschriften["pot"].woord if "woord" in r._opschriften["pot"] else "nahl", "nahl", "op de pot staat nahl")
	await _eind()

## Schrijft het kind de lichte Haa waar de diepe gevraagd is, dan zegt Stip welke ze zoekt.
func test_de_lichte_haa_komt_kijken() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_HAAK + ["haak", "adem"])
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r._spreekt == "", "schrijven"):
		r._andere("bekend", "haa")
		await _wacht(func() -> bool: return "ik_zoek_de_diepe" in zinnen, "Stip zegt welke")
		waar("hoi_haa_van_de_hut" in zinnen and not "hoi_haa_kijken" in zinnen, "Hoi Haa van de hut: %s" % [zinnen])
	await _eind()

## Doet het kind niets bij de schelpen of bij het lichtje, dan gaat het verhaal toch verder.
func test_wie_niets_doet() -> void:
	_met_microfoon("goed")
	await _met(TOT_DE_SCHELPEN)
	var r: Regie = h.regie
	await _wacht(func() -> bool: return r.is_af("schelpen"), "de golf legt er twee tegen elkaar")
	waar("twee_dezelfde_schelpen" in zinnen, "en Stip zei wat er kan")
	await _eind()
	_met_microfoon("goed")
	await _met(TOT_DE_POT)
	r = h.regie
	if await _tot("honing", "tik"): _tik_op("honingpot")
	await _wacht(func() -> bool: return r.is_af("honing"), "Zayn blaast het lichtje weg")
	await _eind()
