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

## Bij de deur van Baba kijkt het konijn steeds even opzij, naar Stip als ze praat. Dan zit haar oor niet voor zijn ogen, en hij niet voor de hare.
func test_naast_elkaar_bij_de_deur() -> void:
	var plek := Platen.plek("plein")
	var hier: Dictionary = load("res://verhaal/hoofdstuk2.gd").VOOR_DE_DEUR
	var is_oog := func(k: Color) -> bool: return k.a > 0.5 and absf(k.r - 0.310) < 0.01 and absf(k.g - 0.239) < 0.01 and absf(k.b - 0.216) < 0.01
	for kant: int in [0, 3]:
		var dier := {}                                         # wie -> [zijn plaatje, waar dat links boven begint, hoe ver hij naar voren staat]
		for q: Array in [["speler", "konijn", kant], ["maatje", Stipje.PLAAT, 3]]:
			var p := Platen.dier(q[1], "rust", q[2])
			var img := p.tex.get_image()
			img.convert(Image.FORMAT_RGBA8)
			dier[q[0]] = [img, Vector2i((Platen.op_plek(plek, hier[q[0]].x, hier[q[0]].y) + p.schuif).round()), hier[q[0]].x + hier[q[0]].y]
		for q: Array in [["speler", "maatje"], ["maatje", "speler"]]:
			var van: Array = dier[q[0]]
			var ander: Array = dier[q[1]]
			var weg := 0
			var alle := 0
			for y in van[0].get_height(): for x in van[0].get_width():
				if not is_oog.call(van[0].get_pixel(x, y)): continue
				alle += 1
				var daar: Vector2i = Vector2i(x, y) + van[1] - ander[1]
				if ander[2] > van[2] and Rect2i(Vector2i.ZERO, ander[0].get_size()).has_point(daar) and ander[0].get_pixelv(daar).a > 0.5: weg += 1
			waar(alle >= 20 and weg == 0, "kijkt het konijn naar kant %d, dan zie je de ogen van %s: %d van de %d punten zijn weg" % [kant, q[0], weg, alle])
