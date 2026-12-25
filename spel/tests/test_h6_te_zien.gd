# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 6 op vier schermen: wie er praat is ook te zien, met zijn gezicht in beeld en niemand ervoor. En wacht het verhaal op een tik, dan zijn jij, Stip en het ding er helemaal op.

const MATEN := [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(600, 800)]
const EVEN_S := 0.9                    ## s: zo lang mag het beeld er nog heen schuiven
const WIE := ["nabil", "noera", "yara", "rana", "tuinman"]

var _maat := Vector2i.ZERO
var wachtte := {}                      ## waar het verhaal op wachtte
## Dit kind kijkt eerst even, tot het beeld stilstaat, en tikt dan pas.
func _tik_op(wat: String) -> void:
	if not wachtte.has(wat):
		wachtte[wat] = false
		return
	var r: Regie = h.regie
	var knop: Variant = r.vlakken().get(wat, r.wereld.vlakken().get(wat if ":" in wat else "ding:" + wat))
	if not wachtte[wat]:
		wachtte[wat] = true
		var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
		for wie: String in ["speler", "maatje"]:
			var hier := _op_scherm(r, r.wereld.dier(wie).vlak().grow_individual(-9, -4, -9, -10))      # een staart of een teen mag eruit
			if not r.wereld.dier(wie).loopt() and not beeld.encloses(hier): fout("op %s wacht het verhaal op %s, en %s staat half buiten beeld: %s in %s" % [_maat, wat, wie, hier, beeld])
		if knop == null or not beeld.grow(1.0).has_point((knop as Rect2).get_center()): fout("op %s wacht het verhaal op %s, en dat is niet in beeld: %s" % [_maat, wat, knop])
	if not wat.begins_with("bootje:"): super(wat)
	elif knop != null: _tik(r.wereld.get_global_transform() * (knop as Rect2).get_center())

## Het gezicht van wie hier staat, in kunstpixels: zijn ogen en zijn neus, zonder de lege rand eromheen.
func _gezicht(r: Regie, wie: String) -> Rect2:
	var n: Node2D = r.wereld.dier(wie)
	if n == null: return Rect2()
	var v: Rect2 = n.vlak()
	return Rect2(v.position.x + v.size.x * 0.25, v.position.y + v.size.y * 0.15, v.size.x * 0.5, v.size.y * 0.35)

func _op_scherm(r: Regie, v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))

func test_wie_er_praat_is_te_zien() -> void:
	for maat: Vector2i in MATEN:
		_met_microfoon("goed")
		await _in(6, {}, maat)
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
			if zin[0] == "" or tijd - sinds[0] < EVEN_S or gezien.has(zin[0]) or r.les() or ":" in zin[0] or zin[0].begins_with("naam_") or zin[0].begins_with("klank_") or zin[0].begins_with("stuk_"): return
			var wie := str(Zinnen.van(zin[0])["wie"])
			if not wie in WIE: return
			gezien[zin[0]] = wie
			var hier := _op_scherm(r, _gezicht(r, wie))
			if not hier.has_area() or not beeld.encloses(hier): fout("op %s praat %s (%s), en zijn gezicht is niet te zien: %s in %s" % [maat, wie, zin[0], hier, beeld])
			for ander: String in r.wereld.dieren():              # wie lager staat, staat ervoor
				var n: Node2D = r.wereld.dier(ander)
				if ander != wie and n.voet().y > r.wereld.dier(wie).voet().y and n.vlak().grow_individual(-8, -3, -8, 0).intersects(_gezicht(r, wie)): fout("op %s praat %s (%s), en %s staat voor zijn gezicht" % [maat, wie, zin[0], ander]))
		for wat: String in ["bootje:noen", "bootje:raa", "uitgang:heuvel", "karretje", "kasraam", "tak", "tuindeur", "dier:tuinman"]: waar(wachtte.has(wat), "%s: het verhaal wachtte op %s: %s" % [maat, wat, wachtte.keys()])
		for wie: String in WIE: waar(gezien.values().count(wie) >= 1, "%s: %s praatte: %s" % [maat, wie, gezien])
		await _eind()
