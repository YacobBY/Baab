# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## Hoofdstukje 25 op vier schermen: wie er praat is ook te zien, met zijn gezicht in beeld en niemand ervoor. En wacht het verhaal op een tik, dan is het ding in beeld, en telt een tik op elke plek ervan
## waar een kind zijn vinger zet.

const EVEN_S := 0.9                    ## s: zo lang mag het beeld er nog heen schuiven
const WIE := ["baba", "nabil", "bakker"]
const WACHT := ["blad5", "dier:baba", "stadsbord", "tas:goudverf", "toren5", "verfpot5_rood", "zakken5"]

var _maat := Vector2i.ZERO
var wachtte := {}

func _tik_op(wat: String) -> void:
	var r: Regie = h.regie
	if not _beeld_ligt_stil(r.wereld): return
	if not wachtte.has(wat) and not wat.begins_with("tas:"):
		wachtte[wat] = true
		var naam := wat if ":" in wat else "ding:" + wat
		var knop: Variant = r.wereld.vlakken().get(naam)
		var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
		if knop == null or not beeld.grow(1.0).has_point((knop as Rect2).get_center()): fout("op %s wacht het verhaal op %s, en dat is niet in beeld: %s" % [_maat, wat, knop])
		else:
			var v: Rect2 = knop
			waar(minf(v.size.x, v.size.y) >= 44.0, "%s: %s is groot genoeg voor een vinger: %s" % [_maat, wat, v.size])
			waar(r.wereld._wat(v.get_center()) == naam, "%s: midden op %s telt: %s" % [_maat, wat, r.wereld._wat(v.get_center())])
			# tussen de kopjes door ligt het laken: test_h25_tikken.gd
			if wat in ["blad5", "stadsbord"]: for dx: float in [-0.3, 0.0, 0.3]: for dy: float in [-0.3, 0.0, 0.3]:
				var p := v.get_center() + v.size * Vector2(dx, dy)
				waar(r.wereld._wat(p) in ([naam, "dier:baba", "ding:tafel5"] if wat == "blad5" else [naam]), "%s: op %s telt elke plek: %s bij %s" % [_maat, wat, r.wereld._wat(p), Vector2(dx, dy)])
	elif wat.begins_with("tas:"): wachtte[wat] = true
	super(wat)

func _gezicht(r: Regie, wie: String) -> Rect2:
	var n: Node2D = r.wereld.dier(wie)
	if n == null: return Rect2()
	var v: Rect2 = n.vlak()
	return Rect2(v.position.x + v.size.x * 0.25, v.position.y + v.size.y * 0.15, v.size.x * 0.5, v.size.y * 0.35)

func _speel_op(maat: Vector2i) -> void:
	_met_microfoon("goed")
	await _na("", maat)
	var zin := [""]
	var sinds := [0.0]
	var gezien := {}
	_maat = maat
	wachtte = {}
	await _tot("klaar", "", func(r: Regie) -> void:
		var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
		if r._spreekt != zin[0]:
			zin[0] = r._spreekt
			sinds[0] = tijd
		if zin[0] == "" or tijd - sinds[0] < EVEN_S or gezien.has(zin[0]) or is_instance_valid(r.bord) or ":" in zin[0] or not Zinnen.alle().has(zin[0]): return
		var wie := str(Zinnen.van(zin[0])["wie"])
		if not wie in WIE or r.wereld.dier(wie) == null: return      # «En voor wie is het?» klinkt nog na als de bakker al uit het licht is
		gezien[zin[0]] = wie
		var hier := _op_scherm(r, _gezicht(r, wie))
		if not hier.has_area() or not beeld.encloses(hier): fout("op %s praat %s (%s), en zijn gezicht is niet te zien: %s in %s" % [maat, wie, zin[0], hier, beeld])
		for ander: String in r.wereld.dieren():              # wie lager staat, staat ervoor
			var n: Node2D = r.wereld.dier(ander)
			if ander != wie and n.z_index > r.wereld.dier(wie).z_index and n.vlak().grow_individual(-8, -3, -8, 0).intersects(_gezicht(r, wie)): fout("op %s praat %s (%s), en %s staat voor zijn gezicht" % [maat, wie, zin[0], ander]))
	for wat: String in WACHT: waar(wachtte.has(wat), "%s: het verhaal wachtte op %s: %s" % [maat, wat, wachtte.keys()])
	for wie: String in WIE: waar(gezien.values().count(wie) >= 1, "%s: %s praatte: %s" % [maat, wie, gezien])
	await _eind()

func test_op_een_telefoon() -> void: for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]: await _speel_op(maat)
func test_op_een_tablet() -> void: for maat: Vector2i in [Vector2i(480, 640), Vector2i(768, 1024)]: await _speel_op(maat)
