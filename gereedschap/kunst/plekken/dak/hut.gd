# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De hut van Rana: een gestreept laken over de waslijn, recht van voren. Twee losse dingen, en daartussen is plaats voor wie erin zit:
##   Hut.binnen()                 de twee palen met de lijn, en het donker achterin
##   Hut.laken({"stand": "los", "beeld": 0})     het laken aan de voorkant: los (0 tot 3, het waait), vast (open, met knijpers), dicht (0 en 1: het ademt)
## Voetpunt van allebei: midden onder, tussen de palen. Het laken is een lap van u = 0 (links) tot 1 (rechts) en t = 0 (de lijn) tot 1 (de zoom).
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Doek := preload("res://beeld1/doek.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const R := preload("res://plekken/dak/rijen.gd")

const B := 108
const H := 88
const VOET := Vector2i(54, 82)
const HALF := 37.0                     ## zo ver staan de palen uit het midden
const LIJN := 62.0                     ## zo hoog hangt de lijn aan de palen
const KNIJPERS: Array = [Palet.ROOD, Palet.GEEL, Palet.MINT, Palet.BLAUW, Palet.ROZE]

## Hoe hoog de lijn hangt bij x (vanaf het voetpunt): tussen de palen zakt hij door.
static func lijn(x: float) -> float: return LIJN - 5.0 * (1.0 - pow(clampf(x / HALF, -1.0, 1.0), 2.0))

static func _klaar(d: Doek, licht := 0.0) -> Art.Plaat:
	return Art.Plaat.new(Spullen._omlijn(d.klaar(func(_x: int, _y: int) -> float: return licht)), -VOET.x - 1, -VOET.y - 1)

# ------------------------------------------------------------------ de palen, en het donker achterin

static func binnen(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	for y in H:
		for x in B:
			var q := Vector2(x + 0.5 - VOET.x, VOET.y - y - 0.5)
			if absf(q.x) > HALF - 1.0 or q.y < 0.0 or q.y > lijn(q.x) - 1.0: continue
			var diep := 5.6 - 1.3 * (1.0 - absf(q.x) / HALF) - 1.2 * (1.0 - q.y / LIJN)      # een deken aan de achterkant; het licht schijnt er een beetje doorheen
			var plooi := sin(q.x * 0.50 + sin(q.y * 0.06) * 1.4) * 0.45
			d.zet(x, y, R.DEKEN, Doek.trap(diep + plooi, x, y))
	for y in range(VOET.y - 6, VOET.y):                      # een matje op de vloer
		for x in range(VOET.x - 34, VOET.x + 35): d.zet(x, y, R.HOUT, 5 if (x + y) % 6 < 3 else 6)
	for kant: float in [-1.0, 1.0]:
		var hart := VOET.x + int(kant * HALF)
		for y in range(VOET.y - int(LIJN) - 5, VOET.y + 1):
			for k in 4: d.zet(hart - 2 + k, y, R.HOUT, [5, 4, 3, 2][k] + (1 if Ruis.punt(k, y / 6, 3) < 0.2 else 0))
	for x in B:                                              # de lijn, ook voorbij de palen
		var q := x + 0.5 - VOET.x
		if absf(q) > HALF: continue
		d.zet(x, VOET.y - roundi(lijn(q)) - 1, R.LAKEN, 5)
	return _klaar(d)

# ------------------------------------------------------------------ het laken

## Een streep over de lap: breed blauw, smal blauw, en room ertussen.
static func _rij(u: float) -> Array:
	var f := fposmod(u * 6.0, 1.0)
	return R.STREEP if f < 0.34 or f > 0.50 and f < 0.58 else R.LAKEN

static func laken(p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	var k: int = p.get("beeld", 0)
	match str(p.get("stand", "vast")):
		"los": _los(d, k)
		"dicht": _dicht(d, k)
		_: _vast(d)
	return _klaar(d)

static func _knijper(d: Doek, x: float, nr: int, zakt := 0.0) -> void:
	var px := VOET.x + roundi(x)
	var py := VOET.y - roundi(lijn(x) - zakt) - 4
	var rij: Array = KNIJPERS[nr % KNIJPERS.size()]
	for j in 8: for i in 3: d.kleur(px - 1 + i, py + j, rij[[1, 2, 3][2 - i]] if j != 3 else Palet.HOUT[5])

## Vast: in het midden open, met de twee helften opzij geslagen als een gordijn.
static func _vast(d: Doek) -> void:
	for y in H:
		for x in B:
			var q := Vector2(x + 0.5 - VOET.x, VOET.y - y - 0.5)
			var top := lijn(q.x)
			if q.y > top + 0.5 or q.y < 0.0: continue
			var t := 1.0 - q.y / top
			# de opening: smal onder de lijn, wijd bij de grond
			var links := lerpf(8.0, -17.0, _s(clampf((t - 0.08) / 0.5, 0.0, 1.0))) - 2.0 * maxf(0.0, t - 0.8) * 5.0
			var rechts := lerpf(13.0, 32.0, _s(clampf((t - 0.08) / 0.5, 0.0, 1.0))) - 4.0 * maxf(0.0, t - 0.72)
			if t > 0.08 and q.x > links and q.x < rechts: continue
			var kant := -1.0 if q.x <= links or t <= 0.08 and q.x < 10.0 else 1.0
			var buiten := kant * (HALF + 1.0 + 3.0 * t)
			if absf(q.x) > absf(buiten): continue
			var rand := links if kant < 0.0 else rechts
			var u := (q.x - buiten) / (rand - buiten) if absf(rand - buiten) > 0.1 else 0.0      # 0 bij de paal, 1 bij de opening
			var plooi := sin(u * 13.0 + 0.6) * (0.35 + 1.05 * t)
			var toon := 1.7 + plooi * 0.9 - 0.7 * kant * (1.0 if kant > 0.0 else 0.6) + 1.2 * maxf(0.0, 1.0 - t * 7.0)
			if u > 0.93: toon -= 1.6                              # de zoom langs de opening vangt licht
			var omslag := u > 0.80 and t > 0.12
			d.zet(x, y, R.STREEP if omslag and u < 0.88 else _rij(u * 0.5 + (0.0 if kant < 0.0 else 0.5)) if not omslag else R.LAKEN, clampi(Doek.trap(maxf(0.0, toon), x, y), 0, 6))
	for i in 5: _knijper(d, -30.0 + i * 15.0, i)

static func _s(t: float) -> float: return t * t * (3.0 - 2.0 * t)

## Dicht: een lap van paal tot paal, met de naad in het midden. beeld 1: iemand ademt erachter.
static func _dicht(d: Doek, k: int) -> void:
	for y in H:
		for x in B:
			var q := Vector2(x + 0.5 - VOET.x, VOET.y - y - 0.5)
			var top := lijn(q.x)
			if q.y > top + 0.5 or q.y < 0.0: continue
			var t := 1.0 - q.y / top
			if absf(q.x) > HALF + 1.0 + 2.0 * t: continue
			var bol := k * 2.0 * exp(-Vector2((q.x - 8.0) / 17.0, (q.y - 18.0) / 15.0).length_squared())
			var u := (q.x + bol * signf(q.x - 8.0) * 0.8 + HALF) / (HALF * 2.0)
			if q.y < 1.4 + sin(u * 21.0) * 1.2: continue
			var plooi := sin(u * 24.0 + sin(t * 3.0) * 0.8) * (0.25 + 0.75 * t)
			var toon := 1.9 + plooi - bol * 0.45 - (u - 0.5) * 1.4 + 1.2 * maxf(0.0, 1.0 - t * 7.0)
			var naad := absf(q.x - 8.0 - sin(t * 5.0) * 1.2)
			if naad < 1.0 and t > 0.08: toon += 2.0
			elif naad < 2.6 and q.x > 8.0: toon -= 0.8
			d.zet(x, y, _rij(u), clampi(Doek.trap(maxf(0.0, toon), x, y), 0, 6))
	for i in 5: _knijper(d, -30.0 + i * 15.0, i)

## Los: rechts is het van de lijn gegleden, en de wind tilt het op.
static func _los(d: Doek, k: int) -> void:
	var fase := k * TAU / 4.0
	for y in H:
		for x in B:
			var q := Vector2(x + 0.5 - VOET.x, VOET.y - y - 0.5)
			var beste := -1.0
			# waar op de lap ligt deze pixel? Zoek van boven naar beneden: de wind schuift elke rij een stukje op
			var t := clampf(1.0 - q.y / LIJN, 0.0, 1.0)
			var wind := -9.0 * pow(t, 1.4) + sin(fase + t * 3.4) * 5.0 * t
			var u := (q.x - wind + HALF) / (HALF * 2.0)
			if u < 0.0 or u > 1.0: continue
			var glij := maxf(0.0, u - 0.58) * (46.0 + sin(fase) * 5.0)                       # rechts hangt hij lager
			var top := lijn((u * 2.0 - 1.0) * HALF) - glij
			var zoom := 3.0 + sin(fase + u * 5.0) * 2.6 + maxf(0.0, u - 0.45) * (15.0 + cos(fase) * 6.0)
			if q.y > top + 0.5 or q.y < zoom: continue
			beste = u
			var plooi := sin(u * 15.0 - fase * 0.6 + t * 2.2) * (0.3 + 0.9 * t) + sin(t * 7.0 - fase) * 0.45 * u
			var toon := 1.8 + plooi - (beste - 0.5) * 1.6 + 1.2 * maxf(0.0, 1.0 - t * 7.0)
			if q.y < zoom + 1.6 or q.y > top - 0.8 and u > 0.58: toon -= 1.2                    # de zoom
			d.zet(x, y, _rij(u), clampi(Doek.trap(maxf(0.0, toon), x, y), 0, 6))
	_knijper(d, -30.0, 0)
	_knijper(d, 4.0, 2)
