# SPDX-License-Identifier: GPL-3.0-or-later
class_name Druppels
extends Node2D
## Water in druppels: op het glas van je scherm, van een dier dat nat is, en uit een gieter. Ze gaan vanzelf weg.
##   r._boven.add_child(Druppels.op_het_glas(r.wereld.size, 4.0))      in eenheden, over het hele beeld
##   dier.add_child(Druppels.van_een_dier(dier, 8.0))                  in kunstpixels, om zijn voet heen
##   await Druppels.boog(r.wereld, van, naar)                          van de gieter naar de aarde, twee punten in de plek

const WATER := {"rand": Color("4f8fb0"), "vol": Color("9ad4ea"), "licht": Color("e9f8ff")}
const THEE := {"rand": Color("7d3f16"), "vol": Color("d9822b"), "licht": Color("ffe3b0")}
const VAL := 190.0                     ## kunstpixels per tel per tel

var _l: Array = []                     ## per druppel: {p, v, na (s), groot, soort}
var _t := 0.0
var _duur := 4.0
var _dier: Node2D
var _straks := 0.0
var _kleur := WATER
var _lot := RandomNumberGenerator.new()

# ------------------------------------------------------------------ op het glas

static func op_het_glas(maat: Vector2, s: float) -> Druppels:
	var d := Druppels.new()
	d._duur = s
	d._lot.randomize()
	d.z_index = 60
	d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var plekken: Array[Vector2] = []
	for i in 60:                                             # los van elkaar: samen zijn het anders vlekken
		var p := Vector2(d._lot.randf_range(0.04, 0.96) * maat.x, d._lot.randf_range(0.03, 0.9) * maat.y)
		if plekken.size() < 24 and plekken.all(func(q: Vector2) -> bool: return q.distance_to(p) > 46.0): plekken.append(p)
	for i in plekken.size(): d._l.append({"p": plekken[i], "na": d._lot.randf_range(0.0, 0.35), "loopt": s * d._lot.randf_range(0.35, 0.8), "groot": [1, 1, 2, 2, 3][i % 5], "soort": 0})
	return d

func _teken_glas() -> void:
	for q: Dictionary in _l:
		var er := clampf((_t - q["na"]) / 0.12, 0.0, 1.0)
		if er <= 0.0: continue
		var weg := maxf(0.0, _t - q["loopt"])
		var p: Vector2 = q["p"] + Vector2(roundf(sin(weg * 3.0 + q["na"] * 20.0) * 3.0), weg * weg * 130.0 + weg * 14.0)
		var a := (1.0 - smoothstep(_duur - 0.5, _duur, _t)) * er
		var t := _op_glas(3 + 2 * int(q["groot"]))
		var m := t.get_size() * PixelVak.PX * (0.6 + 0.4 * er)
		p = (p / PixelVak.PX).round() * PixelVak.PX
		if weg > 0.0: draw_rect(Rect2(p + Vector2(-PixelVak.PX, -m.y * 0.4 - minf(26.0, weg * 60.0)), Vector2(PixelVak.PX * 2.0, minf(26.0, weg * 60.0))), Color(WATER["licht"], a * 0.3))      # hij laat een spoor na
		draw_texture_rect(t, Rect2(p - m * 0.5, m), false, Color(1, 1, 1, a))

static var _platen := {}
## Een druppel zoals hij op glas zit, met straal r: je kijkt erdoorheen, onderin is hij het lichtst, en bovenin zit een glimpje.
static func _op_glas(r: int) -> ImageTexture:
	if not _platen.has(r):
		var hoog := r + r / 2
		var b := Image.create_empty(2 * r + 3, r + hoog + 3, false, Image.FORMAT_RGBA8)
		var m := Vector2(r + 1, hoog + 1)
		for y in b.get_height(): for x in b.get_width():
			var q := Vector2(x, y) - m
			var breed := float(r) if q.y >= 0.0 else r * sqrt(maxf(0.0, 1.0 - pow(-q.y / hoog, 1.35)))      # van boven loopt hij rond toe
			var ver := q.length() / r if q.y >= 0.0 else maxf(absf(q.x) / maxf(breed, 0.6), -q.y / hoog)
			if ver > 1.0 + 0.5 / r: continue
			var rand := ver > 1.0 - 1.1 / r
			var licht := clampf(0.5 + q.y / (1.6 * r) + q.x / (4.0 * r), 0.0, 1.0)
			b.set_pixel(x, y, Color(WATER["rand"], 0.72) if rand else Color((WATER["vol"] as Color).lerp(WATER["licht"], floorf(licht * 3.0) / 3.0), 0.3 + 0.3 * licht))
		for q: Vector2 in [Vector2(-0.45, -0.35), Vector2(-0.45, -0.1), Vector2(-0.25, -0.5)]: b.fill_rect(Rect2i(Vector2i((m + q * r).round()), Vector2i.ONE * maxi(1, r / 4)), Color(1, 1, 1, 0.95))
		_platen[r] = ImageTexture.create_from_image(b)
	return _platen[r]

# ------------------------------------------------------------------ van een dier

static func van_een_dier(dier: Node2D, s: float) -> Druppels:
	var d := Druppels.new()
	d._duur = s
	d._dier = dier
	d._lot.randomize()
	d.name = "druipt"
	return d

func _laat_vallen(delta: float) -> void:
	_straks -= delta
	if _t < _duur and _straks <= 0.0 and is_instance_valid(_dier) and _dier.visible:
		_straks = lerpf(0.1, 0.34, _t / _duur) * _lot.randf_range(0.6, 1.4)
		var r: Rect2 = _dier.vlak()
		_l.append({"p": Vector2(_lot.randf_range(-0.36, 0.36) * r.size.x, -r.size.y * _lot.randf_range(0.15, 0.75)), "v": Vector2(_lot.randf_range(-5, 5), _lot.randf_range(0, 14)), "soort": 1, "tot": _lot.randf_range(-2.0, 3.0)})
	for q: Dictionary in _l:
		if q["soort"] == 1:
			q["v"].y += VAL * delta
			q["p"] += q["v"] * delta
			if q["p"].y < q["tot"]: continue
			q["p"].y = q["tot"]
			q["soort"] = 2
			q["v"].x = 0.0                                   # hij spat: zo lang al
		else: q["v"].x += delta
	_l = _l.filter(func(q: Dictionary) -> bool: return q["soort"] == 1 or q["v"].x < 0.18)

func _teken_vallend() -> void:
	for q: Dictionary in _l:
		var p: Vector2 = q["p"].round()
		if q["soort"] == 1:
			draw_rect(Rect2(p + Vector2(-1, -2), Vector2(3, 4)), Color(WATER["rand"], 0.6))
			draw_rect(Rect2(p + Vector2(0, -3), Vector2(1, 4)), WATER["vol"])
			draw_rect(Rect2(p + Vector2(0, -1), Vector2(1, 1)), WATER["licht"])
		else:
			var w := 1.0 + floorf(q["v"].x * 16.0)
			for x: float in [-w, w]: draw_rect(Rect2(p + Vector2(x, -1.0), Vector2(1, 1)), Color(WATER["vol"], 1.0 - q["v"].x * 5.0))

# ------------------------------------------------------------------ uit de gieter

## Een straal van druppels, met een boog. Klaar als de laatste geland is. `kleur`: WATER of THEE.
static func boog(wereld: Scherm, van: Vector2, naar: Vector2, s := 1.1, kleur := WATER) -> void:
	if Hoofd.rust: return
	var d := Druppels.new()
	d._duur = s
	d._kleur = kleur
	d._lot.randomize()
	d.z_index = 3500
	wereld.toneel().add_child(d)
	var hoog := minf(van.y, naar.y) - 26.0 - absf(naar.x - van.x) * 0.22      # het punt waar de boog naartoe trekt
	const N := 54
	for i in N:
		var q := naar + Vector2(d._lot.randf_range(-9, 9), d._lot.randf_range(-2, 3))
		d._l.append({"p": van, "naar": q, "top": Vector2(lerpf(van.x, q.x, 0.45), hoog + d._lot.randf_range(-4, 4)), "na": s * 0.66 * i / N, "groot": 1 + int(i % 3 > 0), "soort": 3})
	await d.tree_exited

const VLUCHT := 0.42                   ## s: zo lang is een druppel onderweg
func _teken_boog() -> void:
	for q: Dictionary in _l:
		var x: float = (_t - q["na"]) / VLUCHT
		if x <= 0.0 or x > 1.35: continue
		if x < 1.0:
			var p: Vector2 = (q["p"] as Vector2).lerp(q["top"], x).lerp((q["top"] as Vector2).lerp(q["naar"], x), x).round()
			var g: int = q["groot"]
			draw_rect(Rect2(p - Vector2(1, 1), Vector2(g + 2, g + 2)), Color(_kleur["rand"], 0.55))
			draw_rect(Rect2(p, Vector2(g, g)), _kleur["vol"])
			draw_rect(Rect2(p, Vector2(1, 1)), _kleur["licht"])
		else: for kant: float in [-1.0, 1.0]: draw_rect(Rect2((q["naar"] + Vector2(kant * (x - 1.0) * 14.0, -3.0 + (x - 1.0) * 6.0)).round(), Vector2(q["groot"], 1)), _kleur["vol"])

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	_t += delta
	if _dier != null: _laat_vallen(delta)
	queue_redraw()
	if _t > _duur and (_dier == null or _l.is_empty()): queue_free()

func _draw() -> void:
	if _l.is_empty(): return
	match int(_l[0]["soort"]):
		0: _teken_glas()
		3: _teken_boog()
		_: _teken_vallend()
