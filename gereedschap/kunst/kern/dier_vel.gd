# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/kijkvel.gd"
## Het kijkvel van een nieuw dier, uit wat er gebakken is. Aangeroepen door `keur.sh dier <id>`:  -- <id> <uit.png> <map beeld> <map plekken>
## Op een echte plek met het konijn en Stip erbij, alle portretten (gevoel x mond), naast de andere dieren, en alle houdingen in vier richtingen, op 1x en 2x. En in
## <uit>-3x-<nr>.png alle houdingen op 3x: daar zie je elk beeldpunt.
const Dier := preload("res://kern/dier.gd")
const Portret := preload("res://kern/dier_portret.gd")
const GRAS := Color("#CCE1B2")
const M := 2

var id := ""

func _atlas(pad: String) -> Dictionary:
	return {"vel": _laad(pad + ".png"), "platen": JSON.parse_string(FileAccess.get_file_as_string(pad + ".json")).platen}

func _uit(a: Dictionary, naam: String) -> Art.Plaat:
	var q: Dictionary = a.platen[naam]
	return Art.Plaat.new(a.vel.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)

## Op de plek: het nieuwe dier op de plek van de speler, konijn en Stip op de twee staplekken het dichtst daarbij.
func _bezetting() -> Array:
	var namen: Array = j.staan.keys()
	var kern := "speler" if j.staan.has("speler") else str(namen[0])
	namen.erase(kern)
	namen.sort_custom(func(a, b): return Vector2(j.staan[a][0] - j.staan[kern][0], j.staan[a][1] - j.staan[kern][1]).length() < Vector2(j.staan[b][0] - j.staan[kern][0], j.staan[b][1] - j.staan[kern][1]).length())
	for n: String in [kern] + namen.slice(0, 2): j.staan[n][2] = {1: 0, 2: 3}.get(int(j.staan[n][2]), int(j.staan[n][2]))       # van voren
	var uit := [[kern, id]]
	for i in mini(1 if id == MAATJE else 2, namen.size()): uit.append([namen[i], ["konijn", MAATJE][i]])
	return uit

func _maak(id_: String, uit: String) -> void:
	id = id_
	var a := OS.get_cmdline_user_args()
	var d = Dier.laad(id)
	var at := _atlas("%s/dieren/%s" % [a[2], id])
	var po := _atlas("%s/portretten/%s" % [a[2], id])
	for r in 4: dieren["%s/rust/%d" % [id, r]] = _uit(at, "%s/rust/%d" % [id, r if at.platen.has("%s/rust/%d" % [id, r]) else [0, 0, 3, 3][r]])      # de leeuw is er alleen van voren
	var map := "%s/%s" % [a[3], d.geg.get("plek", "kade")]
	if not FileAccess.file_exists(map + "/plek.json"): map = a[3] + "/kade"          # de dieren uit Leesspel noemen een plek die hier niet is
	j = JSON.parse_string(FileAccess.get_file_as_string(map + "/plek.json"))
	vel = _laad(map + "/dingen.png")
	if vel != null: platen = JSON.parse_string(FileAccess.get_file_as_string(map + "/dingen.json")).platen
	var plek := _plek(_laad(map + "/achter.png"), _laad(map + "/voor.png"), true)
	# houdingen: alle op hetzelfde voetpunt in een vak
	var hs: Array = d.houdingen()
	var doos := Rect2i()
	for h: String in hs:
		for r in 4:
			if not at.platen.has("%s/%s/%d" % [id, h, r]): continue
			var p := _uit(at, "%s/%s/%d" % [id, h, r])
			doos = Rect2i(p.dx, p.dy, p.img.get_width(), p.img.get_height()) if doos.size == Vector2i.ZERO else doos.merge(Rect2i(p.dx, p.dy, p.img.get_width(), p.img.get_height()))
	var vb := (doos.size.x + 4) * M
	var vh := (doos.size.y + 4) * M
	var pb: int = plek.get_width() * M
	var ph: int = plek.get_height() * M
	var gevoel := Portret.gevoelens(id)
	var breed := 8 + pb + 8 + gevoel.size() * (88 * M + 4) + 8
	var per := maxi(1, (breed - 8) / (4 * vb + 12))
	var top := 26 + maxi(ph, 4 * (97 * M + 12)) + 8
	var rij := 90 * M
	var eb: int = doos.size.x + 4
	var eh: int = doos.size.y + 4
	var eper := maxi(1, (breed - 8) / (4 * eb + 6))
	var een := ceili(float(hs.size()) / eper) * (eh + 6)              # alles op 1x
	var img := Image.create_empty(breed, top + rij + 20 + een + 12 + ceili(float(hs.size()) / per) * (vh + 18), false, Image.FORMAT_RGBA8)
	img.fill(PAPIER)
	Teken.schrijf(img, id, 8, 6, Color("#4A3F47"), 2)
	_groot(img, plek, 8, 26)
	for g in gevoel.size():
		for m in 4:
			var x := 16 + pb + g * (88 * M + 4)
			var y := 26 + m * (97 * M + 12)
			img.fill_rect(Rect2i(x, y, 88 * M, 97 * M), Color("#FBEAD4"))
			_groot(img, _uit(po, "%s/%s/%s" % [id, gevoel[g], ["0", "1", "2", "dicht"][m]]).img, x, y)
			Teken.schrijf(img, "%s %s" % [gevoel[g], ["0", "1", "2", "dicht"][m]], x + 2, y + 2)
	# naast de andere dieren
	img.fill_rect(Rect2i(8, top, breed - 16, rij), GRAS)
	var stand := [["poes", 3], ["konijn", 0], [id, 0], [id, 3], [MAATJE, 0], ["vos", 3], ["konijn", 1], [id, 1], [id, 2], [MAATJE, 2], ["hond", 3]]
	if id == MAATJE: stand = stand.filter(func(q: Array) -> bool: return q[0] != MAATJE) + [[id, 0], [id, 3], [id, 1], [id, 2]]
	for i in stand.size():
		var p := _dier(stand[i][0], "rust", stand[i][1])
		_groot(img, p.img, 8 + int((i + 0.5) * (breed - 16) / stand.size()) + p.dx * M, top + 74 * M + p.dy * M)
	top += rij + 20
	for i in hs.size():
		var x := 8 + (i % eper) * (4 * eb + 6)
		var y := top + (i / eper) * (eh + 6)
		img.fill_rect(Rect2i(x, y, 4 * eb, eh), GRAS)
		for r in 4: _op_plek(img, at, "%s/%s/%d" % [id, hs[i], [0, 3, 1, 2][r]], Vector2i(x + r * eb, y) - doos.position + Vector2i(2, 2), 1)
	top += een + 12
	for i in hs.size():
		var x := 8 + (i % per) * (4 * vb + 12)
		var y := top + (i / per) * (vh + 18)
		img.fill_rect(Rect2i(x, y, 4 * vb, vh), GRAS if (i % per + i / per) % 2 == 0 else GRAS.lightened(0.25))
		for r in 4: _op_plek(img, at, "%s/%s/%d" % [id, hs[i], [0, 3, 1, 2][r]], Vector2i(x + r * vb, y) - (doos.position - Vector2i(2, 2)) * M, M)
		Teken.schrijf(img, hs[i], x + 3, y + 3)
	img.save_png(uit)
	# en alles op 3x, acht houdingen per vel
	const PER := 8
	for blad in ceili(float(hs.size()) / PER):
		var deel: Array = hs.slice(blad * PER, (blad + 1) * PER)
		var groot := Image.create_empty(2 * (4 * eb * 3 + 8) + 8, ceili(deel.size() / 2.0) * (eh * 3 + 8) + 8, false, Image.FORMAT_RGBA8)
		groot.fill(PAPIER)
		for i in deel.size():
			var o := Vector2i(8 + (i % 2) * (4 * eb * 3 + 8), 8 + (i / 2) * (eh * 3 + 8))
			groot.fill_rect(Rect2i(o, Vector2i(4 * eb * 3, eh * 3)), Color("#EBDCC0"))
			for r in 4: _op_plek(groot, at, "%s/%s/%d" % [id, deel[i], [0, 3, 1, 2][r]], o + Vector2i(r * eb * 3, 0) - (doos.position - Vector2i(2, 2)) * 3, 3)
			Teken.schrijf(groot, deel[i], o.x + 4, o.y + 4, Color("#4A3F47"), 2)
		groot.save_png("%s-3x-%d.png" % [uit.get_basename(), blad + 1])

## Een plaat `m` keer zo groot, met het voetpunt op `voet`. Een houding die niemand van achteren ziet is er dan niet: dat vak blijft leeg.
func _op_plek(op: Image, a: Dictionary, naam: String, voet: Vector2i, m: int) -> void:
	if not a.platen.has(naam): return
	var p := _uit(a, naam)
	var k: Image = p.img
	k.resize(k.get_width() * m, k.get_height() * m, Image.INTERPOLATE_NEAREST)
	op.blend_rect(k, Rect2i(Vector2i.ZERO, k.get_size()), voet + Vector2i(p.dx, p.dy) * m)

func _groot(op: Image, q: Image, x: int, y: int) -> void:
	var k: Image = q.duplicate()
	k.resize(q.get_width() * M, q.get_height() * M, Image.INTERPOLATE_NEAREST)
	op.blend_rect(k, Rect2i(Vector2i.ZERO, k.get_size()), Vector2i(x, y))
