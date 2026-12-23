# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Proef: een woord zonder zijn lichtjes, en de lichtjes los. Vorm het gewone woord, maar teken van elke letter met puntjes alleen de romp; de lichtjes teken je zelf.
## Zo blijft alles op zijn plek als er een lichtje bij komt. Nodig: ScheherazadeNew-Regular.ttf en lichtjes.json (uit lichtjes.py) naast dit bestand.
const RIJ := ["بَاب", "نَاب", "نَار", "رَنَا", "بَابَا", "نَـبَـات", "بَـيْـت", "ثَـعْـلَب"]
const RUIM := 1.35          ## twee lichtjes van een letter zitten in het lettertype tegen elkaar aan: zet ze iets verder uit elkaar
var f: FontFile = load("res://ScheherazadeNew-Regular.ttf")
var per_nr := {}            ## nummer van een teken met puntjes -> {nr, lichtjes}

func _ready() -> void:
	var l: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://lichtjes.json"))
	for c: String in l: for v: String in l[c]: per_nr[int(l[c][v]["van"])] = l[c][v]

## Tekent het woord, rechts beginnend. `aan` zegt per letter (nummer in de tekst) of zijn lichtjes er al zijn. Geeft waar de lichtjes horen: [[letter, plek], ...]
func woord(tekst: String, maat: int, rechts: Vector2, kleur: Color) -> Array:
	var ts := TextServerManager.get_primary_interface()
	var r := ts.create_shaped_text(TextServer.DIRECTION_RTL)
	ts.shaped_text_add_string(r, tekst, f.get_rids(), maat, f.get_opentype_features(), "ar")
	ts.shaped_text_shape(r)
	var x := rechts.x - ts.shaped_text_get_size(r).x
	var uit := []
	for g: Dictionary in ts.shaped_text_get_glyphs(r):
		var p := Vector2(x, rechts.y) + (g["offset"] as Vector2)
		var d: Dictionary = per_nr.get(int(g["index"]), {})
		if g["font_rid"].is_valid(): ts.font_draw_glyph(g["font_rid"], get_canvas_item(), g["font_size"], p, int(d["nr"]) if d else g["index"], kleur)
		if d:
			var midden := Vector2.ZERO
			for q: Array in d["lichtjes"]: midden += Vector2(q[0], q[1]) / d["lichtjes"].size()
			for q: Array in d["lichtjes"]:
				var v := midden + (Vector2(q[0], q[1]) - midden) * RUIM
				uit.append([g["start"], p + Vector2(v.x, -v.y) * maat])
		x += g["advance"]
	ts.free_rid(r)
	return uit

func _draw() -> void:
	draw_rect(Rect2(0, 0, 720, 900), Color("2b2f55"))
	for n in RIJ.size():
		var y := 78.0 + n * 106.0
		var maat := 66
		draw_string(f, Vector2(480, y), RIJ[n], HORIZONTAL_ALIGNMENT_RIGHT, 216, maat, Color("f3dfb8"), TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_RTL)
		woord(RIJ[n], maat, Vector2(456, y), Color("8d8aa3"))
		for l: Array in woord(RIJ[n], maat, Vector2(216, y), Color("e7b54a")):
			draw_circle(l[1], 10, Color(1, .9, .5, .28)); draw_circle(l[1], 5, Color("fff3c0"))

func _process(_d: float) -> void:
	if Engine.get_process_frames() == 20: queue_redraw()
	if Engine.get_process_frames() == 60 and OS.has_environment("FOTO"):
		get_viewport().get_texture().get_image().save_png(OS.get_environment("FOTO")); get_tree().quit()
