# SPDX-License-Identifier: GPL-3.0-or-later
class_name DruppelLicht
extends Node2D
## Druppels die een voor een vallen, landen, en licht gaan geven (docs/VERHAAL-4.md, "Zo wordt een oude letter een nieuwe"). Alles in kunstpixels van de plek.
##   var d := DruppelLicht.hang(r.wereld.toneel())
##   d.val(punt, land)      er valt een druppel naar dit punt; `land` gebeurt als hij er is
##   d.blijf(punt)          ... en hier blijft hij hangen, als lichtje, en danst een beetje
##   d.wip_weg()            alle lichtjes die hier hangen springen eraf, en dan is dit weg

const VAL_S := 0.42
const HOOG := 46.0                     ## zo ver erboven begint hij
const WEG_S := 0.7
const BLAUW: Array[Color] = [Color("2f6f9e"), Color("7fd0ee"), Color("e9fbff")]

var _valt: Array = []                  ## [punt, s, land]
var _hangt: Array[Vector2] = []
var _weg := -1.0                       ## s: zo lang springen ze er al af
var _t := 0.0

static func hang(toneel: Node) -> DruppelLicht:
	var d := DruppelLicht.new()
	d.z_index = 4052                                         # net voor een letter met ogen
	toneel.add_child(d)
	return d

func val(punt: Vector2, land := Callable()) -> void:
	if not Hoofd.rust: _valt.append([punt, 0.0, land])
	elif land.is_valid(): land.call()

func blijf(punt: Vector2) -> void:
	_hangt.append(punt)
	queue_redraw()

func wip_weg() -> void:
	if Hoofd.rust: queue_free()
	else: _weg = 0.0

func _process(delta: float) -> void:
	_t += delta
	for q: Array in _valt.duplicate():
		q[1] += delta
		if q[1] < VAL_S: continue
		_valt.erase(q)
		if q[2].is_valid(): q[2].call()
	if _weg >= 0.0:
		_weg += delta
		if _weg > WEG_S: queue_free()
	queue_redraw()

func _draw() -> void:
	for q: Array in _valt:
		var d := clampf(q[1] / VAL_S, 0.0, 1.0)
		_druppel((q[0] - Vector2(0.0, HOOG * (1.0 - d * d))).round())
	for i in _hangt.size():
		var p := _hangt[i] + Vector2(0.0, roundf(sin(_t * 5.0 + i * 2.1) * 1.4))
		if _weg >= 0.0:                                      # elk een andere kant op, met een boogje, en weer een druppel
			var d := _weg / WEG_S
			_druppel((p + Vector2((i - 1) * 26.0 * d, -34.0 * sin(d * PI) + 30.0 * d * d)).round(), 1.0 - maxf(0.0, d - 0.6) * 2.5)
		else: Schrift.teken_lichtje(self, p.floor(), 4, _t + i * 1.3)

func _druppel(p: Vector2, a := 1.0) -> void:
	for k in 3:
		var m := 3 - k
		var kleur := BLAUW[k]
		kleur.a *= a
		draw_rect(Rect2(p + Vector2(-m, 1 - m), Vector2(2 * m + 1, 2 * m)), kleur)
		if k < 2: draw_rect(Rect2(p + Vector2(-m + 1, -m - 1), Vector2(2 * m - 1, 2 * m + 3)), kleur)
	var top := BLAUW[0]
	top.a *= a
	draw_rect(Rect2(p + Vector2(0, -6), Vector2(1, 3)), top)
