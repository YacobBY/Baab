# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Moenier de muis is de letter Miem, en geen Stip: hij hangt nergens met zijn staart boven de gouden stip van Stip, want een staart met een lichtje eronder is een andere letter. En de laars en de pan zijn hun letter.

const PLEKKEN := {"markt": "moenier#0", "leeszaal": "moenier#0", "werkplaats": "moenier#slaapt"}
const DEEL := 0.9                      ## zoveel van de letter ligt op het dier of het ding

func _beeld(plek: String, naam: String) -> Image:
	var q := Platen.ding(plek, naam)
	return q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))

func _hoek(plek: String, id: String, naam: String) -> Vector2:
	var d: Dictionary = Platen.plek(plek)["dingen"].filter(func(q: Dictionary) -> bool: return q["id"] == id)[0]
	return Platen.op_plek(Platen.plek(plek), d["x"], d["z"], d["y"]) + Platen.ding(plek, naam).schuif

## Hoeveel van de hele letter, met zijn dikte erbij, op dit ding ligt.
func _deel(plek: String, id: String, naam: String, letter: String) -> float:
	var v: Array = Platen.punten(plek)[id]["vak"]
	var lijn: PackedVector2Array = Schrijver.romp(letter + "_los")[0]
	var doos := Schrijver.kader([lijn]).grow(LetterFiguur.DIK)
	var img := _beeld(plek, naam)
	var hoek := _hoek(plek, id, naam)
	var raak := 0
	var alles := 0
	for y in range(int(v[1]), int(v[1] + v[3]) + 1):
		for x in range(int(v[0]), int(v[0] + v[2]) + 1):
			var u := doos.position + (Vector2(x + 0.5, y + 0.5) - Vector2(v[0], v[1])) / Vector2(v[2], v[3]) * doos.size
			var op := false
			for i in lijn.size() - 1: if u.distance_to(Geometry2D.get_closest_point_to_segment(u, lijn[i], lijn[i + 1])) <= LetterFiguur.DIK:
				op = true
				break
			if not op: continue
			alles += 1
			var q := Vector2i((Vector2(x + 0.5, y + 0.5) - hoek).floor())
			raak += int(Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5)
	return float(raak) / alles

func test_de_letter_ligt_erop() -> void:
	for q: Array in [["markt", "moenier", "moenier#0", "miem"], ["markt", "pan", "pan#0", "sien"], ["leeszaal", "laars", "laars#0", "laam"]]:
		var deel := _deel(q[0], q[1], q[2], q[3])
		waar(deel >= DEEL, "%s ligt voor %.2f op %s" % [q[3], deel, q[1]])

## Waar Stip ook staat of wijst: haar gouden stip komt niet onder zijn staart te hangen.
func test_zijn_staart_hangt_niet_boven_de_stip() -> void:
	for plek: String in PLEKKEN:
		var h := await hoofd(Vector2i(768, 1024))
		var w := await h.ga("wereld", {"plek": plek, "speler": "konijn", "maatje": Reis.SPELERS["maatje"]})
		w.zet_beeld("moenier", PLEKKEN[plek])
		await beelden(2)
		var img := _beeld(plek, PLEKKEN[plek])
		var hoek := _hoek(plek, "moenier", PLEKKEN[plek])
		var onder := img.get_height() - 1
		var staart := Rect2(hoek + Vector2(INF, 0), Vector2.ZERO)
		for y in range(onder - 24, onder + 1): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5:
			var p := hoek + Vector2(x, y)
			staart = Rect2(p, Vector2.ONE) if staart.position.x == INF else staart.expand(p)
		var stip: Node2D = w.dier("maatje")
		for naam: String in Platen.plek(plek)["staan"]:
			if not (naam == "maatje" or naam.begins_with("maatje") or naam.begins_with("stip_")): continue
			stip.zet_neer(w.staplek(naam))
			for kant in 4:
				stip.draai(kant)
				await beelden(1)
				var goud := _goud(stip)
				if goud == Vector2.INF: continue
				waar(goud.x < staart.position.x - 3.0 or goud.x > staart.end.x + 3.0 or goud.y < staart.position.y or goud.y > staart.end.y + 40.0, "%s, %s, kant %d: haar stip %s hangt onder zijn staart %s" % [plek, naam, kant, goud, staart])
		ruim_op()

## Het midden van de gouden stip aan haar staart, op de plek. Vector2.INF = die is nu niet te zien.
func _goud(d: Node2D) -> Vector2:
	var t: AtlasTexture = d.lijf().texture
	var img: Image = t.atlas.get_image().get_region(Rect2i(t.region))
	var som := Vector2.ZERO
	var n := 0
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a > 0.9 and k.r > 0.9 and k.g > 0.7 and k.b < 0.65 and (x < 14 or x > img.get_width() - 14):
			som += Vector2(x, y)
			n += 1
	return Vector2.INF if n < 6 else d.vlak().position + som / n
