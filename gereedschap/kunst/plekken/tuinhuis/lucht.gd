# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lucht en de zee achter het tuinhuis, vanaf de heuvel gezien, in twee lichten: midden op de dag, en 's nachts. De bovenste helft is leeg: daar schrijft het kind in de lucht, dus alleen
## stille kleuren en kleine sterren. Een grote stip zou op een lichtje lijken, en een wolk op een letter.
##   Lucht.kleur(x, y, nacht) -> Color      van rij 0 tot waar de stad begint; en onder nul, voor de lucht boven het beeld (een lange telefoon)
##   Lucht.sterren() -> Array               [x, y, kleur, dekking] van elke ster, voor over de nacht heen
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")

const EINDER := 142                    ## de rij waar de zee ophoudt
const ZON := Vector2(206, EINDER - 10)         ## hier schijnt 's middags het licht vandaan, en 's nachts is hier nog een restje dag
const DAG: Array = [Color("#8AC4EE"), Color("#97CCF1"), Color("#A5D4F4"), Color("#B4DCF6"), Color("#C4E4F7"), Color("#D4EBF6"), Color("#E3F1F2"), Color("#F0F4EA")]
const NACHT: Array = [Color("#12173F"), Color("#161C49"), Color("#1B2354"), Color("#222C60"), Color("#2B386C"), Color("#364678"), Color("#435584"), Color("#54658F"), Color("#6A7499"), Color("#85829F")]
## Boven rij 0 wordt het nog wat dieper; de eerste is die net erboven.
const DAG_BOVEN: Array = [Color("#7EBCEA"), Color("#73B4E6"), Color("#68ABE1"), Color("#5FA3DC")]
const NACHT_BOVEN: Array = [Color("#0F1338"), Color("#0C1031")]
const ZEE: Array = [Color("#E8F7F2"), Color("#BFE6EA"), Color("#9AD7E2"), Color("#7CC7DA"), Color("#63B5CF"), Color("#50A2C2"), Color("#4491B5")]
const ZEE_NACHT: Array = [Color("#8C8CAA"), Color("#5F6C98"), Color("#485A8A"), Color("#394A7B"), Color("#2E3D6D"), Color("#26335F"), Color("#202B53")]
const VER: Array = [Color("#BBD6E4"), Color("#3B4876")]       ## een landtong in de nevel

static func kleur(x: int, y: int, nacht: bool) -> Color:
	if y >= EINDER: return _zee(x, y, nacht)
	if y >= EINDER - _landtong(x): return VER[int(nacht)]
	return _nacht(x, y) if nacht else _dag(x, y)

static func _landtong(x: int) -> int:
	if x > 92: return 0
	return roundi(5.4 * pow(1.0 - x / 93.0, 0.7) + 1.3 * sin(x * 0.15) * (1.0 - x / 93.0))

static func _dag(x: int, y: int) -> Color:
	if y < 0: return _hoger(y / 34.0, x, y, DAG[0], DAG_BOVEN)
	return DAG[clampi(Doek.trap(pow(float(y) / EINDER, 1.12) * 7.6, x, y), 0, DAG.size() - 1)]

## Diep blauw, met een baan van heel ver sterrenlicht, en aan de einder nog een restje van de dag.
static func _nacht(x: int, y: int) -> Color:
	if y < 0: return _hoger(y / 48.0, x, y, NACHT[0], NACHT_BOVEN)
	var t := pow(float(y) / EINDER, 1.5) * 6.6
	t += 1.25 * _baan(x, y)
	t += 2.7 * _val(Vector2((x - ZON.x) / 150.0, (y - EINDER - 4.0) / 30.0).length())
	return NACHT[clampi(Doek.trap(t, x, y), 0, NACHT.size() - 1)]

## Boven het beeld: `t` telt van 0 omlaag, en elke tree is een tint dieper.
static func _hoger(t: float, x: int, y: int, onder: Color, rij: Array) -> Color:
	var i := -Doek.trap(t, x, y) - 1
	return onder if i < 1 else rij[mini(i, rij.size()) - 1]

## De melkweg: van linksonder naar rechtsboven. 0 = ernaast, 1 = middenin.
static func _baan(x: int, y: int) -> float:
	var q := Vector2(x, y) - Vector2(0, 112)
	var af := absf(q.dot(Vector2(0.40, 0.917))) / 32.0
	if af >= 1.0: return 0.0
	return _val(af) * (0.35 + 0.9 * Ruis.vlek(x + y * 0.4, y * 1.6, 17.0, 4)) * (0.55 + 0.7 * Ruis.vlek(x, y, 6.0, 9))

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func sterren() -> Array:
	var uit: Array = []
	for i in 340:
		var x := Ruis.heel(i, 1, 23) % 270
		var y := int(pow(Ruis.punt(i, 2, 23), 1.15) * (EINDER - 18))
		var in_baan := _baan(x, y)
		if Ruis.punt(i, 3, 23) > 0.20 + 0.75 * in_baan: continue
		uit.append([x, y, Color("#FFF3D8") if i % 3 else Color("#CBD8FF"), [0.80, 0.42, 0.28, 0.42, 0.24][i % 5] * (1.0 if in_baan < 0.2 else 0.8)])
	return uit

## En die daarboven, op een doek van `hoog` rijen. Net zo dun gezaaid, en alleen kleine.
static func sterren_boven(hoog: int) -> Array:
	var uit: Array = []
	for i in 74: uit.append([Ruis.heel(i, 5, 23) % 270, Ruis.heel(i, 6, 23) % hoog, Color("#FFF3D8") if i % 3 else Color("#CBD8FF"), [0.80, 0.42, 0.28, 0.42, 0.24][i % 5]])
	return uit

static func _zee(x: int, y: int, nacht: bool) -> Color:
	var diep := y - EINDER
	var rij: Array = ZEE_NACHT if nacht else ZEE
	if diep == 0: return rij[1]
	var t := 1.4 + sqrt(diep) * 0.86 + (Ruis.vlek(x * 0.55, y * 4.0, 20.0, 3) - 0.5) * 1.6
	var streep := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 9) / (3.0 + diep / 9.0)), y, 8)
	t -= 0.9 * _val(absf(x - ZON.x) / 110.0)
	if streep > (0.95 if nacht else 0.90): t -= 1.0
	return rij[clampi(int(t), 1, rij.size() - 1)]

# ------------------------------------------------------------------ wat er beweegt

## De sterren die 's nachts twinkelen: [x, y]. Elk is een eigen klein ding dat af en toe even weg is; samen op een plaat zouden ze de hele lucht beslaan, en dat merkt een trage telefoon.
static func twinkelaars() -> Array:
	var uit: Array = []
	for i in 34:
		var q := Vector2i(6 + Ruis.heel(i, 40, 9) % 258, 4 + int(pow(Ruis.punt(i, 50, 9), 1.2) * 104))
		if uit.all(func(a: Array) -> bool: return absi(a[0] - q.x) + absi(a[1] - q.y) > 11): uit.append([q.x, q.y])
	return uit.slice(0, 16)

## Zo'n ster. Voetpunt: de ster zelf.
static func ster(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color("#FFF8E4"))
	return Art.Plaat.new(img, 0, 0)

## Glinsteringen op zee, vier beeldjes. Voetpunt: de hoek linksboven van de zee.
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 26, false, Image.FORMAT_RGBA8)
	for y in range(1, 26):
		for x in 270:
			var breed := 3.0 + y / 7.0
			var s := floori((x + 0.5 + Ruis.heel(y, 7, 3) % 11) / breed)
			var kans := 0.035 + 0.12 * _val(absf(x + 0.5 - ZON.x) / (12.0 + y * 1.2))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) <= kans: img.set_pixel(x, y, Color(Color("#FFFBEA"), 0.85 if y < 12 else 0.6))
	return Art.Plaat.new(img, 0, 0)
