# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse platen van de dieren van verhaal 6: spel/beeld/figuren18.png + .json. `bak.sh figuren18`. Vraag ze gewoon bij `figuren`.
##   walvis/ver#0..3        de walvis van ver, zwemmend, met zijn neus naar rechts: 60 breed. (0, 0) = de waterlijn, midden onder hem.   walvis/ver_blij#0
##   walvis/ver_duik#0..2   hij duikt, met zijn staart omhoog;   walvis/staart#0..3  alleen zijn staart, groot: omhoog, en hij zwiept (bij 3 spat het)
##   ooievaar/ver#0 en #1   Qamar heel klein, vliegend, naar rechts: haar vleugels omhoog en omlaag. (0, 0) = haar midden
##   ooievaar/ver_nest#0 en #klep   heel klein in haar nest, boven op de toren in de verte. (0, 0) = midden onder het nest.   ooievaar/ver_nest#leeg
const Art := preload("res://kern/art.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")
const Ver := preload("res://kern/dieren/_walvis_ver.gd")

static func bak(uit: String) -> void:
	var at := Atlas.new()
	var w = Ver.new()
	w.id = "walvis"
	w.geg = w.gegevens()
	w.C = w.geg["kleuren"]
	for i in 4: _zet(at, "walvis/ver#%d" % i, w.plaat("zwem%d" % i, 0))
	for i in 3: _zet(at, "walvis/ver_duik#%d" % i, w.plaat("duik%d" % i, 0))
	for i in 4: _zet(at, "walvis/staart#%d" % i, w.plaat("staart%d" % i, 0))
	_zet(at, "walvis/ver_blij#0", w.plaat("blij", 0))
	_klein(at, "ooievaar/ver#0", ["z.........z.....", "zz.......zz.....", ".zww...wwz......", "..www.wwz.......", "...wwwwww.......", "rrrzwwwwwwwkw...", "...zwwwwwwwwrrrr", "....www........."], Vector2i(8, 5))
	_klein(at, "ooievaar/ver#1", ["................", "................", "................", "...wwwwwww......", "rrrzwwwwwwwkw...", "...zwwwwwwwwrrrr", "..wwww.www......", ".zww.....wz.....", "zz........zz....", "z..........z...."], Vector2i(8, 5))
	var nest := ["..bbbbbbbbbbbb..", ".bdbtbdbtbdbtbd.", "..bdbtbdbtbdbt..", "...bbdbbdbbdb..."]
	_klein(at, "ooievaar/ver_nest#leeg", nest, Vector2i(8, 4))
	_klein(at, "ooievaar/ver_nest#0", ["........www.....", ".......wwkw.....", ".......wwwwrrrr.", ".......sss......", "...wwwwwwww.....", "zzzwwwwwwww.....", ".zzzwwwwww......"] + nest, Vector2i(8, 11))
	_klein(at, "ooievaar/ver_nest#klep", ["..r.............", "...r.www........", "....wwkww.......", "....www.ww......", ".......sss......", "...wwwwwwww.....", "zzzwwwwwwww.....", ".zzzwwwwww......"] + nest, Vector2i(8, 12))
	at.bewaar(uit, "figuren18", 256)

static func _zet(at: Object, naam: String, pl: Art.Plaat) -> void: at.zet(naam, pl.img, pl.dx, pl.dy)

const KL := {"w": Color("#FAF7F1"), "z": Color("#4A4658"), "r": Color("#E8604A"), "k": Color("#4F3D37"), "s": Color("#4C86C8"), "b": Color("#B98A54"), "d": Color("#8C6240"), "t": Color("#D9B27A")}

## Een klein plaatje in letters, met een dunne donkere rand eromheen.
static func _klein(at: Object, naam: String, rijen: Array, o: Vector2i) -> void:
	var b := (rijen[0] as String).length() + 2
	var img := Image.create_empty(b, rijen.size() + 2, false, Image.FORMAT_RGBA8)
	for j in rijen.size(): for i in (rijen[j] as String).length():
		if rijen[j][i] != ".": img.set_pixel(i + 1, j + 1, KL[rijen[j][i]])
	var uit := img.duplicate() as Image
	for y in img.get_height(): for x in b:
		if img.get_pixel(x, y).a > 0.0: continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q := Vector2i(x, y) + d
			if q.x >= 0 and q.y >= 0 and q.x < b and q.y < img.get_height() and img.get_pixelv(q).a > 0.0: uit.set_pixel(x, y, img.get_pixelv(q).darkened(0.45))
	at.zet(naam, uit, -o.x - 1, -o.y - 1)
