# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lucht en de zee boven het dak, in twee lichten: laat in de middag, met de zon vlak boven zee, en 's nachts. De bovenste helft is leeg: daar schrijft het kind,
## dus daar alleen stille kleuren en kleine sterren. Een grote stip zou op een lichtje lijken.
##   Lucht.kleur(x, y, nacht) -> Color      van rij 0 tot waar de stad begint; en onder nul, voor de lucht boven het beeld
##   Lucht.sterren() -> Array               [x, y, kleur, dekking] van elke ster, voor over de nacht heen
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")

const EINDER := 190                    ## de rij waar de zee ophoudt
const ZON := Vector2(187, EINDER - 18)         ## laag, tussen de zee en de heuvel; het licht komt van rechts
const DAG: Array = [Color("#7DAEDF"), Color("#8DB9E3"), Color("#A1C5E6"), Color("#B8CFE6"), Color("#CFD6E3"), Color("#E3D9DC"), Color("#F1DACF"), Color("#FADABD"), Color("#FFDCA9"), Color("#FFE29B"), Color("#FFECB0"), Color("#FFF6D0")]
const NACHT: Array = [Color("#12173F"), Color("#161C49"), Color("#1B2354"), Color("#222C60"), Color("#2B386C"), Color("#364678"), Color("#435584"), Color("#54658F"), Color("#6A7499"), Color("#85829F"), Color("#A491A3")]
## Boven rij 0 wordt het nog wat dieper; de eerste is die net erboven.
const DAG_BOVEN: Array = [Color("#70A3DA"), Color("#6498D4"), Color("#588DCD"), Color("#4E83C6")]
const NACHT_BOVEN: Array = [Color("#0F1338"), Color("#0C1031")]
const ZEE: Array = [Color("#FFF3C6"), Color("#FBE2AE"), Color("#E3DDBE"), Color("#B9D8CC"), Color("#8FCBCF"), Color("#6DB8C7"), Color("#559FB9")]
const ZEE_NACHT: Array = [Color("#8C8CAA"), Color("#5F6C98"), Color("#485A8A"), Color("#394A7B"), Color("#2E3D6D"), Color("#26335F"), Color("#202B53")]
const WOLK: Array = [Color("#FFF7E4"), Color("#FFE6CB"), Color("#F8CDBB"), Color("#E6B4B7")]
const WOLK_NACHT: Array = [Color("#4E5F8B"), Color("#43537F"), Color("#394873"), Color("#313F69")]
const WOLKEN: Array = [[92, 163, 46, 9, 3], [60, 152, 24, 6, 8], [140, 154, 21, 5, 5], [246, 148, 40, 8, 6], [16, 139, 22, 5, 11]]      ## midden, onderkant, half zo breed, hoog, zaad: laag, en opzij
const VER := [Color("#E7BFB6"), Color("#3B4876")]       ## een landtong in de nevel, achter de toren

static func kleur(x: int, y: int, nacht: bool) -> Color:
	if y < EINDER:
		if y >= EINDER - _landtong(x): return VER[int(nacht)]
		var w := _wolk(x, y)
		if w >= 0: return (WOLK_NACHT if nacht else WOLK)[w]
		return _nacht(x, y) if nacht else _dag(x, y)
	return _zee(x, y, nacht)

static func _landtong(x: int) -> int:
	if x > 74: return 0
	return roundi(6.4 * pow(1.0 - x / 75.0, 0.7) + 1.5 * sin(x * 0.17) * (1.0 - x / 75.0))

## In welke tint van een wolk ligt deze pixel (0 = in de zon, 3 = onderaan), of -1.
static func _wolk(x: int, y: int) -> int:
	for w: Array in WOLKEN:
		var u: float = (x + 0.5 - w[0]) / w[2]
		if absf(u) >= 1.0: continue
		var bult := 0.62 + 0.38 * sin(u * 7.0 + w[4]) * cos(u * 3.1 + w[4] * 2.0)
		var hoog: float = w[3] * pow(1.0 - u * u, 0.7) * bult
		var v: float = (w[1] - y) / maxf(hoog, 0.01)
		if v < 0.0 or v > 1.0 or hoog < 0.8: continue
		var i := 0 if v > 0.60 else 1 if v > 0.30 else 2
		return 3 if y == w[1] and absf(u) < 0.45 and posmod(x + int(w[4]), 7) > 1 else maxi(i, 1) if absf(u) > 0.82 else i
	return -1

static func _dag(x: int, y: int) -> Color:
	var af := (Vector2(x + 0.5, y + 0.5) - ZON).length()
	if af < 9.4: return Color("#FFFDF2")
	if y < 0: return _hoger(y / 34.0 + (x - 135) / 270.0 * 1.3, x, y, DAG[0], DAG_BOVEN)
	var t := pow(float(y) / EINDER, 1.18) * 9.2 + (x - 135) / 270.0 * 1.3      # rechts, waar de zon staat, is het eerder goud
	t += 1.9 * _val(af / 62.0)
	if af < 13.0: t = maxf(t, 11.0)
	elif af < 19.0: t = maxf(t, 10.0)
	return DAG[clampi(Doek.trap(t, x, y), 0, DAG.size() - 1)]

## Diep blauw, met een baan van heel ver sterrenlicht, en aan de einder nog een restje van de dag.
static func _nacht(x: int, y: int) -> Color:
	if y < 0: return _hoger(y / 48.0, x, y, NACHT[0], NACHT_BOVEN)
	var t := pow(float(y) / EINDER, 1.5) * 7.4
	t += 1.25 * _baan(x, y)
	t += 2.9 * _val(Vector2((x - 178.0) / 150.0, (y - EINDER - 4.0) / 34.0).length())
	return NACHT[clampi(Doek.trap(t, x, y), 0, NACHT.size() - 1)]

## Boven het beeld: `t` telt van 0 omlaag, en elke tree is een tint dieper.
static func _hoger(t: float, x: int, y: int, onder: Color, rij: Array) -> Color:
	var i := -Doek.trap(t, x, y) - 1
	return onder if i < 1 else rij[mini(i, rij.size()) - 1]

## De melkweg: van linksonder naar rechtsboven. 0 = ernaast, 1 = middenin.
static func _baan(x: int, y: int) -> float:
	var q := Vector2(x, y) - Vector2(0, 138)
	var af := absf(q.dot(Vector2(0.40, 0.917))) / 34.0
	if af >= 1.0: return 0.0
	return _val(af) * (0.35 + 0.9 * Ruis.vlek(x + y * 0.4, y * 1.6, 17.0, 4)) * (0.55 + 0.7 * Ruis.vlek(x, y, 6.0, 9))

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func sterren() -> Array:
	var uit: Array = []
	for i in 420:
		var x := Ruis.heel(i, 1, 21) % 270
		var y := int(pow(Ruis.punt(i, 2, 21), 1.15) * (EINDER - 22))
		var in_baan := _baan(x, y)
		if Ruis.punt(i, 3, 21) > 0.20 + 0.75 * in_baan or _wolk(x, y) >= 0: continue
		uit.append([x, y, Color("#FFF3D8") if i % 3 else Color("#CBD8FF"), [0.80, 0.42, 0.28, 0.42, 0.24][i % 5] * (1.0 if in_baan < 0.2 else 0.8)])
	for q: Array in [[9, 9], [252, 14], [231, 58], [18, 74], [262, 104], [44, 22], [206, 8]]:      # een paar grotere, en alleen aan de kant
		uit.append([q[0], q[1], Color("#FFF8E4"), 0.95])
		for r: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: uit.append([q[0] + r.x, q[1] + r.y, Color("#C9D3F5"), 0.38])
	return uit

## En die daarboven, op een doek van `hoog` rijen. Net zo dun gezaaid, en alleen kleine.
static func sterren_boven(hoog: int) -> Array:
	var uit: Array = []
	for i in 74: uit.append([Ruis.heel(i, 5, 21) % 270, Ruis.heel(i, 6, 21) % hoog, Color("#FFF3D8") if i % 3 else Color("#CBD8FF"), [0.80, 0.42, 0.28, 0.42, 0.24][i % 5]])
	return uit

static func _zee(x: int, y: int, nacht: bool) -> Color:
	var diep := y - EINDER
	var rij: Array = ZEE_NACHT if nacht else ZEE
	if diep == 0: return rij[0] if not nacht else rij[1]
	var t := 1.6 + sqrt(diep) * 0.86 + (Ruis.vlek(x * 0.55, y * 4.0, 20.0, 3) - 0.5) * 1.8
	var streep := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 9) / (3.0 + diep / 9.0)), y, 8)
	if not nacht:
		t -= 1.2 * _val(absf(x - ZON.x) / 90.0)
		var baan := absf(x + 0.5 - ZON.x) / (5.0 + diep * 0.30)               # de zon glinstert in een baan die naar je toe breder wordt
		if baan < 1.0 and streep < 0.80 - baan * 0.5: return rij[0]
		if baan < 2.0 and streep < 0.24: return rij[1]
	else: t -= 0.9 * _val(absf(x - 178.0) / 110.0)
	if streep > 0.95: t -= 1.0
	return rij[clampi(int(t), 1, rij.size() - 1)]

# ------------------------------------------------------------------ wat er beweegt

## De sterren die 's nachts twinkelen: [x, y, groot]. Elk is een eigen klein ding dat af en toe even weg is; in de lucht zelf staat hij ook, maar dof. Samen op een plaat
## zouden ze de hele lucht beslaan, en dat merkt een trage telefoon.
static func twinkelaars() -> Array:
	var uit: Array = []
	for i in 34:
		var q := Vector2i(6 + Ruis.heel(i, 40, 5) % 258, 4 + int(pow(Ruis.punt(i, 50, 5), 1.3) * 128))
		if _wolk(q.x, q.y) < 0 and uit.all(func(a: Array) -> bool: return absi(a[0] - q.x) + absi(a[1] - q.y) > 9): uit.append([q.x, q.y, i % 4 == 0 and (q.x < 40 or q.x > 226)])
	return uit.slice(0, 20)

## Zo'n ster. groot: met een kruisje, en die staan alleen aan de kant. Voetpunt: de ster zelf.
static func ster(p := {}) -> Art.Plaat:
	var img := Image.create_empty(3, 3, false, Image.FORMAT_RGBA8)
	if p.get("groot", false): for r: Vector2i in [Vector2i(0, 1), Vector2i(2, 1), Vector2i(1, 0), Vector2i(1, 2)]: img.set_pixelv(r, Color("#AEBBE8"))
	img.set_pixel(1, 1, Color("#FFF8E4"))
	return Art.Plaat.new(img, -1, -1)

## Glinsteringen op zee, vier beeldjes. Voetpunt: de hoek linksboven van de zee.
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(206, 32, false, Image.FORMAT_RGBA8)
	for y in range(1, 32):
		for x in 206:
			var wx := x + 0.5
			var breed := 3.0 + y / 7.0
			var s := floori((wx + Ruis.heel(y, 7, 3) % 11) / breed)
			var kans := 0.045 + 0.16 * _val(absf(wx - ZON.x) / (10.0 + y * 0.7))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) > kans: continue
			img.set_pixel(x, y, Color(Color("#FFFBEA"), 0.85 if y < 14 else 0.6))
	return Art.Plaat.new(img, 0, 0)
