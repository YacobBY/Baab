# SPDX-License-Identifier: GPL-3.0-or-later
extends H33Echt
## Hoofdstukje 33 in echte tijd, met een vinger op het glas: van de mand die doortrekt tot iedereen een snoepje heeft.

const KIJKT := 17.5                    ## s: langer kijkt het kind nooit alleen maar
const STIL := 6.0                      ## s: langer zegt er nooit niemand iets

func test_van_begin_tot_eind() -> void:
	_met_microfoon("goed")
	await _in(33)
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
	waar(r._gespeeld > 100.0 and r._gespeeld < 390.0, "hoogstens zes en een halve minuut: %.0f tellen" % r._gespeeld)
	waar(stil[1] < STIL, "er is altijd gauw weer iemand aan het woord: %.1f tellen niemand bij %s" % [stil[1], stil[3]])
	gelijk(samen, {}, "nooit meer dan twee dieren naast jou en Stip")
	gelijk(Geluid.mist, [], "elk geluid is er")
	gelijk([Staat.gegevens["klaar"], Staat.gegevens["gebleven"]], [[33], {}], "uit")
	gelijk(["trommel", "gordijn", "brillendoos", "plank", "snoepdoos", "kussen", "mand"].map(func(d: String) -> String: return r.wereld.ding(d)["naam"]),
		["trommel#licht", "gordijn#licht", "brillendoos#open", "plank#licht", "snoepdoos#open", "kussen#kleed", "niets"], "zo ziet de kamer er aan het eind uit")
	gelijk([r.reis.dieren["wachter"]["plaat"], r.reis.dieren["maatje"]["plaat"]], ["wachter@bril", "stip@snoep"], "de wachter ziet je, en Stip heeft haar wangen vol")
	if await _wacht(func() -> bool: return r._boven.get_node_or_null("slot/nogeens") != null, "de knoppen"):
		gelijk(r._boven.get_node("slot").letters.map(func(f: LetterFiguur) -> String: return f.letter), ["saad", "taa_dik", "dhaa_dik"], "aan het eind zwaaien de drie dikke letters")
		_tik_midden(r._boven.get_node("slot/nogeens"))
		await _wacht(_ander_verhaal.bind(r.get_instance_id()), "nog eens")
		gelijk([h.regie.nummer, Staat.is_thuis("dhaa_dik"), h.regie.wereld.ding("snoepdoos")["naam"]], [33, false, "niets"], "het begint weer vooraan, zonder Zaa en zonder snoepdoos")
	await _eind()

## De reuzenschaduw doet wat Zafir doet: hupt hij, dan hupt de schaduw; vliegt hij naar de trommel, dan is de schaduw weg.
func test_de_schaduw_is_van_zafir() -> void:
	_met_microfoon("goed")
	await _met(tot("raam"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and r._wacht["wat"] == "raam", "het verhaal wacht op het raam"):
		var s: Sprite2D = r.wereld.ding("schaduw")["s"]
		var hommel: Sprite2D = r._script._hommel
		await _s(0.3)
		var hoogst := [s.position.y, s.position.y, hommel.position.y, hommel.position.y]
		await _wacht(func() -> bool:
			hoogst[0] = minf(hoogst[0], s.position.y)
			hoogst[2] = minf(hoogst[2], hommel.position.y)
			return hoogst[1] - hoogst[0] > 8.0, "de schaduw hupt vanzelf mee")
		waar(hoogst[3] - hoogst[2] > 6.0, "omdat Zafir hupt: %s" % [hoogst])
		await _tot("zaa")
		await _wacht(func() -> bool: return s.modulate.a < 0.1, "bij de trommel is er geen schaduw meer")
		await _tot("doos", "tik")
		await _s(4.0)
		waar(s.modulate.a > 0.9, "en op de vensterbank weer wel: %s" % s.modulate.a)
	await _eind()

## Een tik op Zafir zelf telt ook als het raam.
func test_een_tik_op_de_hommel() -> void:
	_met_microfoon("goed")
	await _met(tot("raam"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and r._wacht["wat"] == "raam", "het verhaal wacht op het raam"):
		_tik(r.wereld.op_scherm(r._script._hommel.plek() - Vector2(0, 6)))
		await _wacht(func() -> bool: return "het_is_maar_een_hommel" in zinnen, "Stip ziet hem ook")
	await _eind()

## Het kind deelt het snoep uit: wie het aantikt krijgt er een. En wie niets doet ziet het vanzelf rondgaan.
func test_snoep_uitdelen() -> void:
	_met_microfoon("goed")
	await _met(tot("snoep"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and r._wacht["wat"] == "snoepdoos", "de doos"): _tik_op("snoepdoos")
	if await _wacht(func() -> bool: return r.is_af("snoep_speler") and r.wachten.wacht_nu and r.wachten._raak == null, "jij hebt er een"): _tik_op("dier:baba")
	await _wacht(func() -> bool: return r.is_af("snoep_baba"), "Baba kreeg er een")
	gelijk([r.is_af("snoep_maatje"), r.is_af("snoep_wachter")], [false, false], "en de anderen nog niet")
	await _wacht(func() -> bool: return "nu_heb_ik_echt_een_ei" in zinnen, "de rest gaat vanzelf rond")
	gelijk(r.reis.dieren["maatje"]["plaat"], "stip@snoep", "Stip heeft haar wangen vol")
	await _wacht(func() -> bool: return r._stap == "klaar", "en het verhaal gaat ook vanzelf verder")
	await _eind()

## Alif klinkt net als Jaa zonder lichtjes: hij komt kijken, en Stip zegt wie er staat. En lichtjes eronder mogen niet: die slapen.
func test_alif_waar_jaa_hoort() -> void:
	_met_microfoon("goed")
	await _met(tot("op"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r._spreekt == "", "schrijven"):
		gelijk(r._wacht["wat"], "jaa_kaal", "het kind schrijft Jaa zonder lichtjes")
		r._andere("bekend", "alif")
		await _wacht(func() -> bool: return "hoi_alif_hier_staat_jaa" in zinnen, "Hoi Alif! Hier staat Jaa")
		waar(not "hoi_alif_kijken" in zinnen, "en verder niets: %s" % [zinnen])
		await _wacht(func() -> bool: return r._spreekt == "", "stil")
		var zegt := func() -> void: await r.zeg_nog("slapen", 2, r.vlak)
		zegt.call()
		await _wacht(func() -> bool: return "die_slapen_laat_ze_maar" in zinnen, "Die slapen. Laat ze maar.")
	await _eind()

## Zet het kind bij Zaa geen lichtje, dan staat er de dikke Taa, en die groet.
func test_een_dikke_taa_zonder_lichtje() -> void:
	_met_microfoon("goed")
	await _met(tot("thuis"))
	var r: Regie = h.regie
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r._spreekt == "", "schrijven"):
		await r.zeg_nog("taa_dik", 1, r.vlak)
		await _wacht(func() -> bool: return "hoi_taa_dik_nog_een_lichtje" in zinnen, "Hoi dikke Taa! Nu nog een lichtje.")
	await _eind()
