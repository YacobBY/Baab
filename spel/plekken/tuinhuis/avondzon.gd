# SPDX-License-Identifier: GPL-3.0-or-later
class_name Avondzon
extends Node2D
## Laat in de middag, zonder een eigen plaat: een warme tint over de plek van overdag, en een zon die naar zee zakt (docs/VERHAAL-2.md, hoofdstukje 4).
##   Avondzon.zet(r.wereld, 0.4)               in de functie van een plek, elke keer. 0 = dag, 0.4 = laat in de middag, 1 = de zon raakt de zee
##   await Avondzon.zakt(r.wereld, 5.0)        van hoe het nu is tot de zon de zee raakt, in zoveel tellen
## Staat er `zon` in <plek>.json, [x, y van hoog, y op zee], dan zie je hem ook, met zijn licht op de lucht en op het water, vanaf `einder`. Anders (in de tuin) is het alleen de tint.

const NAAM := "avondzon"
const KNIK := 0.4
const TINT: Array[Color] = [Color(1.0, 1.0, 1.0), Color(1.0, 0.94, 0.85), Color(1.0, 0.82, 0.70)]      ## bij 0, KNIK en 1
const BOVEN: Array[Color] = [Color(0.56, 0.72, 0.95, 0.0), Color(0.70, 0.80, 0.94, 0.42), Color(0.68, 0.56, 0.74, 0.88)]      ## de lucht bovenin ...
const MIDDEN: Array[Color] = [Color(1.0, 0.92, 0.80, 0.0), Color(1.0, 0.91, 0.76, 0.52), Color(1.0, 0.72, 0.62, 0.92)]
const LAAG: Array[Color] = [Color(1.0, 0.90, 0.68, 0.0), Color(1.0, 0.88, 0.62, 0.72), Color(1.0, 0.80, 0.46, 0.96)]          ## ... en vlak boven zee
const VER: Array[Color] = [Color(1.0, 0.9, 0.7, 0.0), Color(1.0, 0.90, 0.70, 0.40), Color(1.0, 0.76, 0.52, 0.78)]           ## het water, ver weg: daar spiegelt de lucht erin ...
const DICHTBIJ: Array[Color] = [Color(0.6, 0.5, 0.7, 0.0), Color(0.60, 0.66, 0.80, 0.16), Color(0.52, 0.38, 0.66, 0.52)]      ## ... en vlakbij
const ZON: Array[Color] = [Color(1.0, 1.0, 0.92), Color(1.0, 0.99, 0.88), Color(1.0, 0.93, 0.64)]
const BAAN := Color(1.0, 0.95, 0.76)   ## zijn licht op het water
const STRAAL := 9.4                    ## van de zon, in kunstpixels; met een heel getal krijgt hij puntjes
const STAP := 4                        ## zoveel rijen hebben samen een tint: dan blijft het pixelwerk
const EINDER := 142.0
const ZEE := 34                        ## zoveel rijen zee zijn er te zien

var hoe := 0.0:
	set(w):
		hoe = w
		if get_parent() is Node2D: (get_parent() as Node2D).modulate = _bij(TINT, w)
		queue_redraw()
var _zon: Array = []
var _einder := EINDER

static func _bij(rij: Array[Color], t: float) -> Color: return rij[0].lerp(rij[1], t / KNIK) if t <= KNIK else rij[1].lerp(rij[2], (t - KNIK) / (1.0 - KNIK))

static func _hier(wereld: Scherm) -> Avondzon: return wereld.toneel().get_node_or_null(NAAM) if wereld != null and is_instance_valid(wereld) else null

static func zet(wereld: Scherm, t: float) -> Avondzon:
	if wereld == null or not is_instance_valid(wereld): return null
	var z := _hier(wereld)
	if z == null:
		z = Avondzon.new()
		z.name = NAAM
		var punten := Platen.punten(str(wereld.plek.get("id", "")))
		z._zon = punten.get("zon", [])
		z._einder = float(punten.get("einder", EINDER))
		var toneel: Node2D = wereld.toneel()
		toneel.add_child(z)
		var op := 0                                          # op de lucht, en achter alles wat ervoor staat
		for n: String in ["_achter", "_boven"]: if wereld.get(n) is Node: op = maxi(op, (wereld.get(n) as Node).get_index() + 1)
		toneel.move_child(z, op)
	z.hoe = clampf(t, 0.0, 1.0)
	return z

static func zakt(wereld: Scherm, s := 5.0) -> void:
	var z := _hier(wereld)
	if z == null: z = zet(wereld, 0.0)
	if z == null: return
	if Hoofd.rust or s <= 0.0 or not z.is_inside_tree():
		z.hoe = 1.0
		return
	var boom := z.get_tree()
	var t := z.create_tween()
	t.tween_property(z, "hoe", 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	while is_instance_valid(z) and z.is_inside_tree() and t.is_running(): await boom.process_frame      # gaat het kind intussen weg, dan wacht hier niemand meer op de zon

func _draw() -> void:
	if _zon.is_empty() or hoe <= 0.0: return
	var m := Vector2(_zon[0], roundf(lerpf(_zon[1], _zon[2], hoe)))
	var top := _bij(BOVEN, hoe)
	var midden := _bij(MIDDEN, hoe)
	var laag := _bij(LAAG, hoe)
	for y in range(-120, int(_einder), STAP):                # de lucht, ook die boven het beeld op een lange telefoon
		var t := clampf(y / _einder, 0.0, 1.0)
		var k := top.lerp(midden, t / 0.62) if t < 0.62 else midden.lerp(laag, (t - 0.62) / 0.38)
		draw_rect(Rect2(0.0, y, 540.0, minf(STAP, _einder - y)), k)
	for r: Array in [[STRAAL * 4.4, 0.10], [STRAAL * 2.9, 0.14], [STRAAL * 1.8, 0.24]]: _schijf(m, r[0], Color(1.0, 0.95, 0.72, r[1] * minf(1.0, hoe * 2.5)))
	var tint := _bij(TINT, hoe)                              # die ligt over de hele plek; de zon zelf blijft zo licht als hij is
	_schijf(m, STRAAL, _bij(ZON, hoe) / tint)
	var ver := _bij(VER, hoe)
	var dichtbij := _bij(DICHTBIJ, hoe)
	for y in range(0, ZEE, 2): draw_rect(Rect2(0.0, _einder + y, 540.0, 2.0), ver.lerp(dichtbij, pow(y / float(ZEE), 0.7)))
	var baan := BAAN / tint
	for y in range(1, ZEE, 2):                                # zijn baan op het water: streepjes, naar je toe steeds breder
		var half := 5.0 + y * 0.55
		for i in 4:
			var h := sin(y * 12.9 + i * 78.2) * 43758.5
			var x := m.x + (h - floorf(h) - 0.5) * 2.0 * half
			var lang := 3.0 + floorf(absf(sin(y * 3.1 + i)) * (3.0 + y * 0.2))
			draw_rect(Rect2(roundf(x - lang * 0.5), _einder + y, lang, 1.0), Color(baan, (0.85 - y * 0.012) * minf(1.0, hoe * 1.6)))

## Een schijf in kunstpixels, tot aan de zee.
func _schijf(m: Vector2, straal: float, k: Color) -> void:
	for i in range(-ceili(straal), ceili(straal) + 1):
		if absf(i) > straal or m.y + i >= _einder: continue
		var half := roundf(sqrt(straal * straal - i * i))
		draw_rect(Rect2(m.x - half, m.y + i, half * 2.0 + 1.0, 1.0), k)
