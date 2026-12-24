# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vloer van het dak, in perspectief: terracotta tegels, een rand van blauwe en witte tegeltjes, en een kleed. En het lage muurtje eromheen.
##   Vloer.teken(schaduw) -> Image      schaduw(x, y) -> float: 0 = in de zon, 1 = in de schaduw van iets; een lege Callable = geen zon ('s nachts)
##   Vloer.muurtje() -> Art.Plaat       los, want Nabil kijkt erachter vandaan
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/dak/rijen.gd")
const Lucht := preload("res://plekken/dak/lucht.gd")

const B := 270
const H := 360
const MUUR := 246                      ## bovenkant van het muurtje
const VLOER := 264                     ## hier begint de vloer
const MIDDEN := 135.0                  ## hier lopen alle voegen naartoe, op de rij van de einder
const DIEP := VLOER - Lucht.EINDER + 0.5
const KLEED := Rect2(-54.0, 0.775, 108.0, 0.275)      ## links, van welke diepte (1 = bij het muurtje), breed, en tot hoe diep naar je toe

## Waar een pixel op de vloer ligt: x opzij (in pixels bij het muurtje), y = 1 bij het muurtje en kleiner naar je toe.
static func plek(x: float, y: float) -> Vector2:
	var v := DIEP / (y - Lucht.EINDER)
	return Vector2((x - MIDDEN) * v, v)

## De tegel onder een pixel: (nummer in de rij, rij).
static func _tegel(x: int, y: int) -> Vector2i:
	var p := plek(x + 0.5, y + 0.5)
	return Vector2i(floori(p.x / 19.0 + 100.0), floori((1.0 - p.y) / 0.072))

static func teken(schaduw: Callable) -> Image:
	var d := Doek.new(B, H)
	var zon := schaduw.is_valid()
	for y in range(VLOER, H):
		for x in B:
			var ik := _tegel(x, y)
			var rechts := _tegel(x + 1, y)
			var onder := _tegel(x, y + 1)
			var toon: int = [0, 0, 1, 0, 0, 1, -1][Ruis.heel(ik.x, ik.y, 4) % 7]
			if onder.y != ik.y or rechts.x != ik.x: toon = 2
			elif y > VLOER and _tegel(x, y - 1).y != ik.y: toon -= 1
			d.zet(x, y, R.TEGEL, toon)
	_kleed(d)
	var img := d.klaar(func(x: int, y: int) -> float:
		if not zon: return 2.0 + 0.9 * (1.0 - clampf((y - VLOER) / 34.0, 0.0, 1.0))
		return 1.0 + 3.0 * clampf(schaduw.call(x, y), 0.0, 1.0))
	return img

## Het kleed: banen die van links naar rechts lopen, met franje aan de zijkanten.
static func _kleed(d: Doek) -> void:
	for y in range(VLOER, H):
		for x in B:
			var p := plek(x + 0.5, y + 0.5)
			var u := (p.x - KLEED.position.x) / KLEED.size.x
			var v := (KLEED.position.y - p.y) / KLEED.size.y
			if v < 0.0 or v > 1.0 or u < -0.03 or u > 1.03: continue
			if u < 0.0 or u > 1.0:
				if (y * 2) % 3 == 0: d.zet(x, y, R.LAKEN, 1)
				continue
			var baan := v * 9.0
			var rij: Array = R.KLEED
			var toon := 3
			if v < 0.05 or v > 0.95: rij = R.LAKEN; toon = 1
			elif absf(v - 0.5) < 0.16:
				rij = R.LAKEN
				toon = 1
				if absf(v - 0.5) < 0.10:
					var ruit := fposmod(u * 13.0, 1.0) - 0.5
					if absf(ruit) + absf(v - 0.5) * 5.0 < 0.48: rij = T.DAK; toon = 3
			elif absf(absf(v - 0.5) - 0.28) < 0.03: rij = T.DAK; toon = 2
			if (x + y) % 5 == 0: toon += 1
			d.zet(x, y, rij, toon)

# ------------------------------------------------------------------ het muurtje

static func muurtje(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, VLOER - MUUR + 1)
	for y in d.h:
		for x in B:
			if y < 4: d.zet(x, y, T.STEEN, -1 if y == 0 else 0 if y < 3 else 2 if posmod(x + 11, 27) > 0 else 4)
			else:
				var toon := 1 if Ruis.vlek(x, y * 2.0, 9.0, 6) < 0.32 else 0
				if y == 4: toon += 2
				elif y == 5: toon += 1
				if y > 12: toon += 1
				d.zet(x, y, T.MUUR, toon)
	for y in range(12, d.h):                                 # onderlangs een rij tegeltjes met een blauwe ruit
		for x in B:
			var k := posmod(x + 1, 7)
			var j := y - 13
			if j < 0: d.zet(x, y, T.STEEN, 3)
			elif absi(k - 3) + absi(j - 2) < 3: d.zet(x, y, R.STREEP, 3 if k > 3 else 4)
			else: d.zet(x, y, R.LAKEN, 2 if k == 6 else 1)
	return Art.Plaat.new(d.klaar(func(_x: int, _y: int) -> float: return 2.0), 0, 0)
