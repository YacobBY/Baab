# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 29 op vier schermen: wacht het verhaal op een tik, dan is dat ding in beeld, met jou en Stip. Praat Qamar, dan zie je haar kop. En de druppel van Ghajn is helemaal te zien.

const EVEN_S := 0.9                    ## s: zo lang mag het beeld er nog heen schuiven
const GROOT := 5.0                     ## kunstpixels: de halve maat van een lichtje, zonder zijn gloed

var _maat := Vector2i.ZERO
var wachtte := {}
## Dit kind wacht tot het beeld stilstaat, en tikt dan pas.
func _tik_op(wat: String) -> void:
	var r: Regie = h.regie
	if not _beeld_ligt_stil(r.wereld): return
	if not wachtte.has(wat) and not wat in ["water", "snuit"]:
		wachtte[wat] = true
		var knop: Variant = r.wereld.vlakken().get(wat if ":" in wat else "ding:" + wat)
		var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
		for wie: String in ["speler", "maatje"]:
			var hier := _op_scherm(r, r.wereld.dier(wie).vlak().grow_individual(-9, -4, -9, -10))
			if not beeld.encloses(hier): fout("op %s wacht het verhaal op %s, en %s staat half buiten beeld: %s in %s" % [_maat, wat, wie, hier, beeld])
		if knop == null or not beeld.grow(1.0).has_point((knop as Rect2).get_center()): fout("op %s wacht het verhaal op %s, en dat is niet in beeld: %s" % [_maat, wat, knop])
	super(wat)

func _op_scherm(r: Regie, v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))

func _speel_op(maat: Vector2i) -> void:
	_met_microfoon("goed")
	await _in(29, {}, maat)
	var zin := [""]
	var sinds := [0.0]
	var gezien := {}
	var hoogst := [INF, 0]
	_maat = maat
	wachtte = {}
	await _tot("klaar", "", func(r: Regie) -> void:
		if not r.op_plek(): return
		var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
		if is_instance_valid(r.figuur) and r.figuur.visible and r.figuur.letter == "ghajn" and r.figuur.toont < 0 and _beeld_ligt_stil(r.wereld):
			hoogst[0] = minf(hoogst[0], r.wereld.op_scherm(r.figuur.lichtje_plek(0) + Vector2(0.0, r.figuur._houding()[0] * PixelVak.PX * r.figuur.scale.y - GROOT)).y)
			hoogst[1] += 1
		if r._spreekt != zin[0]:
			zin[0] = r._spreekt
			sinds[0] = tijd
		if not zin[0].begins_with("qamar_") or tijd - sinds[0] < EVEN_S or gezien.has(zin[0]) or is_instance_valid(r.bord): return
		gezien[zin[0]] = true
		var v: Rect2 = r.wereld.dier("ooievaar").vlak()
		var hier := _op_scherm(r, Rect2(v.position.x + v.size.x * 0.2, v.position.y + v.size.y * 0.08, v.size.x * 0.6, v.size.y * 0.3))
		if not beeld.grow(2.0).encloses(hier): fout("op %s praat Qamar (%s), en haar kop is niet te zien: %s in %s" % [maat, zin[0], hier, beeld]))
	for wat: String in ["dier:walvis", "meeuw", "zeil", "dier:speler"]: waar(wachtte.has(wat), "%s: het verhaal wachtte op %s: %s" % [maat, wat, wachtte.keys()])
	waar(gezien.size() >= 5, "%s: Qamar praatte: %s" % [maat, gezien.keys()])
	waar(hoogst[1] > 10 and hoogst[0] >= 0.0, "%s: het lichtje van Ghajn blijft in beeld: %.1f onder de rand, in %d beelden" % [maat, hoogst[0], hoogst[1]])
	await _eind()

func test_op_een_telefoon() -> void: for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844)]: await _speel_op(maat)
func test_op_een_tablet() -> void: for maat: Vector2i in [Vector2i(480, 640), Vector2i(768, 1024)]: await _speel_op(maat)
