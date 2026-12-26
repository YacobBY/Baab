# SPDX-License-Identifier: GPL-3.0-or-later
extends H13proef
## Wat er op de markt gebeurt is ook te zien, op elk scherm: niemand staat voor een bord, de pan, het doek of de mand als het kind daarop moet tikken, en Nabil en Rana zijn in beeld als ze praten.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(768, 1024)]

func _hier(px: Rect2) -> Rect2: return Rect2(h.regie.wereld.op_scherm(px.position), px.size * h.regie.wereld.maat())
func _onder(a: Rect2, b: Rect2) -> float: return a.intersection(b).get_area() / a.get_area()
func _vak(id: String) -> Rect2: return _hier(h.regie.wereld.dier(id).vlak())
func _beeld_vrij() -> Rect2: return Rect2(0, 0, h.regie.wereld.size.x, h.regie.paneel.position.y)
func _stil() -> bool:
	var w: Scherm = h.regie.wereld
	return not w.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()) and absf(w._zoom.x - w._zoom.z) < 0.01

func _bord(waar: String) -> Rect2:
	var b: Dictionary = h.regie.kade["borden"][waar]
	return _hier(Rect2(b["midden"][0] - b["breed"] * 0.5, b["midden"][1] - b["hoog"] * 0.5, b["breed"], b["hoog"]))

func _niemand_ervoor(wat: String, vak: Rect2, hoogstens := 0.1) -> void:
	for id: String in h.regie.wereld.dieren(): waar(_onder(vak, _vak(id).grow(-6.0 * h.regie.wereld.maat())) <= hoogstens, "%s: %s staat niet voor %s (%.2f)" % [h.size, id, wat, _onder(vak, _vak(id).grow(-6.0 * h.regie.wereld.maat()))])
	waar(_onder(vak, _beeld_vrij()) > 0.95, "%s: %s is in beeld" % [h.size, wat])

func test_waar_het_kind_op_tikt() -> void:
	for maat in MATEN:
		for q: Array in [["laden", false, "doek"], ["grom", false, "moenier"], ["dadels", false, "pan"], ["samak", true, "doek"], ["samak", false, "dier:haan"], ["allebei", false, "mand"]]:
			var r := await _na(q[0], q[1], maat)
			if await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r._wacht["wat"] == q[2] and _stil(), "het verhaal wacht op %s" % q[2]):
				if q[2] != "dier:haan": _niemand_ervoor(q[2], _hier(r.wereld.vlak_van(q[2])), 0.12)
				for b: String in ["viskraam", "dadelkraam", "haan", "mand"]: _niemand_ervoor("het bord " + b, _bord(b))
			await _eind()

## Nabil met zijn kist bij de viskraam, en Rana tussen de dadels: ze staan er zolang ze praten, en niemand staat voor hun gezicht.
func test_wie_er_praat() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		var r := await _na("pan", true, maat)
		await _wacht(func() -> bool:
			if is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
			return r._spreekt == "nabil_samak_vis", "Nabil praat")
		var n := _vak("nabil")
		waar(_onder(n, _beeld_vrij()) > 0.9, "%s: Nabil is in beeld: %s" % [maat, n])
		for id: String in ["speler", "maatje"]: waar(_onder(n.grow(-12.0), _vak(id).grow(-8.0)) < 0.25, "%s: %s staat niet voor Nabil (%.2f)" % [maat, id, _onder(n.grow(-12.0), _vak(id).grow(-8.0))])
		await _eind()
		_met_microfoon("goed")
		r = await _na("lichtjes", false, maat)
		if await _wacht(func() -> bool: return r._spreekt == "rana_dus_gromde_ik", "Rana praat"): waar(_onder(_vak("rana"), _beeld_vrij()) > 0.95, "%s: Rana is in beeld: %s" % [maat, _vak("rana")])
		await _eind()

## De letter die uit het ding stapt is helemaal te zien, met zijn ogen.
func test_miem_en_sien() -> void:
	for maat in MATEN:
		for q: Array in [["grom", "moenier", "miem"], ["dadels", "pan", "sien"]]:
			_met_microfoon("goed")
			var r := await _na(q[0], false, maat)
			await _tikt(q[1])
			if await _wacht(func() -> bool: return r._spreekt == "roep_zijn_naam" and is_instance_valid(r.figuur), "%s heeft ogen" % q[2]):
				var f: LetterFiguur = r.figuur
				var vak := _hier(Rect2(f.position + f.ruimte().position * f.scale, f.ruimte().size * f.scale))
				waar(_beeld_vrij().encloses(vak), "%s: %s is helemaal in beeld: %s in %s" % [maat, q[2], vak, _beeld_vrij()])
			await _eind()
