# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het kleine leven van verhaal 5, zonder stem, als losse platen: spel/beeld/figuren11.png + .json. `bak.sh figuren11`
## Vraag ze gewoon bij `figuren`: Kijkgat.los(r.wereld, "krab/bordje#0", punt), en dan n.wissel("krab/bordje#hoog"). Wat geen # heeft (krab/loopt, vis/hangt) beweegt vanzelf.
##   krab/bordje    de krab van de markt, met het halve bordje van zijn mand naast zich: de scheur zit links. (0, 0) = de vloer onder hem. #0 #hoog (hij steekt het omhoog) #knip (klik, met een schaar)
##   krab/loopt     hij komt eraan, zijwaarts, met het bordje op zijn kop: #0 en #1 om en om.   krab/leeg#0  en #blij  zonder bordje
##   vis/hangt      een vis die even stil blijft hangen boven het water, en kijkt: #0 en #1 om en om. (0, 0) = zijn midden.   vis/op#0  recht omhoog;  vis/neer#0  met zijn kop omlaag;  vis/kijkt#0 #knipper
##   meeuw/slaapt   op de paal, met haar kop in een broodje: #0 en #1 om en om.   meeuw/wakker#0.   (0, 0) = tussen haar poten: de top van de paal
##   schildpad/poot uit een raam ver weg, naar rechts en omlaag: #0 (alleen het puntje op de vensterbank) #1 #2 (helemaal uitgestrekt); en met het pakje: #pak2 #pak1 #pak0, de weg terug.
##                  (0, 0) = midden op de vensterbank. Hij past in een raam van 14 breed.   schildpad/poot_groot  hetzelfde, twee keer zo groot, voor als het beeld erop inzoomt
##   dana/bal       de gouden bal los, #0 tot #3 = een kwartslag verder. (0, 0) = zijn midden.   Dana zelf tekent beeld1/dolfijn.gd
const Art := preload("res://kern/art.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("res://plekken/markt/rijen.gd")
const Krab := preload("res://kern/klein/beestjes.gd")
const Meeuw := preload("res://kern/klein/meeuw_slaapt.gd")
const Dolfijn := preload("res://beeld1/dolfijn.gd")
const Raam4 := preload("res://plekken/dak/torenraam4.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")

static func _vol(_x: int, _y: int) -> float: return 0.0

static func bak(uit: String) -> void:
	var at := Atlas.new()
	_krab(at)
	_vis(at)
	var m := Meeuw.new()
	for q: Array in [["slaapt#0", "slaaptA"], ["slaapt#1", "slaaptB"], ["wakker#0", "wakker"]]: _zet(at, "meeuw/" + q[0], m.plaat(q[1], 3))
	for i in 4: _zet(at, "dana/bal#%d" % i, Dolfijn.bal({"rol": i}))
	for g: Array in [["poot", 1.0], ["poot_groot", 2.0]]:
		for i in 3:
			_zet(at, "schildpad/%s#%d" % [g[0], i], _poot(i, false, g[1]))
			_zet(at, "schildpad/%s#pak%d" % [g[0], i], _poot(i, true, g[1]))
	at.bewaar(uit, "figuren11", 256)

static func _zet(at: Object, naam: String, pl: Art.Plaat) -> void: at.zet(naam, pl.img, pl.dx, pl.dy)

static func _stapel(lagen: Array) -> Art.Plaat:
	var vlak := Rect2i(lagen[0].dx, lagen[0].dy, lagen[0].img.get_width(), lagen[0].img.get_height())
	for l: Art.Plaat in lagen: vlak = vlak.merge(Rect2i(l.dx, l.dy, l.img.get_width(), l.img.get_height()))
	var img := Image.create_empty(vlak.size.x, vlak.size.y, false, Image.FORMAT_RGBA8)
	for l: Art.Plaat in lagen: img.blend_rect(l.img, Rect2i(Vector2i.ZERO, l.img.get_size()), Vector2i(l.dx, l.dy) - vlak.position)
	return Art.Plaat.new(img, vlak.position.x, vlak.position.y)

# ------------------------------------------------------------------ de krab

## Het halve bordje dat aan zijn mand hing (plekken/markt/spul.gd, mand): even groot, met dezelfde scheur links.
static func _bordje(o: Vector2i) -> Art.Plaat:
	var v := Vel.new(60, 50)
	var m := Vector2(30, 40)
	v.vh([[m.x - 11, m.y - 22], [m.x + 14, m.y - 22], [m.x + 14, m.y - 2], [m.x - 10, m.y - 2], [m.x - 13, m.y - 6], [m.x - 9.6, m.y - 9], [m.x - 13.4, m.y - 13], [m.x - 9.8, m.y - 17], [m.x - 12.6, m.y - 20]], R.HOUT, 2)
	v.vh([[m.x - 8, m.y - 20], [m.x + 12, m.y - 20], [m.x + 12, m.y - 4], [m.x - 7.6, m.y - 4], [m.x - 9.6, m.y - 7], [m.x - 6.4, m.y - 10], [m.x - 9.8, m.y - 13], [m.x - 6.6, m.y - 17]], [Spullen.BORD], 0, {"lijn": false, "kant": false})
	v.omlijn(6)
	var pl := v.plaat(Vector2i(m), _vol)
	return Art.Plaat.new(pl.img, pl.dx + o.x, pl.dy + o.y)

static func _krab(at: Object) -> void:
	var k := Krab.new()
	k.naam = "krab"
	k.groot = 0.95
	_zet(at, "krab/leeg#0", k.plaat("rust", 3))
	_zet(at, "krab/leeg#blij", k.plaat("knipA", 3))
	_zet(at, "krab/bordje#0", _stapel([_bordje(Vector2i(22, 5)), k.plaat("rust", 3)]))
	_zet(at, "krab/bordje#knip", _stapel([_bordje(Vector2i(22, 5)), k.plaat("knipB", 3)]))
	_zet(at, "krab/bordje#hoog", _stapel([_bordje(Vector2i(-1, -15)), k.plaat("knipA", 3)]))
	for i in 2: _zet(at, "krab/loopt#%d" % i, _stapel([_bordje(Vector2i(-1, -15 + i)), k.plaat(["loopA", "loopB"][i], 3)]))

# ------------------------------------------------------------------ de vis

const VISJE: Array = [Color("#FFF0C2"), Color("#FBCB6C"), Color("#F29B4E"), Color("#DC7145"), Color("#A94D3E")]

## Een ronde oranje vis van opzij, naar links. `tik` = haar staart; `oog` open of dicht.
static func _vis_van_opzij(tik: float, open: bool, hoek: float) -> Art.Plaat:
	var img := Image.create_empty(34, 34, false, Image.FORMAT_RGBA8)
	var bin := func(q: Vector2) -> int:
		var u := q.rotated(-hoek)
		# staart
		if u.x > 5.5 and u.x < 12.0:
			var w := (u.x - 5.5) * 0.95 + 1.2
			var mid := tik * (u.x - 5.5) * 0.34
			if absf(u.y - mid) < w and not (u.x > 9.4 and absf(u.y - mid) < (u.x - 9.4) * 1.2): return 3 if absf(u.y - mid) > w - 1.4 else 2
		# rugvin en buikvin
		if u.x > -3.0 and u.x < 4.0 and u.y < -4.6 and u.y > -8.0 + absf(u.x - 0.6) * 0.8: return 3
		if u.x > -1.0 and u.x < 3.0 and u.y > 4.4 and u.y < 7.2 - absf(u.x - 1.6): return 3
		if (u / Vector2(8.6, 5.9)).length() <= 1.0:
			var l := (u - Vector2(-1.0, -3.0)).length()
			if u.y > 2.6: return 0
			if u.x > -2.6 and u.x < -1.4 and absf(u.y) < 3.6: return 3      # de rand van haar kieuw
			return 1 if l < 3.6 else 2
		return -1
	for y in 34: for x in 34:
		var t: int = bin.call(Vector2(x - 16.5, y - 16.5))
		if t >= 0: img.set_pixel(x, y, VISJE[t])
	var om := Image.create_empty(34, 34, false, Image.FORMAT_RGBA8)
	for y in 34: for x in 34:
		if img.get_pixel(x, y).a > 0.0: om.set_pixel(x, y, img.get_pixel(x, y)); continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q := Vector2i(x, y) + d
			if q.x >= 0 and q.y >= 0 and q.x < 34 and q.y < 34 and img.get_pixelv(q).a > 0.0: om.set_pixel(x, y, VISJE[4])
	var o := (Vector2(-5.0, -1.4).rotated(hoek) + Vector2(16.5, 16.5)).round()
	for j in range(-2, 3): for i in range(-2, 3):
		if Vector2(i, j).length() > 2.3: continue
		var k := Color("#FFFDF6") if open else VISJE[1]
		if open and Vector2(i + 0.4, j).length() < 1.5: k = Color("#3A2A33")
		if not open and j == 0: k = Color("#3A2A33")
		om.set_pixel(int(o.x) + i, int(o.y) + j, k)
	if open: om.set_pixel(int(o.x), int(o.y) - 1, Color.WHITE)
	var mnd := (Vector2(-8.0, 1.6).rotated(hoek) + Vector2(16.5, 16.5)).round()
	for i in 2: om.set_pixel(int(mnd.x) + i, int(mnd.y), VISJE[4])
	var r := om.get_used_rect()
	return Art.Plaat.new(om.get_region(r), r.position.x - 17, r.position.y - 17)

static func _druppels(pl: Art.Plaat, k: int) -> Art.Plaat:
	var img := Image.create_empty(pl.img.get_width() + 6, pl.img.get_height() + 8, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(3, 0))
	for q: Array in [[4, 0], [10, 3], [17, 1], [22, 4]]:
		var y: int = pl.img.get_height() + 1 + (q[1] + k * 2) % 5
		for j in 2: if q[0] < img.get_width() and y + j < img.get_height(): img.set_pixel(q[0], y + j, [Color("#F6FAF8"), Color("#9DDAE0")][j])
	return Art.Plaat.new(img, pl.dx - 3, pl.dy)

static func _vis(at: Object) -> void:
	_zet(at, "vis/hangt#0", _druppels(_vis_van_opzij(1.0, true, 0.0), 0))
	_zet(at, "vis/hangt#1", _druppels(_vis_van_opzij(-1.0, true, 0.0), 1))
	_zet(at, "vis/kijkt#0", _vis_van_opzij(0.3, true, 0.0))
	_zet(at, "vis/kijkt#knipper", _vis_van_opzij(0.3, false, 0.0))
	_zet(at, "vis/op#0", _druppels(_vis_van_opzij(0.6, true, 1.1), 0))
	_zet(at, "vis/neer#0", _vis_van_opzij(-0.6, true, -1.1))

# ------------------------------------------------------------------ de poot van de schildpad

## ver 0: het puntje op de vensterbank; 1: halverwege; 2: helemaal uitgestrekt. Met `pak` houdt hij het pakje met de rode strik vast.
static func _poot(ver: int, pak: bool, maat: float) -> Art.Plaat:
	var v := Vel.new(120, 90)
	var m := Vector2(40, 40)
	var g: Array = Raam4.GROEN
	var a := m + Vector2(-3, -1) * maat
	var b: Vector2 = m + ([Vector2(3, -2), Vector2(9, 1), Vector2(15, 7)][ver] as Vector2) * maat
	var knik := (a + b) * 0.5 + Vector2(1.0, -2.6) * maat
	v.st([[a.x, a.y], [knik.x, knik.y], [b.x, b.y]], 5.4 * maat, g, 2)
	v.ov(a.x, a.y, 3.6 * maat, 3.8 * maat, g, 2, {"lijn": false})
	for i in 1 + ver:                                    # rimpels
		var q := a.lerp(b, (i + 0.6) / (2.2 + ver)) + Vector2(0, -1.0) * maat
		v.st([[q.x - 0.6 * maat, q.y - 1.6 * maat], [q.x + 0.4 * maat, q.y + 1.4 * maat]], maxf(1.0, 0.6 * maat), g, 4, {"op": true, "lijn": false, "kant": false})
	if pak:
		var p := b + Vector2(4.6, 4.2) * maat
		v.blok(p.x - 4.0 * maat, p.y - 3.0 * maat, p.x + 4.0 * maat, p.y + 4.0 * maat, [Color("#FFF3D2"), Color("#F6E2B8"), Color("#E3C58F"), Color("#C09B68"), Color("#8B6B4C")], 1)
		var rood: Array = [Color("#F0857A"), Color("#DE554A"), Color("#B93A38"), Color("#8C2C34")]
		v.blok(p.x - 0.8 * maat, p.y - 3.0 * maat, p.x + 0.8 * maat, p.y + 4.0 * maat, rood, 1, {"lijn": false, "kant": false})
		for s: float in [-1.0, 1.0]: v.vh([[p.x, p.y - 3.0 * maat], [p.x + s * 3.4 * maat, p.y - 5.4 * maat], [p.x + s * 3.0 * maat, p.y - 2.6 * maat]], rood, 1, {"kant": false})
	v.ov(b.x + 0.6 * maat, b.y, 3.7 * maat, 3.4 * maat, g, 2, {"lijn": false})      # zijn handje, met drie nagels
	for i in 3: v.ov(b.x + (3.0 + (1 - absi(i - 1)) * 0.9) * maat, b.y + (i - 1) * 2.1 * maat, 0.9 * maat, 0.7 * maat, Raam4.WIT, 0, {"kant": false, "lijn": false})
	v.omlijn(3)
	return v.plaat(Vector2i(m), _vol)
