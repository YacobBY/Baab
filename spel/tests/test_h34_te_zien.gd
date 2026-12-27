# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 34 op vier schermen: wacht het verhaal op een tik, dan is dat ding helemaal in beeld, met jou en Stip. En komt het lichtje niet, dan zie je het lege raam, het puntje en Stip.

var _maat := Vector2i.ZERO
var wachtte := {}
## Dit kind wacht tot het beeld stilstaat, en tikt dan pas.
func _tik_op(wat: String) -> void:
	var r: Regie = h.regie
	if not _beeld_ligt_stil(r.wereld): return
	if not wachtte.has(wat) and not wat in ["donker_puntje", "trapgat"] and not wat.begins_with("tas:"):
		wachtte[wat] = true
		var knop: Variant = r.wereld.vlakken().get(wat if ":" in wat else "ding:" + wat)
		var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
		for wie: String in ["speler", "maatje"]:
			var hier := _op_scherm(r, r.wereld.dier(wie).vlak().grow_individual(-9, -4, -9, -10))
			if not beeld.encloses(hier): fout("op %s wacht het verhaal op %s, en %s staat half buiten beeld: %s in %s" % [_maat, wat, wie, hier, beeld])
		if knop == null or not beeld.grow(12.0 if wat == "dier:maatje" else 1.0).encloses(knop as Rect2): fout("op %s wacht het verhaal op %s, en dat is niet helemaal in beeld: %s" % [_maat, wat, knop])
	super(wat)

func _op_scherm(r: Regie, v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))

func _speel_op(maat: Vector2i) -> void:
	_met_microfoon("goed")
	await _in(34, {}, maat)
	_maat = maat
	wachtte = {}
	var zag := [false, false]
	await _tot("klaar", "", func(r: Regie) -> void:
		if not r.op_plek(): return
		if is_instance_valid(r.vlak) and is_instance_valid(r.vlak._donker_puntje) and r._wacht["wat"] == "donker_puntje" and _beeld_ligt_stil(r.wereld) and not zag[0]:
			zag[0] = true
			var boven := Rect2(0.0, 0.0, r.wereld.size.x, r.vlak.global_position.y)
			var raam := _op_scherm(r, r.wereld.vlak_van("rondraam"))
			if not boven.encloses(raam): fout("op %s zie je het lege raam niet helemaal boven het tekenvlak: %s in %s" % [maat, raam, boven])
			var s: Stipje = r._zee_("torenwerk")._stip
			zag[1] = is_instance_valid(s) and Rect2(Vector2.ZERO, r.wereld.size).encloses(Rect2(s.global_position - Vector2(20, 50), Vector2(40, 50))))
	waar(zag[0] and zag[1], "%s: het puntje bleef donker, en Stip zat ernaast: %s" % [maat, zag])
	for wat: String in ["treden", "krijtmuur", "haak_0", "dier:maatje", "lampdeur"]: waar(wachtte.has(wat), "%s: het verhaal wachtte op %s: %s" % [maat, wat, wachtte.keys()])
	await _eind()

func test_op_een_telefoon() -> void: for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]: await _speel_op(maat)
func test_op_een_tablet() -> void: for maat: Vector2i in [Vector2i(480, 640), Vector2i(768, 1024)]: await _speel_op(maat)
