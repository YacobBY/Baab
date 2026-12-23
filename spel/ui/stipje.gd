# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stipje
extends Node2D
## Een dier los van de plek: Stip onder een bord, of op het beginscherm. Hupt, wijst en luistert.
##   var s := Stipje.maak("muis")     s.position = waar haar voeten staan      s.hup_naar(x)      s.doe("wijs", 1.2)

var plaat := "muis"
var kijkt := 3                         ## 0 naar rechts, 3 naar links; 1 en 2 van achteren
var houding := "rust"
var hupt := true                       ## staat nooit helemaal stil
var _doel := INF
var _van := 0.0
var _sprong := 1.0                     ## 0 tot 1: onderweg
var _even := 0.0
var _t := randf() * 3.0
var _knipper := 2.0

static func maak(plaat_: String, kijkt_ := 3) -> Stipje:
	var s := Stipje.new()
	s.plaat = plaat_
	s.kijkt = kijkt_
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return s

func hup_naar(x: float) -> void:
	if absf(x - position.x) < 3.0: return
	if Hoofd.rust:
		position.x = x
		return
	kijkt = 0 if x > position.x else 3
	_van = position.x
	_doel = x
	_sprong = 0.0

## Een sprongetje op de plaats.
func hup() -> void:
	if Hoofd.rust or _sprong < 1.0: return
	_van = position.x
	_doel = position.x
	_sprong = 0.0

func doe(naam: String, s := 1.0) -> void:
	houding = naam
	_even = s

func _process(delta: float) -> void:
	_t += delta
	_knipper -= delta
	if _knipper < -0.12: _knipper = randf_range(1.8, 4.0)
	if _even > 0.0:
		_even -= delta
		if _even <= 0.0: houding = "rust"
	if _sprong < 1.0:
		_sprong = minf(1.0, _sprong + delta / 0.26)
		position.x = lerpf(_van, _doel, _sprong)
	queue_redraw()

func _draw() -> void:
	var naam := houding
	var ab := "AB"[int(_t * 5.5) % 2]
	if _sprong < 1.0: naam = "loop" + ("A" if _sprong < 0.5 else "B")
	elif Platen.heeft("dieren", "%s/%s%s/0" % [plaat, houding, ab]): naam = houding + ab
	elif houding == "rust" and _knipper < 0.0: naam = "knipper"
	var q := Platen.dier(plaat, naam, kijkt)
	if q == null: return
	var op := sin(_sprong * PI) * 9.0 if _sprong < 1.0 else maxf(0.0, sin(_t * 2.3) - 0.75) * 8.0 if hupt and not Hoofd.rust else 0.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(PixelVak.PX, PixelVak.PX))
	for i in 4: draw_rect(Rect2(-11 + i, -2 + i * 0 + i, 22 - 2 * i, 1), Color(0.2, 0.15, 0.3, 0.16))
	draw_texture_rect(q.tex, Rect2(q.schuif - Vector2(0, roundf(op)), q.maat()), false)
