# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 18 in echte tijd, met een vinger op het glas: van "Niet aankomen!" tot Rana, die ergens op het strand roept.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(18)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	var lichtjes: Array[int] = []      # zoveel lichtjes had de letter met ogen, na elkaar
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		if is_instance_valid(r_.figuur) and r_.figuur.letter == "zaaj" and (lichtjes.is_empty() or lichtjes[-1] != r_.figuur.toont): lichtjes.append(r_.figuur.toont)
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
	gelijk(lichtjes, [0, -1], "eerst staat Raa er, en dan landt zijn ene lichtje")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[18], {}], "uit")
	gelijk(["knikkerbaan", "knikker", "winkelbord", "kruk2", "grootijs", "jouwijs", "pot_banaan", "voor_banaan", "ijsje_0", "leitje"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["knikkerbaan#gat", "knikker#erin", "winkelbord#licht", "kruk2", "grootijs#gelikt2", "jouwijs#banaan", "pot_banaan", "niets", "niets", "niets"],
		"de knikker ligt in zijn gaatje, het bord geeft licht, de beer heeft twee krukken, en jij hebt bananenijs")
	gelijk([r.wereld.dier("beer").plaat, r.wereld.dieren().keys().filter(func(w: String) -> bool: return not w in ["speler", "maatje"])], ["beer@krukken", ["wasbeer", "beer"]], "de beer zit goed")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["sjien", "thaa", "zaaj"], "aan het eind zwaaien de letters van dit verhaal")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("zaaj"), h.regie.wereld.ding("knikkerbaan")["naam"]], [18, Staat.BEGIN[18]["tas"], false, "knikkerbaan"], "het begint weer vooraan, zonder Zaaj")
	await _eind()

## Doet het kind niets bij de bij en de ijskar, dan gebeurt het na een paar tellen toch, en zegt niemand er iets van.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(18, H18Stand.bij("kathier"))
	var r: Regie = h.regie
	await _wacht(func() -> bool: return "kathier" in r.stappen, "het bord van de ijskar komt vanzelf")
	gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint") or z == "tik_op_mij"), [], "en niemand zei er iets van: %s" % [zinnen])
	await _eind()

## Schrijft het kind in het eerste gat Laam, dan wordt het amandelijs. Een heel andere letter komt alleen kijken, en Stip zegt op wie het bord wacht.
func test_amandelen() -> void:
	_met_microfoon("goed")
	await _in(18, H18Stand.bij("smaak"))
	var r: Regie = h.regie
	if await _tot("smaak", "tik"):
		_tik_op("voor_amandel")
		if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak), "het kaartje"):
			await _wacht(func() -> bool: return "fluister:lawz:voor_amandel" in zinnen, "het kaartje fluistert wat er dan komt te staan")
			r.vlak.andere.emit("bekend", "baa")
			await _wacht(func() -> bool: return "bord_wacht_op_miem_of_laam" in zinnen, "Stip zegt op wie het bord wacht")
			r.vlak.klaar.emit({"letter": "laam", "hulp": "pijlen"})
			await _wacht(func() -> bool:
				if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return "lawz_dat_zijn_amandelen" in zinnen, "Laam past ook")
			await _wacht(func() -> bool: return r.wereld.ding("jouwijs")["naam"] == "jouwijs#amandel", "jouw ijs is van amandelen")
	await _eind()

## Weet het kind bij de ijskar niet wie het hoort, dan zegt Stip waar het te vinden is, en niet wie het is.
func test_hints_bij_de_ijskar() -> void:
	_met_microfoon("goed")
	await _in(18, H18Stand.bij("kabier"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "het kind kiest de lichtjes"):
		await _wacht(func() -> bool: return "hint_letters_met_lichtjes_onder" in zinnen, "de tweede hint")
		waar("hint_in_je_boekje" in zinnen, "eerst je boekje: %s" % [zinnen])
	await _eind()

## Met een rondje zegt de toeter een keer "b". Met het dubbel-teken stoot hij twee keer, en geen van beide wordt afgekapt.
func test_de_toeter_stoot_twee_keer() -> void:
	_met_microfoon("goed")
	await _in(18, H18Stand.bij("kruk"))
	await _tot("doebb")
	gelijk(stemmen.filter(func(s: String) -> bool: return s.begins_with("ar/klank_baa")), ["ar/klank_baa", "ar/klank_baa", "ar/klank_baa", "ar/klank_baa"], "de kruk fluistert \"b\", met het rondje klinkt het een keer, en met het dubbel-teken twee keer")
	await _eind()
