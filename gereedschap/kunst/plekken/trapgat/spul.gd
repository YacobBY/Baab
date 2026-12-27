# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in het trapgat staat en hangt.
##   slak({"houding": "rust"})        Sabir met het stuk richel waar hij op rust; "weg": alleen de richel. Zijn plaat komt van bouwer dieren: spel/beeld/dieren/slak.png (verandert die, bak dan opnieuw)
##   trommel({"houding": "rust", "druppel": -1})   de trommel op zijn krukje, en een druppel die uit het donker valt (0 tot 3). Ook die plaat komt uit spel/beeld/dieren/
##   trommelbord sabirbord({"licht": false})   leeg hout       glas({"tik": 0})   plank()  tegen de muur
##   gat({"beeld": 0})     het donkere gat zelf, om op te tikken; 1 en 2: er gaat een zacht licht rond       trapop()   trapaf()
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Toren := preload("res://plekken/trapgat/toren.gd")
const M := preload("res://plekken/trapgat/maten.gd")
const R := preload("res://plekken/trapgat/rijen.gd")

## Een beeldje van een dier uit het spel, met zijn voetpunt op `op`, op het doek.
static func dier(v: Vel, wie: String, houding: String, op: Vector2i) -> void:
	var map := ProjectSettings.globalize_path("res://").path_join("../../spel/beeld/dieren/")
	var platen: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(map + wie + ".json"))["platen"]
	var q: Dictionary = platen["%s/%s/0" % [wie, houding]]
	var img := Image.load_from_file(map + wie + ".png")
	for y in int(q["h"]): for x in int(q["b"]):
		var k := img.get_pixel(int(q["x"]) + x, int(q["y"]) + y)
		if k.a > 0.5: v.kleur(op.x + int(q["dx"]) + x, op.y + int(q["dy"]) + y, Color(k, 1.0))

## Een stenen richel, van de hoek tot `tot`, met een steun eronder.
static func richel(v: Vel, hoek: Vector2i, tot: int, steunen: Array) -> void:
	for x: int in steunen: v.vh([[x - 4, hoek.y + 7], [x + 5, hoek.y + 7], [x + 3, hoek.y + 14], [x - 1, hoek.y + 16]], R.TOREN, 4)
	v.blok(hoek.x, hoek.y, tot, hoek.y + 9, R.TOREN, func(x: int, y: int) -> int: return 0 if y < hoek.y + 3 else 5 if posmod(x - hoek.x, 21) == 20 else 2, {})
	v.omlijn(7)

static func slak(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 240)
	richel(v, M.HOEK, M.RICHEL, [128, 172])
	if not p.get("weg", false): dier(v, "slak", p.get("houding", "rust"), M.HOEK)
	return v.plaat(M.HOEK, Toren.los)

static func trommel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 290)
	var k := M.KRUK
	for x: int in [k.x - 21, k.x + 15]: v.vh([[x, k.y + 5], [x + 6, k.y + 5], [x + (4 if x > k.x else 2), M.KRUKVOET], [x + (8 if x > k.x else -2), M.KRUKVOET]], R.HOUT, 4)
	v.blok(k.x - 17, M.KRUKVOET - 9, k.x + 17, M.KRUKVOET - 6, R.HOUT, 5)
	v.blok(k.x - 27, k.y, k.x + 27, k.y + 6, R.HOUT, func(x: int, y: int) -> int: return 1 if y == k.y else Toren.nerf(x, y, 3, 4), {"rond": 1.5})
	v.omlijn(7)
	dier(v, "trommel", p.get("houding", "rust"), k)
	var n: int = p.get("druppel", -1)
	if n >= 0:
		var y: float = [150, 166, 186, 206][n]
		v.ov(k.x + 12, y, 2.4, 3.2, R.DRUP, 2)
		v.zet(k.x + 12, int(y) - 4, R.DRUP, 3)
		v.kleur(k.x + 12, int(y) - 1, Color.WHITE)
	return v.plaat(Vector2i(k.x, M.KRUKVOET), Toren.los)

static func trommelbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 290)
	Toren.bord(v, M.TROMMELBORD, M.TROMMELHOUT, p.merged({"rij": R.KORAAL, "toon": 3}))
	v.omlijn(7)
	return v.plaat(Vector2i(M.KRUK.x, M.TROMMELBORD.end.y), Toren.los)

static func sabirbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 290)
	Toren.bord(v, M.SABIRBORD, M.SABIRBORD.grow(-4), p.merged({"licht": true}))
	v.omlijn(7)
	return v.plaat(Vector2i(M.SABIRBORD.get_center().x, M.SABIRBORD.end.y), Toren.los)

static func glas(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	var g := M.GLAS
	v.vh([[g.x - 7, g.y - 20], [g.x + 7, g.y - 20], [g.x + 5, g.y], [g.x - 5, g.y]], R.ZILVER, func(x: int, y: int) -> int: return 4 if (x + y) % 2 else 3)
	for y in range(g.y - 18, g.y - 2): v.zet(g.x + 3, y, R.ZILVER, 0)
	v.ov(g.x, g.y - 20, 7, 2, R.ZILVER, 1)
	v.ov(g.x, g.y - 20, 5, 1, R.ZILVER, 5, {"kant": false, "lijn": false})
	v.omlijn(6)
	var t: int = p.get("tik", 0)
	if t > 0: for i in 5: v.st([[g.x + cos(PI + i * PI / 4) * (5 + t * 3), g.y - 24 + sin(PI + i * PI / 4) * (3 + t * 3)], [g.x + cos(PI + i * PI / 4) * (7 + t * 4), g.y - 24 + sin(PI + i * PI / 4) * (5 + t * 4)]], 1.4, R.DRUP, 1, {"lijn": false})
	return v.plaat(g, Toren.hel)

## Een plank op wieltjes, rechtop tegen de muur.
static func plank(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 280)
	var q := M.PLANK
	for y: int in [q.y - 44, q.y - 10]:
		v.ov(q.x + 9, y, 4.6, 4.6, R.IJZER, 3, {"bol": true})
		v.ov(q.x + 9, y, 1.5, 1.5, R.GOUD, 2, {"lijn": false})
	v.vh([[q.x - 4, q.y - 58], [q.x + 4, q.y - 58], [q.x + 4, q.y], [q.x - 6, q.y]], R.HOUT, func(x: int, y: int) -> int: return Toren.nerf(y, x, 2, 9))
	v.omlijn(7)
	return v.plaat(q, Toren.los)

static func gat(p := {}) -> Art.Plaat:
	var d := Vel.new(270, 140)
	var k: int = p.get("beeld", 0)
	for y in range(58, 111): for x in range(76, 194):
		var r := ((Vector2(x + 0.5, y + 0.5) - M.GAT) / M.GATR).length()
		if r > 1.04: continue
		Toren.trap_boven(d, x, y, 0)
		if k > 0 and absf(r - (0.36 if k == 1 else 0.72)) < 0.10: d.tint(x, y, -3)
	return d.plaat(Vector2i(135, 108), func(x: int, y: int) -> float: return Toren.licht(x, y))

## De treden links, omhoog: elke tree een stukje hoger, tot ze uit beeld lopen.
static func trapop(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var r := M.OP
	for i in range(4, -1, -1):
		var x1 := r.end.x - i * 10
		var top := r.end.y - 4 - (i + 1) * 11
		var x0 := maxi(0, x1 - 11)
		v.vh([[0, top], [x1 - 4, top], [x1, top + 6], [0, top + 6]], R.TOREN, func(x: int, y: int) -> int: return 0 if y > top + 4 or x > x1 - 5 else 1, {"kant": false})
		v.blok(0, top + 6, x1, r.end.y - 4 + (2 if i == 0 else 0), R.TOREN, func(x: int, y: int) -> int: return 5 if y == top + 6 or posmod(x + i * 7, 19) == 0 else 3 + (1 if x < x0 else 0), {"kant": false})
	v.omlijn(8)
	return v.plaat(Vector2i(24, r.end.y), Toren.los)

## En rechts omlaag: een gat in de vloer waar de treden in verdwijnen.
static func trapaf(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var r := M.AF
	var binnen := func(q: Vector2) -> bool: return ((q - Vector2(r.end.x + 4, r.get_center().y)) / Vector2(r.size.x + 2, r.size.y / 2.0)).length() < 1.0
	v._vorm(Rect2(r), binnen, R.TOREN, 9, {"kant": false})
	for i in 4:
		var x0 := r.position.x + 4 + i * 11
		v._vorm(Rect2(r), func(q: Vector2) -> bool: return binnen.call(q) and q.x >= x0 and q.x < x0 + 11 and q.y > r.position.y + 11 + i * 7, R.TOREN, func(x: int, y: int) -> int: return 2 + i if x < x0 + 9 else 7, {"kant": false, "lijn": false, "op": true})
	for y in range(r.position.y, r.end.y): for x in range(r.position.x - 1, r.end.x): if v.vol(x, y) and not v.vol(x - 1, y): v.zet(x, y, R.TOREN, 1)
	return v.plaat(Vector2i(250, r.position.y + 2), Toren.los)
