# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Kind
## De deur van Baba: het kind kiest zelf waar het lichtje komt. Boven is ook iemand, en dan staat er slagtand.

## Zet het lichtje boven, zolang `keer` nog niet op is; anders schrijft het gewoon goed. `elke(v)` kijkt mee op het moment dat het lichtje gezet wordt.
func _boven(over: Array, elke := Callable()) -> Callable:
	return func(r: Regie) -> bool:
		var v := r.vlak
		if r._stap != "deur" or r._wacht["soort"] != "schrijf" or v == null or not is_instance_valid(v) or v.stand()["fase"] != "schrijft" or v._pen: return false
		if not v._romp or not v._lichtjes.is_empty() or v.bord == null: return false
		if elke.is_valid(): elke.call(v)
		if over[0] <= 0: return false
		over[0] -= 1
		_pen_neer(v, v._op_vlak() * Vector2(26.0, -118.0))
		_pen_op(v)
		return true

func test_drie_keer_boven() -> void:
	var r := await _bij("deur", ["pet"])
	var gezien := []
	var bordje := func() -> Array: return r.borden().map(func(o: Opschrift) -> String: return o.woord).filter(func(w: String) -> bool: return w in ["naab", "baab"])
	await _speel_door(func() -> bool: return r.is_af("puntje"), _boven([3], func(v: TekenVlak) -> void:
		gelijk(bordje.call(), ["naab"], "zolang het kind nog kiest staat er op het plein slagtand")
		var nu := [v.gaatje, v.wenk, r.bordwerk()._erbij is LetterFiguur]
		if gezien.is_empty() or gezien[-1] != nu: gezien.append(nu)))
	gelijk(gezien, [[false, false, false], [false, false, true], [false, true, true]], "nooit een gaatje; na twee keer kijkt Baa mee, na drie keer gloeit er een zacht plekje")
	gelijk(zei.filter(func(z: String) -> bool: return z in ["nabil_ja_slagtand", "hoi_noen", "waar_zit_lichtje_van_baa", "kijk_eens_naar_baa"]),
		["nabil_ja_slagtand", "hoi_noen", "waar_zit_lichtje_van_baa", "hoi_noen", "kijk_eens_naar_baa", "hoi_noen", "kijk_eens_naar_baa"], "wat ze zeggen")
	gelijk(zei.count("stip"), 1, "Stip juicht pas als het lichtje goed ligt")
	waar(not Staat.gegevens["geschreven"].get("baa", {}).is_empty() and not Staat.gegevens["geschreven"].has("noen"), "Baa is geschreven; dat het Noen werd telt niet")
	await _speel_door(func() -> bool: return r.is_af("deur"))
	gelijk(bordje.call(), ["baab"], "en dan staat er deur")
	await _klaar()

## Gaat het kind weg als het lichtje goed ligt maar het woord nog niet gelezen is, dan hoeft het straks alleen nog te lezen.
func test_weg_voor_het_lezen() -> void:
	var r := await _bij("deur", ["pet"])
	await _speel_door(func() -> bool: return r.is_af("puntje"))
	var h := _h
	h.regie.naar_de_deur()
	h.speel(2)
	await beelden(4)
	r = h.regie
	zei.clear()
	await _speel_door(func() -> bool: return r.is_af("deur"))
	gelijk([zei.has("hier_hoort_baa"), zei.has("nabil_baab_een_deur"), Staat.gegevens["geschreven"]["baa"]["gleuf"]], [false, true, 1], "niet nog eens schrijven, wel lezen")
	await _klaar()
