# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hoofdstukje 2, op een telefoon en op een tablet: wie er praat is ook te zien, met zijn gezicht in beeld, en de grote letter van je tas staat voor niemands gezicht.

const MATEN := [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(600, 800)]
const EVEN_S := 0.9                    ## s: zo lang mag het beeld er nog heen schuiven

## Het gezicht van wie hier staat, in kunstpixels: zijn ogen en zijn neus, zonder de lege rand eromheen. Baba in zijn raam is een los plaatje.
func _gezicht_van(r: Regie, wie: String) -> Rect2:
	var n: Node2D = r.wereld.dier(wie)
	if n != null:
		var v: Rect2 = n.vlak()
		return Rect2(v.position.x + v.size.x * 0.25, v.position.y + v.size.y * 0.1, v.size.x * 0.5, v.size.y * 0.32)
	for k: Node in r.wereld.toneel().get_children(): if wie == "baba" and k is Kijkgat.Stuk: return Rect2(k.position + Vector2(-9, -32), Vector2(18, 20))
	return Rect2()

func _wie_zegt(zin: String) -> String:
	if zin.begins_with("groet:"): return zin.get_slice(":", 1)
	return "" if zin.begins_with("naam_") or zin.begins_with("klank_") else str(Zinnen.van(zin)["wie"])

func _op_scherm(r: Regie, v: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(v.position), Vector2.ZERO).expand(r.wereld.op_scherm(v.end))

func test_wie_er_praat_is_te_zien() -> void:
	for maat: Vector2i in MATEN:
		_met_microfoon("goed")
		await _in(2, H2Kind.stand("nabil", ["bananen"]), maat)
		var zin := [""]
		var sinds := [0.0]
		var gezien := {}
		var letters := {}
		var wachtte := {}
		await _tot("klaar", "", func(r: Regie) -> void:
			var beeld := Rect2(0.0, 0.0, r.wereld.size.x, r.paneel.position.y)
			if r.roep._groot != "" and is_instance_valid(r.figuur) and r.figuur.visible and r._wacht["soort"] == "roep":
				letters[r.roep._groot] = true
				var letter := Rect2(r.wereld.op_scherm(r.figuur.position) + r.figuur.vlak().position, r.figuur.vlak().size)
				for wie: String in ["speler", "maatje", "nabil", "baba"]:
					if letter.intersects(_op_scherm(r, _gezicht_van(r, wie))): fout("op %s staat %s voor het gezicht van %s" % [maat, r.roep._groot, wie])
			if r._spreekt != zin[0]:
				zin[0] = r._spreekt
				sinds[0] = tijd
			if r._wacht["soort"] == "tik" and r.wereld._zoom.x > 1.0 and not wachtte.has(r._wacht["wat"]):      # het kind mag iets doen: dan zijn jij en Stip er ook bij
				wachtte[r._wacht["wat"]] = true
				for wie: String in ["speler", "maatje"]:
					var hier := _op_scherm(r, r.wereld.dier(wie).vlak().grow_individual(-9, -4, -9, -10))      # een staart of een teen mag eruit
					if not beeld.encloses(hier): fout("op %s wacht het verhaal op %s, en %s staat half buiten beeld: %s in %s" % [maat, r._wacht["wat"], wie, hier, beeld])
			if zin[0] == "" or tijd - sinds[0] < EVEN_S or gezien.has(zin[0]) or r.les(): return
			var wie := _wie_zegt(zin[0])
			if not wie in ["nabil", "baba"]: return
			gezien[zin[0]] = wie
			var hier := _op_scherm(r, _gezicht_van(r, wie))
			if not hier.has_area() or not beeld.encloses(hier): fout("op %s praat %s (%s), en zijn gezicht is niet te zien: %s in %s" % [maat, wie, zin[0], hier, beeld]))
		gelijk(letters.keys(), ["baa", "alif", "noen"], "%s: alle drie de letters stonden groot in beeld" % maat)
		for wat: String in ["raam", "deur", "dier:baba"]: waar(wachtte.has(wat), "%s: van dichtbij wacht het verhaal op %s: %s" % [maat, wat, wachtte.keys()])
		waar(gezien.values().count("nabil") >= 4 and gezien.values().count("baba") >= 6, "%s: allebei praatten ze: %s" % [maat, gezien])
		await _eind()
