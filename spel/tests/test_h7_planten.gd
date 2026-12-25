# SPDX-License-Identifier: GPL-3.0-or-later
extends H7proef
## De vier planten in hoofdstukje 7 gaan elk op hun eigen manier (VERHAAL-2.md, hoofdstukje 2, stap 3): wie het water brengt, waar het kind op tikt, en hoe het beeld staat.

var _hoort: Array[String] = []

func _naam(ding: String) -> String: return str(h.regie.wereld.ding(ding)["naam"])
func _hoor(naam: String, _db: float) -> void: _hoort.append(naam.get_file())

## Tot het bordje van deze letter er is. Het kind schrijft hem, en roept hem.
func _schrijft(r: Regie, letter: String) -> bool:
	if not await _tot(letter, "schrijf"): return false
	_hoort.clear()
	return await _wacht(func() -> bool:
		if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)      # de romp, en dan nog elk lichtje
		return "naam_" + letter in zinnen, "%s zegt zijn naam" % letter)

func _groeit(r: Regie, nr: String) -> bool: return await _wacht(func() -> bool: return r.tuinwerk().plant(nr) != null and r.tuinwerk().plant(nr).groeit(), "de plant op stok %s groeit" % nr)

func test_baa_krijgt_water_van_de_kikker() -> void:
	Geluid.begint.connect(_hoor)
	_met_microfoon("goed")
	var r := await _na("noen")
	if await _schrijft(r, "baa"):
		await _wacht(func() -> bool: return _naam("regenton").begins_with("regenton#kikker"), "de kikker springt uit de ton")
		if await _groeit(r, "2"):
			gelijk([r.wereld._zoom.z, "plons" in _hoort, "gieten" in _hoort], [1.0, true, false], "het spat uit de ton, de tuinman giet niet, en je ziet de hele tuin: %s" % [_hoort])
			waar(not _naam("regenton").begins_with("regenton#kikker"), "en de kikker is weer weg")
	await _eind()
	Geluid.begint.disconnect(_hoor)

## Een tik op het glas, of een poosje niets: de thee gaat naar de plant. Het glas blijft leeg tot de laatste plant er staat, ook voor wie intussen weggaat.
func test_taa_krijgt_jouw_thee() -> void:
	for tikt: bool in [true, false]:
		_met_microfoon("goed")
		var r := await _na("baa")
		if await _schrijft(r, "taa") and await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "glas"}, "het glas rinkelt"):
			var begon := tijd
			if tikt:
				await _s(0.6)
				_tik_op("glas")
			await _wacht(func() -> bool: return _naam("glas") == "glas#leeg", "de thee gaat naar de plant")
			waar(tijd - begon < 3.0 if tikt else tijd - begon > 3.5 and tijd - begon < 8.0, "na %.1f tellen" % (tijd - begon))
			waar(r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is Druppels and n._kleur == Druppels.THEE), "in een boog, en het is thee")
			await _groeit(r, "3")
			if await _tot("waaw", "schrijf"): gelijk(_naam("glas"), "glas#leeg", "het blijft leeg tot de laatste er staat")
		await _eind()

## De laatste krijgt van twee kanten water. Hij heeft geen bloem, maar op zijn stok zit het kleintje. Daarna is er weer thee.
func test_waaw_en_het_kleintje() -> void:
	Geluid.begint.connect(_hoor)
	for tikt: bool in [true, false]:
		_met_microfoon("goed")
		var r := await _na("taa")
		gelijk(_naam("glas"), "glas#leeg", "wie hier terugkomt heeft nog geen thee")
		if await _schrijft(r, "waaw") and await _groeit(r, "4"):
			gelijk(["plons" in _hoort, "gieten" in _hoort], [true, true], "van de kikker en van de tuinman: %s" % [_hoort])
			if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "stok_4"}, "het kleintje kijkt om zich heen"):
				waar(is_instance_valid(r.wereld) and r.wereld._zoom.z > 1.5, "van dichtbij")
				if tikt:
					await _s(0.6)
					_tik(r.wereld.op_scherm(Vector2(103, 157)))      # op het wormpje zelf
				await _wacht(func() -> bool: return "glijdt" in _hoort, "het glijdt naar beneden")
				await _wacht(func() -> bool: return _naam("kleintje").begins_with("kleintje"), "en gaat op het hekje zitten")
			await _wacht(func() -> bool: return r.is_af("waaw") and _naam("glas") != "glas#leeg", "dan is er weer thee")
		await _eind()
	Geluid.begint.disconnect(_hoor)
