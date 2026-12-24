# SPDX-License-Identifier: GPL-3.0-or-later
extends Roepproef
## Roepen in echte tijd: hoe lang het wacht, wat er intussen gebeurt, en een kind dat overal op tikt.

## Zes tellen niets: zacht zijn naam. Nog eens zes: het tekenvlak. Dan springt de geschreven letter naar de grote, die roept hard, en pas als de lichtjes er zijn worden
## de letters op de borden goud. De volgende letter roept na een korte beurt zelf.
func test_een_stil_kind() -> void:
	await _plek([], "stil")
	var begon := tijd
	var t := {}
	var eerst := func(wat: String, zo: bool) -> void: if zo and not t.has(wat): t[wat] = tijd - begon
	await _doe(r.wek.bind(["baa", "alif"]), func() -> void:
		eerst.call("oor", r._wacht["soort"] == "roep")
		eerst.call("vlak", r._wacht["soort"] == "schrijf")
		eerst.call("goud", RoepPlek.wakker(r).has("a"))
		eerst.call("vliegt", r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is Roepen.Lichtjes)))
	var naam: float = zei["ar/naam_baa"][0] - begon
	waar(naam - t["oor"] > 5.5 and naam - t["oor"] < 8.0, "zes tellen, dan zijn naam: %.1f" % (naam - t["oor"]))
	waar(t["vlak"] - naam > 6.0 and t["vlak"] - naam < 9.0, "nog eens zes, dan het tekenvlak: %.1f" % (t["vlak"] - naam))
	waar(t["goud"] - t["vliegt"] > 0.7, "de lichtjes vliegen eerst: %.2f" % (t["goud"] - t["vliegt"]))
	gelijk(zei["ar/naam_baa"][1], Praten.ZACHT, "voorzeggen gaat zacht")
	gelijk(stemmen.filter(func(s: String) -> bool: return s.begins_with("ar/")), ["ar/naam_baa", "ar/naam_baa", "ar/naam_alif"], "wat de letters zeiden")
	gelijk(RoepPlek.wakker(r), {"a": "baa", "b": "alif", "c": "alif", "d": "alif baa"}, "wie er wakker is")
	_niet_afgekapt("stil")
	await _eind()

## Het kind tikt op alles terwijl het oor openstaat: op de grote letter, een speldje, Nabil en de krab. Alles beweegt, en niemand zegt iets: dan zou het oor dichtgaan.
func test_tikken_terwijl_het_oor_luistert() -> void:
	await _plek([])
	await _doe(r.zeg.bind("nabil_kan_niet_weg"))
	stemmen.clear()
	Oor.na_s = 2.5
	var deed := []
	Oor.tijdens = func() -> void:
		_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(r.figuur.position))
		deed.append(r.figuur._doet)
		_tik_midden(r.paneel.vakje("speld/alif"))
		_tik_op("dier:nabil")
		_tik_op("krab")
	await _doe(r.wek.bind(["baa"]))
	gelijk([deed, Oor.gevraagd.size(), stemmen], [["stuiter"], 1, ["ar/naam_baa"]], "een beurt, en een stem")
	await _eind()

## Een tik op Stip: de letter zegt meteen zijn naam. Nog een, en het tekenvlak komt.
func test_een_tik_op_stip_helpt() -> void:
	await _plek([], "stil")
	var begon := tijd
	var tikken := [0]
	var straks := [0.0]
	await _doe(r.roepen.bind("baa"), func() -> void:
		if r._wacht["soort"] != "roep" or tijd < straks[0]: return
		straks[0] = tijd + 1.0
		tikken[0] += 1
		_tik_op("dier:maatje"))
	gelijk(tikken[0], 2, "twee tikken")
	waar(zei["nl/schrijf_in_de_lucht"][0] - begon < 6.0, "geen twaalf tellen wachten: %.1f" % (zei["nl/schrijf_in_de_lucht"][0] - begon))
	await _eind()

## Zegt het spel iets terwijl het kind mag roepen (na een tik op de toren), dan begint het stil zijn daarna opnieuw te tellen, en gaat er niets verloren. Staat de letter groot
## in beeld, dan is dat de les, en zegt Stip niets over de toren.
func test_stip_zegt_iets_tussendoor() -> void:
	await _plek(["goed"])
	r.grapjes = {"toren": ["de_lamp_is_uit"]}
	Oor.na_s = 1.5
	Oor.tijdens = func() -> void: _tik_op("toren")
	gelijk(await _doe(r.roepen.bind("raa", Rect2(130, 60, 100, 100))), "goed", "het kind riep")
	gelijk(stemmen, ["nl/de_lamp_is_uit", "ar/naam_raa"], "en de letter roept terug")
	r._zei_bij.clear()
	stemmen.clear()
	await _doe(r.roepen.bind("raa"))
	gelijk(stemmen, ["ar/naam_raa"], "en nu alleen de letter")
	await _eind()

# ------------------------------------------------------------------ bootjes

## Een echte vinger op het andere zeil, terwijl het tekenvlak er staat: dan vraagt het die letter, en springt hij naar dat zeil.
func test_het_andere_zeil() -> void:
	await _plek([], "stil", false)
	r.zoom("zee")
	schrijft = false
	var getikt := [0.0]
	var uit: Variant = await _doe(r.roep_bootjes.bind(["alif", "raa"]), func() -> void:
		if r._wacht["soort"] != "schrijf" or r.vlak == null: return
		if getikt[0] == 0.0:
			getikt[0] = tijd
			waar(r.vlak.teken == "alif_los" and r.bootjes[0].self_modulate == Color.WHITE, "eerst Alif")
		elif not schrijft and tijd - getikt[0] > 1.5:
			schrijft = true
			waar(not r.vlak.get_global_rect().has_point(_zeil(1)), "het zeil staat boven het tekenvlak")
			_tik(_zeil(1)))
	gelijk([uit, Staat.gegevens["geschreven"].keys()], ["raa", ["raa"]], "Raa geschreven, en zijn bootje komt")
	waar(r.vlak == null and r._boven.get_children().filter(func(n: Node) -> bool: return n is TekenVlak and not n.is_queued_for_deletion()).is_empty(), "en er blijft geen tekenvlak staan")
	waar(r.bootjes.all(func(b: Bootje) -> bool: return b.self_modulate.is_equal_approx(Color.WHITE)) or await _wacht(func() -> bool: return r.bootjes[0].self_modulate.is_equal_approx(Color.WHITE), "het andere bootje"), "allebei weer gewoon")
	await _eind()

## Met een stem gaat het vlug: het goede bootje roept meteen terug.
func test_het_bootje_dat_het_oor_hoorde() -> void:
	await _plek(["goed:naam_raa", "stem", "stem"])
	r.zoom("zee")
	var begon := tijd
	gelijk(await _doe(r.roep_bootjes.bind(["alif", "raa"])), "raa", "eerst Raa")
	waar(tijd - begon < 5.0, "in een paar tellen: %.1f" % (tijd - begon))
	gelijk(await _doe(r.roep_bootjes.bind(["alif"])), "alif", "dan Alif")
	gelijk(stemmen, ["ar/naam_raa", "ar/klank_alif", "ar/naam_alif"], "wat er klonk")
	await _eind()

# ------------------------------------------------------------------ weggaan, draaien, weglopen

## Weg op elk lastig moment: het is meteen stil, en er gaat niets stuk.
func test_weggaan() -> void:
	for q: Array in [["roep", func() -> bool: return r._wacht["soort"] == "roep"], ["schrijf", func() -> bool: return r._wacht["soort"] == "schrijf"],
			["de letter komt van de tas", func() -> bool: return r.figuur != null and is_instance_valid(r.figuur) and not r.figuur.visible],
			["de lichtjes vliegen", func() -> bool: return r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is Roepen.Lichtjes)]]:
		await _plek(["stil", "stil", "goed"] if q[0] == "schrijf" else ["goed"])
		_los(r.wek.bind(["baa", "alif"]))
		if await _wacht(q[1], q[0]):
			for i in 2: h.terug()
			await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
			stemmen.clear()
			await _s(4.0)
			gelijk(stemmen, [], "weg terwijl %s: bij de deur is het stil" % q[0])
		await _eind()

## Het toestel draait terwijl de letter groot in beeld staat, en terwijl het kind in de lucht schrijft: alles staat weer goed, en de streken zijn er nog.
func test_draaien() -> void:
	await _plek([], "stil", false, Vector2i(540, 720))
	schrijft = false
	_los(r.wek.bind(["baa"]))
	if await _wacht(func() -> bool: return r._wacht["soort"] == "zelf", "de letter staat er"):
		_vaart(1.0)
		await _s(0.2)
		_vp.size = Vector2i(480, 640)
		await _beeld()
		await _beeld()
		var f := r.figuur
		var vak := Rect2(r.wereld.op_scherm(f.position) + f.ruimte().position, f.ruimte().size)
		waar(Rect2(Vector2.ZERO, Vector2(480, r.paneel.position.y)).encloses(vak), "de letter staat helemaal in beeld: %s boven %.0f" % [vak, r.paneel.position.y])
		waar(absf(f.scale.x * r.wereld.maat() - 1.0) < 0.01, "en is even groot")
		_vaart(SNEL)
	if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "het tekenvlak"):
		await _s(0.6)
		var v := r.vlak
		_pen_neer(v, v._punt[0])
		for i in range(1, v._punt.size() / 2): _pen_naar(v, v._punt[i])
		_pen_op(v)
		_vp.size = Vector2i(540, 720)
		await _s(1.4)
		gelijk([v.get_rect(), r.vlak == v, v._lijnen.size()], [r.roep.lucht_vak(), true, 1], "het tekenvlak ligt goed, met wat het kind al schreef")
		schrijft = true
		await _doe(func() -> void: await r.tot(func() -> bool: return r.figuur == null, 60.0))
		gelijk(RoepPlek.wakker(r), {"a": "baa", "d": "baa"}, "en daarna gaat het gewoon door")
	await _eind()

## Loopt het kind naar een andere plek, dan luistert hier niemand meer; komt het terug, dan gaat het verder.
func test_even_naar_een_andere_plek() -> void:
	await _plek(["weg", "goed"])
	var plek: Dictionary = r.wereld.plek
	Oor.tijdens = func() -> void: if Oor.gevraagd.size() == 1: r.wereld.plek = plek.merged({"id": "plein"}, true)
	var uit := []
	(func() -> void: uit.append(await r.roepen("baa"))).call()
	await _s(8.0)
	gelijk([uit, Oor.gevraagd.size()], [[], 1], "op het plein vraagt niemand om Baa")
	r.wereld.plek = plek
	await _wacht(func() -> bool: return not uit.is_empty(), "terug op de kade")
	gelijk(uit, ["goed"], "en dan gaat het verder")
	await _eind()

## Hangt er een ander woord op het bord terwijl het lichtje nog onderweg is, dan landt het gewoon nergens.
func test_een_ander_bord_terwijl_het_lichtje_vliegt() -> void:
	await _plek([])
	_los(r.maak_wakker.bind("baa"))
	await _s(0.4)
	r.opschrift("a", "naab")
	await _s(3.0)
	gelijk(r.borden().size(), 5, "vijf borden")
	waar(r._opschriften["d"].is_wakker(3), "de andere Baa is wakker")
	await _eind()

## Uit het hoofd schrijven, en het weet niet meer hoe: een tik op het speldje, en de letter licht even op in het tekenvlak.
func test_een_speldje_als_hulp() -> void:
	for l: String in ["baa", "alif"]:
		await _plek([])
		schrijft = false
		_los(r.schrijf.bind("baa", "los", "hoofd"))
		if await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "het tekenvlak"):
			await _s(1.0)
			_tik_midden(r.paneel.vakje("speld/" + l))
			var schim := [0.0]
			var tot := tijd + 1.2
			while tijd < tot:
				await _beeld()
				schim[0] = maxf(schim[0], r.vlak._schim)
			gelijk(schim[0] > 0.5, l == "baa", "een tik op %s" % l)
		await _eind()
