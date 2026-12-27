# SPDX-License-Identifier: GPL-3.0-or-later
class_name Krijtmuur
extends Node2D
## De muur vol krijt naast de deur van de lamp: steeds hetzelfde woord (daw', licht), de ene keer met een lichtje boven de eerste letter, de andere keer zonder. De wachter wist het niet meer.
##   var k := Krijtmuur.hang(r)      k.licht = "met"  (de woorden met een lichtje lichten op)   "zonder"   ""
##   await k.verschijn(1.6)          de gele streep komt boven, en wordt letters: een woord na het andere, eerst van licht en dan van krijt.   k.tot = 0: er staat nog niets
##   await k.brokkel(punt)           het woord bij dat punt brokkelt af, en wordt weer bijgeschreven
## De letters komen uit het lettertype van het spel (Schrift), dus ze zijn precies zo aan elkaar geschreven als op het bord. Een klinkerteken staat er niet bij: dat schreef hij nooit.

const NAAM := "krijtmuur"
const WOORD := "daw"
const LETTERMAAT := 18
const KRIJT: Array[Color] = [Color("#E9ECF7"), Color("#CDD2E8"), Color("#B0B6D6")]
const LICHT := Color("#FFE27A")
const VAL := 0.7                         ## s dat een woord erover doet om af te brokkelen, en net zo lang om er weer te staan

var licht := "":
	set(w):
		licht = w
		queue_redraw()
var tot := 999:                          ## zoveel woorden staan er al
	set(w):
		tot = w
		queue_redraw()
var woorden: Array = []                  ## [midden, met lichtje, tint]
var _weg := -1
var _t := 0.0                            ## 0 tot 1: brokkelt af; 1 tot 2: wordt weer geschreven
var _romp: Array[Rect2i] = []
var _stip := Vector2.ZERO
var _om := Rect2()

static func hang(r: Regie) -> Krijtmuur:
	var k := hier(r)
	if k != null or not r.op_plek(): return k
	k = Krijtmuur.new()
	k.name = NAAM
	var v: Array = r.kade["krijt"]["vak"]
	k._zet(Rect2(v[0], v[1], v[2], v[3]), int(r.kade["krijt"]["naast"]), int(r.kade["krijt"]["onder"]))
	var ding: Sprite2D = r.wereld.ding("krijtmuur")["s"]
	ding.add_sibling(k)                                      # vlak boven de gladde muur, en achter iedereen
	return k

static func hier(r: Regie) -> Krijtmuur: return r.wereld.toneel().get_node_or_null(NAAM) as Krijtmuur if r.op_plek() else null

func _zet(vak: Rect2, naast: int, onder: int) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var s := Schrift.woord(WOORD)
	for i in s.letters.size(): _romp.append_array(s.strepen(i, LETTERMAAT))
	_stip = s.lichtjes(0, LETTERMAAT)[0]
	_om = Rect2(_romp[0])
	for q in _romp: _om = _om.merge(Rect2(q))
	_om = _om.merge(Rect2(_stip - Vector2(1, 1), Vector2(2, 2)))
	for y in onder: for x in naast:
		var nr := y * naast + x
		woorden.append([(vak.position + Vector2((x + 0.5) * vak.size.x / naast, (y + 0.5) * vak.size.y / onder) + Vector2((nr * 5) % 3 - 1, (nr * 7) % 2)).round(), (nr * 7 + y * 3) % 5 < 2 or nr % 6 == 1, (nr * 11) % 3])

## In kunstpixels, om een woord heen.
func vlak(nr: int) -> Rect2: return Rect2((woorden[nr][0] as Vector2) - _om.size / 2.0, _om.size)

func brokkel(punt: Vector2) -> void:
	if _weg >= 0 or woorden.is_empty(): return
	var nr := 0
	for i in woorden.size(): if (woorden[i][0] as Vector2).distance_to(punt) < (woorden[nr][0] as Vector2).distance_to(punt): nr = i
	if Hoofd.rust: return
	_weg = nr
	_t = 0.0
	var boom := get_tree()
	while is_instance_valid(self) and is_inside_tree() and _weg == nr: await boom.process_frame

func verschijn(s: float) -> void:
	if Hoofd.rust:
		tot = 999
		return
	tot = 0
	var t := create_tween()
	t.tween_method(func(q: float) -> void: tot = roundi(q), 0.0, woorden.size() + 3.0, s)
	t.tween_callback(func() -> void: tot = 999)
	var boom := get_tree()
	while is_instance_valid(self) and is_inside_tree() and tot < 999: await boom.process_frame

func _process(delta: float) -> void:
	if _weg < 0: return
	_t += delta / VAL
	if _t >= 2.0: _weg = -1
	queue_redraw()

func _draw() -> void:
	for nr in mini(tot, woorden.size()):
		var q: Array = woorden[nr]
		var op: bool = licht == ("met" if q[1] else "zonder") or tot < 999 and nr > tot - 4
		var k: Color = LICHT if op else KRIJT[q[2]] if licht == "" else KRIJT[2].darkened(0.25)
		var hoek := ((q[0] as Vector2) - _om.size / 2.0 - _om.position).round()
		for i in _romp.size():
			var s := Rect2(_romp[i])
			var p := hoek + s.position
			if nr == _weg:
				if _t < 1.0:                                     # elk streepje valt een beetje later
					var val := clampf(_t * 1.8 - fposmod(i * 0.618, 1.0) * 0.8, 0.0, 1.0)
					if val >= 1.0: continue
					p.y += roundf(val * val * 26.0)
				elif s.position.x < lerpf(_om.end.x, _om.position.x, _t - 1.0): continue      # van rechts naar links
			draw_rect(Rect2(p, s.size), k)
		if q[1] and not (nr == _weg and _t < 1.95): draw_rect(Rect2((hoek + _stip - Vector2(1, 1)).round(), Vector2(2, 2)), Color("#FFF6C8") if op else k)
