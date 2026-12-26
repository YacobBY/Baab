# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## Wat er in de leeszaal gebeurt is ook te zien, op elk scherm: Laam steekt er niet boven uit, wie een koekje wil staat bij de trommel en niet achter een ander, en de slapende leeuw is in beeld.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

func _in_beeld(wat: String, vak: Rect2, deel := 0.98) -> void: waar(_onder(vak, _beeld_vrij()) > deel, "%s: %s is in beeld: %s van %s" % [h.size, wat, vak, _beeld_vrij()])

## Wie er staat, zonder het puntje van zijn oren en zijn staart.
func _niemand_ervoor(wat: String, vak: Rect2, zonder: Array = [], hoogstens := 0.15) -> void:
	for id: String in h.regie.wereld.dieren():
		if id in zonder: continue
		var ander := _vak(id).grow(-7.0 * h.regie.wereld.maat())
		waar(_onder(vak, ander) <= hoogstens, "%s: %s staat niet voor %s (%.2f)" % [h.size, id, wat, _onder(vak, ander)])

func test_laam_past_in_beeld() -> void:
	for maat in MATEN:
		var r := await _na("kasten", maat)
		await _tikt("laars")
		if await _wacht(func() -> bool: return r._spreekt == "hij_heet_laam" and is_instance_valid(r.figuur) and _alles_staat_stil(), "hij heet Laam"):
			var f := r.figuur
			var v := f.vlak()
			_in_beeld("Laam, met zijn ogen", Rect2(r.wereld.op_scherm(f.position + v.position * f.scale), v.size * f.scale * r.wereld.maat()))
			_in_beeld("de leeuw die sst zei", _hier(Rect2(r.wereld.dier("leeuw").voet() + Vector2(-20, -74), Vector2(40, 36))))
		await _eind()

func test_bij_de_trommel() -> void:
	for maat in MATEN:
		var r := await _na("trommel", maat)
		await _tikt("koektrommel")
		for wie: String in ["speler", "rana"]:
			zinnen.clear()
			if not await _wacht(func() -> bool: return "woord_laa" in zinnen and r.wereld.dier(wie).voxel.distance_to(r.wereld.staplek("rana_trommel")) < 1.0, "%s staat bij de trommel" % wie): break
			_in_beeld("de trommel", _hier(r.wereld.vlak_van("koektrommel")))
			var kop := _vak(wie, 0.4)
			_in_beeld("%s, die een koekje wil" % wie, kop)
			_niemand_ervoor(wie, kop, [wie], 0.3)
		await _eind()

## Rana heeft kruimels op haar neus, en daar staat niemand voor.
func test_de_kruimels() -> void:
	for maat in MATEN:
		var r := await _na("rondje", maat)
		if await _wacht(func() -> bool: return r._spreekt == "rana_dan_mag_het", "dan mag het"):
			await _s(0.3)
			var kop := _vak("rana", 0.6)
			_in_beeld("Rana", kop)
			_niemand_ervoor("Rana", kop, ["rana"], 0.25)
			gelijk(r.wereld.dier("rana").houding.begins_with("kruimels"), true, "met kruimels op haar neus")
		await _eind()

func test_de_leeuw_slaapt() -> void:
	for maat in MATEN:
		var r := await _na("bord", maat)
		if await _wacht(func() -> bool: return r._spreekt == "rana_dus_wel_hard" and _alles_staat_stil(), "hij kan het dus wel hard"):
			var kop := _hier(Rect2(r.wereld.dier("leeuw").voet() + Vector2(-26, -34), Vector2(52, 34)))
			_in_beeld("de kop van de leeuw", kop)
			_niemand_ervoor("de kop van de leeuw", kop, ["leeuw"])
			_in_beeld("Rana", _vak("rana", 0.7).grow(-6.0), 0.85)
		await _eind()

## Het hele hoofdstukje door, met een vinger: jij en Stip staan nooit achter elkaar, en Rana en de leeuw zijn te zien.
func test_niemand_staat_achter_een_ander() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(768, 1024)]:
		_met_microfoon("goed")
		var r := await _na("", maat)
		var zo := {}
		await _tot("klaar", "", func(r_: Regie) -> void:
			if r_.les() or r_.wereld == null or not is_instance_valid(r_.wereld) or r_.toeter_in_beeld() != null or not _alles_staat_stil() or r_.wereld.dier("maatje") == null or not r_.wereld.dier("maatje").visible: return
			for q: Array in [["speler", "maatje"], ["maatje", "speler"], ["rana", "speler"], ["rana", "maatje"]]:
				if r_.wereld.dier(q[0]) == null: continue
				var deel := _onder(_vak(q[0]).grow(-8.0 * r_.wereld.maat()), _vak(q[1]).grow(-6.0 * r_.wereld.maat()))
				if deel > 0.4: zo["%s bij %s" % [q, r_._stap]] = snappedf(deel, 0.01))
		gelijk(zo, {}, "%s: iedereen is te zien" % maat)
		await _eind()
