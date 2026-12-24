# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Een paar houdingen van een dier uit kern/dieren/, vijf keer zo groot en van vier kanten, zonder iets te bakken: zo zie je na een tel wat je veranderde.
## Aangeroepen door `keur.sh dier <id> <houding> ...`:  -- <id> <uit.png> <houding> ...      Ook een houding uit `los` mag.
const Dier := preload("res://kern/dier.gd")
const Teken := preload("res://kern/teken.gd")
const M := 5

func _process(_d: float) -> bool: return true

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var d = Dier.laad(a[0])
	var hs := a.slice(2)
	var platen := []
	var doos := Rect2i()
	for h: String in hs:
		for r: int in [0, 3, 1, 2]:
			var p = d.plaat(h, r)
			platen.append(p)
			var k := Rect2i(p.dx, p.dy, p.img.get_width(), p.img.get_height())
			doos = k if doos.size == Vector2i.ZERO else doos.merge(k)
	var vak := doos.size + Vector2i(4, 6)
	var img := Image.create_empty(4 * vak.x * M, hs.size() * vak.y * M, false, Image.FORMAT_RGBA8)
	img.fill(Color("#EBDCC0"))
	for i in platen.size():
		var q: Image = platen[i].img
		q.convert(Image.FORMAT_RGBA8)
		q.resize(q.get_width() * M, q.get_height() * M, Image.INTERPOLATE_NEAREST)
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), (Vector2i(i % 4 * vak.x + 2, i / 4 * vak.y + 4) - doos.position + Vector2i(platen[i].dx, platen[i].dy)) * M)
		if i % 4 == 0: Teken.schrijf(img, hs[i / 4], 4, i / 4 * vak.y * M + 4, Color("#4A3F47"), 3)
	img.save_png(a[1])
	print("KLAAR")
	quit(0)
