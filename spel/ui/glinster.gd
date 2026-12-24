# SPDX-License-Identifier: GPL-3.0-or-later
class_name Glinster
extends Node2D
## De gouden stip aan de staart van Stip glinstert even. Zegt zij «Stip!», dan staat het lichtje van een letter goed, en dan licht die van haar mee op, met een sterretje erbij: klein,
## kort, zonder geluid, en niet in de rust-stand.
##   Glinster.op(ouder, f, 1.4, 5)     f() -> Vector2: waar het midden van haar stip nu is op het doek van `ouder` (INF = nergens); zo groot is daar een kunstpixel, en zo groot het goud
## Wie een stip heeft, heeft een glinster(): ui/portret.gd in de balk, ui/stipje.gd op haar plank, en schermen/wereld/dier.gd op de plek. kern/regie.gd roept ze (_glinster_mee).

const S := 0.6                         ## s: zo lang duurt het
const GOUD := 4                        ## kunstpixels: het goud is 2 x 4 + 1 breed, en daaromheen zit een donkere rand
const LICHT := Color(1.0, 0.99, 0.88, 0.85)

var _t := 0.0
var _waar := Callable()
var _r := GOUD

static func op(ouder: CanvasItem, waar: Callable, px := 1.0, r := GOUD) -> void:
	if Hoofd.rust: return
	var g := Glinster.new()
	g._waar = waar
	g._r = r
	g.scale = Vector2(px, px)
	g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ouder.add_child(g)
	g._process(0.0)

func _process(delta: float) -> void:
	_t += minf(delta, 0.05)
	var q: Vector2 = _waar.call()
	visible = q != Vector2.INF
	if visible: position = q
	queue_redraw()
	if _t >= S: queue_free()

func _draw() -> void:
	draw_set_transform(Vector2(-0.5, -0.5))                  # het midden van een kunstpixel
	for y in range(-_r, _r + 1):
		var b := int(sqrt((_r + 0.4) * (_r + 0.4) - y * y))
		draw_rect(Rect2(-b, y, 2 * b + 1, 1), Color(LICHT, LICHT.a * sin(minf(_t / S, 1.0) * PI)))
	var q := Platen.plaat("gemeen", "glans#%d" % mini(int(_t / S * 6.0), 5))
	draw_texture(q.tex, Vector2(1, -1) * roundf(_r * 0.7) + q.schuif)      # over de donkere rand heen: midden op het goud valt een wit sterretje niet op
