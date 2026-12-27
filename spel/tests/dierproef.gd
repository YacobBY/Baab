# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Gereedschap voor proeven die naar de vellen van een dier kijken (test_figuren_5_*.gd): een plaat, zijn vak, tellen hoeveel beeldpunten een kleur hebben, en een letter over een dier heen leggen.

static var _vellen := {}

func _lees(pad: String) -> Array:
	if not _vellen.has(pad):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://beeld/%s.png" % pad)) != OK: fout(pad + ": geen plaatje")
		img.convert(Image.FORMAT_RGBA8)
		_vellen[pad] = [img, JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % pad))]
	return _vellen[pad]

func _q(vel: String, naam: String) -> Dictionary: return _lees(vel)[1]["platen"].get(naam, {})
func _rechthoek(vel: String, naam: String) -> Rect2i:
	var q := _q(vel, naam)
	return Rect2i(q["dx"], q["dy"], q["b"], q["h"]) if not q.is_empty() else Rect2i()
func _beeld(vel: String, naam: String) -> Image:
	var q := _q(vel, naam)
	return (_lees(vel)[0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"])) if not q.is_empty() else Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
func _vak(wie: String, h: String, r := 0) -> Rect2i: return _rechthoek("dieren/" + wie, "%s/%s/%d" % [wie, h, r])
func _plaat(wie: String, h: String, r := 0) -> Image: return _beeld("dieren/" + wie, "%s/%s/%d" % [wie, h, r])

func _tel(img: Image, f: Callable) -> int:
	var n := 0
	for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5 and f.call(img.get_pixel(x, y)): n += 1
	return n

## Bestaan deze houdingen, van deze kanten? En zijn A en B echt twee plaatjes?
func _houdingen(wie: String, namen: Array, kanten: Array) -> void:
	for h: String in namen:
		for r: int in kanten: waar(not _vak(wie, h, r).size == Vector2i.ZERO, "%s/%s van kant %d" % [wie, h, r])
		if h.ends_with("A") and (h.left(-1) + "B") in namen: waar(_plaat(wie, h).get_data() != _plaat(wie, h.left(-1) + "B").get_data(), "%s: %s en B verschillen" % [wie, h])

func _portret(wie: String, gevoelens: Array, open: Array) -> void:
	var alle := {}
	for g: String in gevoelens: for m: String in ["0", "1", "2", "dicht"]:
		var naam := "%s/%s/%s" % [wie, g, m]
		waar(_rechthoek("portretten/" + wie, naam).size == Vector2i(88, 97), "portret " + naam)
		if not m in open: continue
		var s := _beeld("portretten/" + wie, naam).get_data()
		waar(not alle.has(s), "%s is hetzelfde als %s" % [naam, alle.get(s, "")])
		alle[s] = naam

## De letter `letter` past over een dier heen in het `vak` (kunstpixels vanaf (0, 0) van de plaat): overal waar het kind schrijft is het dier. Geeft per lichtje waar het ligt, op de plaat.
func _letter_past(letter: String, vak: Rect2, vel: String, naam: String) -> Array:
	var f := LetterFiguur.maak(letter, 110.0)
	var om := Rect2(f._om)
	waar(absf(om.size.x / om.size.y - vak.size.x / vak.size.y) < 0.03, "%s: het vak heeft de vorm van de letter: %s en %s" % [naam, om.size, vak.size])
	var img := _beeld(vel, naam)
	var hoek := Vector2(_rechthoek(vel, naam).position)
	var s: float = 110.0 / 102.0 / PixelVak.PX
	var naar := func(p: Vector2) -> Vector2i: return Vector2i((vak.position + (p - om.position) / om.size * vak.size - hoek).floor())
	var lijn := Array(Schrijver.romp(letter + "_los")[0])
	var raak := lijn.filter(func(u: Vector2) -> bool:
		var z: Vector2i = naar.call(u * s)
		return Rect2i(Vector2i.ZERO, img.get_size()).has_point(z) and img.get_pixelv(z).a > 0.95).size()
	waar(float(raak) / lijn.size() > 0.98, "%s: de letter ligt erop (%d van %d punten)" % [naam, raak, lijn.size()])
	return Array(f._punten).map(func(p: Vector2) -> Vector2i: return naar.call(p) + Vector2i(hoek))
