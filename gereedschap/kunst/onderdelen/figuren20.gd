# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse platen van de dieren van verhaal 7: spel/beeld/figuren20.png + .json. `bak.sh figuren20`. Vraag ze gewoon bij `figuren`.
##   schaduw/hommel#0 #1    de reuzenschaduw van Zafir op de muur van de kamer, 92 breed en 70 hoog, vleugels op en neer: een dikke buik en twee sprieten. (0, 0) = zijn midden
##   raam/thee#0 #1         het zomerraam: de wachter en oma aan de thee, als silhouet; bij #1 drinkt zij. ongeveer 85 breed en 40 hoog; (0, 0) = midden op de vensterbank
##   oma/bootje#0 #1        oma heel klein, om in een bootje te zetten: bij #1 zwaait ze. 13 breed; (0, 0) = haar voeten.   oma/bootje_groot#0 #1  twee keer zo groot
##   wachter/ver#0 #1 #2    de wachter heel klein in het hoogste raam: hij kijkt, en zwaait (#1 en #2 om en om). 18 breed; (0, 0) = midden op de vensterbank.   wachter/wiel#0 #1   zijn silhouet aan het wiel van de lamp
##   schaduw/<wie>#0 tot #3    de schaduwdans van het feest: jij stip baba nabil rana noera yara tuinman haan leeuw beer wasbeer bakker goudsmid qamar hondje wachter oma. Hoe ze werken staat in kern/dieren/_schaduw.gd
const Art := preload("res://kern/art.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")
const S := preload("res://kern/dieren/_schaduw.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")

static func _vol(_x: int, _y: int) -> float: return 0.0

static func bak(uit: String) -> void:
	var at := Atlas.new()
	for i in 2: _zet(at, "schaduw/hommel#%d" % i, _hommel(i))
	for i in 2: _zet(at, "raam/thee#%d" % i, _thee(i))
	for i in 2: _zet(at, "wachter/wiel#%d" % i, S.silhouet("wachter@bril", "draait" + "AB"[i], 1, 1.0))
	var oma := [["g.......g....", "gg.....gg....", "ggggggggg....", "gwXgggXwg....", "gwwwnwwwg....", ".wwwwwwwg....", ".pppppppp....", ".PpPpPpPp....", ".gpppppgg....", ".ggwwwggb....", ".ggwwwgBBB...", "..gg.ggBBB..."],
		["g.......g..w.", "gg.....gg..ww", "ggggggggg..gg", "gwXgggXwg.gg.", "gwwwnwwwggg..", ".wwwwwwwgg...", ".pppppppp....", ".PpPpPpPp....", ".gpppppgg....", ".ggwwwggb....", ".ggwwwgBBB...", "..gg.ggBBB..."]]
	for i in 2: for m in 2: _klein(at, "oma/bootje%s#%d" % ["_groot" if m else "", i], oma[i], Vector2i(4, 12), m + 1)
	var kijkt := ["......bbbbb...", ".sss..bLbLb...", "sSSSs.gggggg..", "SsSsSsgXggXg..", "sSSSsSggggggg.", "SsSsSsgrmmrg..", "sSSSsSsgggg...", "ssssssgGgg...."]
	var zwaai := [["............g.", "............gg", "......bbbbb.gg", ".sss..bLbLb.gg", "sSSSs.ggggggg.", "SsSsSsgXggXgg.", "sSSSsSgggggg..", "SsSsSsgrmmrg..", "sSSSsSsgggg...", "ssssssgGgg...."],
		["..............", ".............g", "......bbbbb.gg", ".sss..bLbLbgg.", "sSSSs.ggggggg.", "SsSsSsgXggXgg.", "sSSSsSgggggg..", "SsSsSsgrmmrg..", "sSSSsSsgggg...", "ssssssgGgg...."]]
	_klein(at, "wachter/ver#0", kijkt, Vector2i(7, 8), 1)
	for i in 2: _klein(at, "wachter/ver#%d" % (i + 1), zwaai[i], Vector2i(7, 10), 1)
	var dans := S.alle()
	for n: String in dans: _zet(at, n, dans[n])
	at.bewaar(uit, "figuren20", 768)

static func _zet(at: Object, naam: String, pl: Art.Plaat) -> void: at.zet(naam, pl.img, pl.dx, pl.dy)

const KL := {"g": Color("#B7B3BC"), "w": Color("#FBF7F2"), "X": Color("#33284A"), "n": Color("#DE8788"), "p": Color("#A8698F"), "P": Color("#E9B7C9"), "B": Color("#C98A58"), "b": Color("#8E5A45")}
const KL_W := {"g": Color("#A9D17E"), "G": Color("#7DAF63"), "s": Color("#D8A874"), "S": Color("#A9774F"), "X": Color("#33284A"), "b": Color("#C99A3C"), "L": Color("#CDEAF2"), "r": Color("#EDB49A"), "m": Color("#5E7A4A")}

static func _klein(at: Object, naam: String, rijen: Array, o: Vector2i, maat: int) -> void:
	var kl: Dictionary = KL_W if naam.begins_with("wachter") else KL
	var b := (rijen[0] as String).length() * maat + 2
	var img := Image.create_empty(b, rijen.size() * maat + 2, false, Image.FORMAT_RGBA8)
	for j in rijen.size(): for i in (rijen[j] as String).length():
		if rijen[j][i] != ".": img.fill_rect(Rect2i(i * maat + 1, j * maat + 1, maat, maat), kl[rijen[j][i]])
	var uit := img.duplicate() as Image
	for y in img.get_height(): for x in b:
		if img.get_pixel(x, y).a > 0.0: continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q := Vector2i(x, y) + d
			if q.x >= 0 and q.y >= 0 and q.x < b and q.y < img.get_height() and img.get_pixelv(q).a > 0.0: uit.set_pixel(x, y, img.get_pixelv(q).darkened(0.45))
	at.zet(naam, uit, -o.x * maat - 1, -o.y * maat - 1)

## Van heel dichtbij bij de zon: groot en vaag van vorm, maar je ziet wat het is als je het weet.
static func _hommel(i: int) -> Art.Plaat:
	var v := Vel.new(120, 100)
	var m := Vector2(58, 60)
	var k: Array = [S.KLEUR]
	var o := {"lijn": false, "kant": false}
	v.ov(m.x, m.y, 36, 27, k, 0, o)
	v.ov(m.x + 30, m.y + 1, 19, 18, k, 0, o)
	for q: Array in [[-10, 14], [6, 18]]:                       # vleugels
		if i == 0: v.vh([[m.x + q[0] - 6, m.y - 18], [m.x + q[0] - 22, m.y - 44], [m.x + q[0] - 10, m.y - 52], [m.x + q[0] + 6, m.y - 44], [m.x + q[0] + 10, m.y - 18]], k, 0, o)
		else: v.vh([[m.x + q[0] - 6, m.y - 18], [m.x + q[0] - 32, m.y - 30], [m.x + q[0] - 26, m.y - 38], [m.x + q[0], m.y - 34], [m.x + q[0] + 10, m.y - 18]], k, 0, o)
	for q: Array in [[34, -14, 40, -30, 52, -34], [40, -12, 50, -24, 60, -24]]:      # twee sprieten met een knopje
		v.slinger([[m.x + q[0], m.y + q[1]], [m.x + q[2], m.y + q[3]], [m.x + q[4], m.y + q[5]]], 3.0, k, 0, o)
		v.ov(m.x + q[4], m.y + q[5], 3.4, 3.4, k, 0, o)
	for x: int in [-14, 0, 14]: v.st([[m.x + x, m.y + 24], [m.x + x + 3, m.y + 33]], 3.0, k, 0, o)
	return v.plaat(Vector2i(m), _vol)

## Twee koppen aan een tafeltje, met een kopje ertussen.
static func _thee(i: int) -> Art.Plaat:
	var w := S.silhouet("wachter@bril", "zitpraatB", 1, 0.8)
	var o := S.silhouet("oma", "theeB" if i else "theeA", 3, 0.8)
	var img := Image.create_empty(120, 80, false, Image.FORMAT_RGBA8)
	var voet := Vector2i(60, 70)
	img.blend_rect(w.img, Rect2i(Vector2i.ZERO, w.img.get_size()), voet + Vector2i(w.dx - 22, w.dy + 3))
	img.blend_rect(o.img, Rect2i(Vector2i.ZERO, o.img.get_size()), voet + Vector2i(o.dx + 24, o.dy + 3))
	img.fill_rect(Rect2i(voet.x - 6, voet.y - 9, 11, 2), S.KLEUR)      # het tafeltje, met een theepot
	img.fill_rect(Rect2i(voet.x - 3, voet.y - 14, 5, 5), S.KLEUR)
	img.fill_rect(Rect2i(voet.x - 2, voet.y - 16, 3, 2), S.KLEUR)
	img.fill_rect(Rect2i(voet.x - 1, voet.y - 7, 2, 7), S.KLEUR)
	img.fill_rect(Rect2i(voet.x + 38, 0, 40, 80), Color(0, 0, 0, 0))      # het puntje van haar staart valt buiten het raam
	img.fill_rect(Rect2i(0, voet.y, 120, 10), Color(0, 0, 0, 0))       # onder de vensterbank zie je niets
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - voet.x, r.position.y - voet.y)
