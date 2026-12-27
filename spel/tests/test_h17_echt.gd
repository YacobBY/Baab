# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 17 in echte tijd, met een vinger op het glas: van de zucht tot het lege bakje.

const KIJKT := 20.0                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(17)
	var r: Regie = h.regie
	Geluid.mist.clear()
	var stil := [0.0, 0.0, tijd, ""]   # nu, de langste, en waar
	var k := Kijkt.new()
	var samen := {}                    # wie er samen in beeld waren, als dat er te veel zijn
	var lichtjes: Array = []           # wie er boven het bakje hing, en met hoeveel lichtjes
	var uilen := false                 # hun gele ogen zijn nooit te zien waar het kind lichtjes telt
	await _tot("klaar", "", func(r_: Regie) -> void:
		k.van(r_, tijd)
		if r_.op_plek() and Zwerfproef.te_veel_dieren(r_.wereld.dieren().keys()): samen[str(r_.wereld.dieren().keys())] = true
		if is_instance_valid(r_.figuur) and r_.figuur.letter in ["taa", "thaa"]:
			var nu := [r_.figuur.letter, r_.figuur.toont]
			if lichtjes.is_empty() or lichtjes[-1] != nu: lichtjes.append(nu)
			uilen = uilen or Beerhut.er_zijn_uilen(r_)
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
	gelijk(lichtjes, [["taa", -1], ["thaa", 2], ["thaa", -1]], "eerst Taa met twee, en dan landt de derde")
	waar(not uilen, "zolang duiken de uilen onder de deken")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[17], {}], "uit")
	gelijk(["bedbord", "raampje", "knoflook", "sloffen", "ijsje"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]), ["bedbord#licht", "raampje#dicht", "knoflook", "sloffen", "ijsje#weg"], "alles hangt en staat weer op zijn plaats, en het bakje is mee")
	gelijk([r.reis.dieren["beer"]["staplek"], r.reis.dieren["beer"]["plaat"]], ["beer_bed", "beer@bed"], "de beer slaapt")
	gelijk(r._opschriften["bed"].woord, "nawm", "en dat staat ook op zijn bed")
	waar(not stemmen.any(func(s: String) -> bool: return s.begins_with("nl/beer") and s.ends_with("afgekapt")), "de beer praat altijd uit: %s" % [stemmen.filter(func(s: String) -> bool: return s.ends_with("afgekapt"))])
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["sjien", "thaa"], "aan het eind zwaaien Sjien en Thaa")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.tas, Staat.is_thuis("thaa"), h.regie.wereld.ding("ijsje")["naam"], h.regie._opschriften["bed"].woord], [17, Staat.BEGIN[17]["tas"], false, "ijsje#vol", "boem"], "het begint weer vooraan, zonder Thaa, met een vol bakje")
	await _eind()

## Doet het kind niets bij de deken, de snuit, de knoflook en het lege bakje, dan gebeurt het na een paar tellen toch, en zegt niemand er iets van.
func test_toekijken_mag() -> void:
	_met_microfoon("goed")
	await _in(17)
	var r: Regie = h.regie
	var wachtte := {}
	var laatst := [tijd]
	await _wacht(func() -> bool:
		if r._wacht["soort"] == "tik": wachtte[r._wacht["wat"]] = float(wachtte.get(r._wacht["wat"], 0.0)) + minf(tijd - laatst[0], 0.5)
		laatst[0] = tijd
		return r._wacht["soort"] == "schrijf", "de uilen zijn er, en het kind mag schrijven")
	gelijk(wachtte.keys(), ["deken"], "het verhaal wachtte alleen op de deken")
	waar(wachtte.get("deken", 0.0) > 3.0 and wachtte.get("deken", 0.0) < 12.0, "een paar tellen: %s" % wachtte)
	gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint") or z == "tik_op_mij"), [], "en niemand zei er iets van: %s" % [zinnen])
	await _eind()

## Schrijft het kind alleen het bakje met twee bollen, dan is dat Taa. Hij groet, en Stip vraagt er nog een.
func test_twee_lichtjes_is_taa() -> void:
	_met_microfoon("goed")
	await _in(17, {"af": ["begin", "wek", "boem", "uilen", "sjien", "lik", "ijsje"], "plek": "beerhut", "dieren": {"beer": {"plek": "beerhut", "staplek": "beer", "plaat": "beer@vloer"}}})
	var r: Regie = h.regie
	if await _tot("thaa", "schrijf"):
		await _s(3.0)
		_schrijf(r.vlak)                                    # de romp
		await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak.hoeveel_lichtjes() == 3 and "en_zijn_lichtjes" in zinnen, "de romp staat er")
		await _s(1.0)
		var v: TekenVlak = r.vlak
		for i in 2: _tikje_op(v, i)
		if await _wacht(func() -> bool: return "hoi_taa_nog_een_lichtje" in zinnen, "Stip groet Taa"): waar(not Staat.is_thuis("thaa") and r._wacht["soort"] == "schrijf", "de letter staat er nog, en wacht op zijn laatste lichtje")
	await _tot("klaar")
	await _eind()

func _tikje_op(v: TekenVlak, i: int) -> void:
	var p: Vector2 = (v._op_vlak() * Schrijver.puntjes("thaa_los"))[i]
	_pen_neer(v, p)
	_pen_op(v)
