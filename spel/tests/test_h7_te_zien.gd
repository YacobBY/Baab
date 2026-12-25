# SPDX-License-Identifier: GPL-3.0-or-later
extends H7proef
## Wat er in de tuin gebeurt is ook te zien, op elk scherm: niemand staat voor de strikken, de koppen of een bord, en van dichtbij is alles in beeld.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]
const GEZICHT := {"rana": Rect2(-13, -24, 26, 22), "noera": Rect2(-13, -24, 26, 22), "yara": Rect2(-13, -24, 26, 22)}      ## van een kop in het bed, vanaf zijn punt (kunstpixels)

func _beeld_vrij() -> Rect2: return Rect2(0, 0, h.regie.wereld.size.x, h.regie.paneel.position.y)

## Wie er staat, zonder het puntje van zijn oren en zijn staart.
func _lijven() -> Array: return h.regie.wereld.dieren().keys().map(func(id: String) -> Array: return [id, _vak(id).grow(-7.0 * h.regie.wereld.maat())])

func _niemand_ervoor(wat: String, vak: Rect2, hoogstens := 0.12) -> void:
	for q: Array in _lijven(): waar(_onder(vak, q[1]) <= hoogstens, "%s: %s staat niet voor %s (%.2f)" % [h.size, q[0], wat, _onder(vak, q[1])])
	waar(_onder(vak, _beeld_vrij()) > 0.98, "%s: %s is in beeld: %s van %s" % [h.size, wat, vak, _beeld_vrij()])

## Het kind zoekt de zusjes: de drie strikken, het bord en de ton zijn te zien, en niemand staat ervoor.
func test_de_strikken() -> void:
	for maat in MATEN:
		var r := await _na("zusjes", maat)
		if await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and _alles_staat_stil(), "waar zijn ze?"):
			for s: String in ["strik_rood", "strik_geel", "strik_blauw"]: _niemand_ervoor(s, _hier(r.wereld.vlak_van(s)))
			_niemand_ervoor("het bord", _hier(Rect2(116, 207, 41, 24)))
			_niemand_ervoor("de tuinman", _hier(Rect2(r.wereld.dier("tuinman").vlak().position + Vector2(10, 14), Vector2(26, 18))), 1.0)
		await _eind()

## De koppen komen van dichtbij boven de bloemen uit: alle drie in beeld, en Stip staat ernaast te schrikken.
func test_de_koppen() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("banaat", maat)
		if await _wacht(func() -> bool: return r._spreekt == "noera_er_staat_meisjes" and _alles_staat_stil(), "Noera praat"):
			for id: String in GEZICHT:
				var p: Array = r.kade["bed"][id]
				_niemand_ervoor("de kop van " + id, _hier(Rect2(GEZICHT[id].position + Vector2(p[0], p[1]), GEZICHT[id].size)))
			_niemand_ervoor("het bord", _hier(Rect2(116, 207, 41, 24)))
			gelijk(r.wereld._zoom.z, 2.0, "van dichtbij")
			await _wacht(func() -> bool: return r._spreekt == "tuinman_die_worden_nat" and _alles_staat_stil(), "de tuinman praat")
			waar(_beeld_vrij().grow(4.0).encloses(_vak("tuinman", 0.9)), "%s: en dan zie je de tuinman weer: %s" % [maat, _vak("tuinman", 0.9)])
		await _eind()

## Na de plons staan ze alle vijf op een rij, en niemand staat helemaal achter een ander.
func test_iedereen_nat() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("ruilen", maat)
		await _tikt("dier:tuinman")
		if await _wacht(func() -> bool: return r._spreekt == "yara_allemaal_even_nat", "iedereen is nat"):
			await _s(0.5)                                     # ze stapt nog naar voren (praten.gd): in het eerste beeld staat ze half achter Noera
			var allen := ["speler", "maatje", "noera", "yara", "rana", "tuinman"]
			for wie: String in allen:
				waar(_beeld_vrij().grow(6.0).encloses(_vak(wie, 0.8)), "%s: %s is in beeld: %s" % [maat, wie, _vak(wie, 0.8)])
				for ander: String in allen: if ander != wie: waar(_onder(_vak(wie).grow(-8.0), _vak(ander).grow(-8.0)) < 0.4, "%s: %s staat niet achter %s (%.2f)" % [maat, wie, ander, _onder(_vak(wie).grow(-8.0), _vak(ander).grow(-8.0))])
			waar(r._boven.get_children().any(func(n: Node) -> bool: return n is Druppels), "en er zitten druppels op het glas")
		await _eind()

## Veegt het kind over een druppel op het glas, dan loopt die meteen naar beneden.
func test_het_scherm_droogvegen() -> void:
	_met_microfoon("goed")
	var r := await _na("ruilen")
	await _tikt("dier:tuinman")
	if await _wacht(func() -> bool: return r._boven.get_children().any(func(n: Node) -> bool: return n is Druppels), "druppels op het glas"):
		_vaart(2.0)
		await _s(0.5)
		var glas: Druppels = r._boven.get_children().filter(func(n: Node) -> bool: return n is Druppels)[0]
		var hier: Array = glas._l.filter(func(q: Dictionary) -> bool: return q["p"].y < r.paneel.position.y - 20.0 and q["loopt"] > glas._t + 1.0)
		waar(hier.size() > 5, "er zitten er genoeg: %d" % hier.size())
		var een: Dictionary = hier[0]
		_tik(r.wereld.get_global_transform() * een["p"])
		await _s(0.2)
		waar(een["loopt"] <= glas._t, "de druppel onder zijn vinger loopt weg")
		waar(hier.any(func(q: Dictionary) -> bool: return q["loopt"] > glas._t), "en de andere zitten er nog")
	await _eind()

## Bij de boom: het bord van de boom en het paadje zijn te zien, en Stip staat voor geen van beide.
func test_de_boom_en_het_paadje() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("kriebel", maat)
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "moerbeiboom"} and _alles_staat_stil(), "het verhaal wacht op de boom"):
			_niemand_ervoor("het bord van de boom", _hier(Rect2(6, 211, 41, 34)))
			_niemand_ervoor("het bord van het bed", _hier(Rect2(116, 207, 41, 24)))
		await _eind()
		r = await _na("bessen", maat)
		if await _wacht(func() -> bool: return r._spreekt == "wat_is_dat_daar" and _alles_staat_stil(), "wat is dat daar?"):
			_niemand_ervoor("het paadje", _hier(Rect2(54, 210, 24, 34)), 0.3)
		await _eind()
