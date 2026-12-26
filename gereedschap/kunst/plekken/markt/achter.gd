# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat achter de kramen ligt, midden op de dag: de lucht, de zee tot aan de kade, een kust in de verte, rechts een huis aan het water, en de grond van de markt.
##   Achter.lucht(x, y) -> Color        van rij 0 tot de einder; onder nul voor de lucht boven het beeld
##   Achter.teken(schaduw) -> Image     270 bij 360, alles onder de lucht. schaduw(x, y) -> float: 0 = in de zon, 1 = in de schaduw van iets
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Groen := preload("res://beeld1/groen.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Maat := preload("res://plekken/markt/maten.gd")
const R := preload("res://plekken/markt/rijen.gd")
const T := preload("res://beeld1/rijen.gd")

const HEMEL: Array = [Color("#5C9FDC"), Color("#69AAE2"), Color("#78B5E7"), Color("#88C0EB"), Color("#99CBEF"), Color("#ABD6F2"), Color("#BEE0F3"), Color("#D1E9F2"), Color("#E3F0EC"), Color("#F2F4E4")]
const ZON := Vector2(203, 20)
const KUST: Array = [Color("#C9D6D6"), Color("#B3C7CC"), Color("#A3BBC4")]

## De zon staat hoog, dus de lucht is blauwer dan op de heuvel in de ochtend, en alleen bij de einder licht.
static func lucht(x: int, y: int) -> Color:
	var af := (Vector2(x + 0.5, y + 0.5) - ZON).length()
	if af < 8.4: return Color("#FFFEF4")
	var t := 3.4 + 5.9 * pow(maxf(0.0, y) / Maat.EINDER, 1.25) + minf(0.0, y) / 34.0
	if af < 12.0: t = maxf(t, 9.0)
	elif af < 40.0: t = maxf(t, lerpf(8.2, 3.4, (af - 12.0) / 28.0))
	return HEMEL[clampi(Doek.trap(t, x, y), 0, HEMEL.size() - 1)]

static func teken(schaduw: Callable) -> Image:
	var d := Vel.new(270, 360)
	_zee(d)
	_kust(d)
	_grond(d)
	_huis(d)
	_kade(d)
	return d.klaar(func(x: int, y: int) -> float: return (0.0 if y < Maat.KADE else schaduw.call(x, y) * 1.9))

# ------------------------------------------------------------------ het water

static func _zee(d: Vel) -> void:
	for y in range(Maat.EINDER, Maat.KADE + 4):
		var diep := y - Maat.EINDER
		for x in 270:
			var t := 1.0 + 4.0 * pow(diep / 86.0, 0.62) + (Ruis.vlek(x * 0.5, y * 3.4, 17.0, 3) - 0.5) * 1.3
			var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 11) / (3.0 + diep / 11.0)), y, 8)
			if diep == 0: t = 0.0
			elif golf > 0.945 - 0.02 * (1 if diep > 40 else 0): t -= 1.4 if diep < 40 else 1.0
			elif golf < 0.05: t += 0.8
			if y > Maat.KADE - 6: t += 1.0                     # onder de kade is het water donker
			d.zet(x, y, R.ZEE, clampi(int(t), 0, 7))
	# een paar golfjes, groter naarmate ze dichterbij zijn
	for q: Array in [[64, 118, 5], [92, 131, 6], [140, 124, 6], [206, 128, 7], [122, 146, 8], [190, 146, 8], [84, 150, 8], [214, 112, 5], [150, 98, 4], [60, 96, 4], [118, 90, 3], [186, 88, 3], [214, 96, 4]]:
		for i in q[2]:
			d.zet(q[0] + i, q[1] - (1 if i > 0 and i < q[2] - 1 else 0), R.ZEE, 0)

## Een landtong aan de overkant: heuvels in de nevel, met een paar witte huisjes.
static func _kust(d: Vel) -> void:
	for x in range(96, 226):
		var u := (x - 96) / 130.0
		var hoog := roundi(9.0 * pow(sin(u * PI * 0.86), 0.9) * (0.72 + 0.28 * sin(x * 0.09 + 1.0)) + 1.2 * sin(x * 0.41))
		for j in maxi(0, hoog): d.kleur(x, Maat.EINDER - 1 - j, KUST[0 if j >= hoog - 1 else 1 if j > hoog / 2 else 2])
	for q: Array in [[132, 3, 0], [138, 4, 1], [143, 3, 0], [150, 4, 0], [171, 4, 1], [177, 3, 0], [184, 3, 1]]:
		for j in q[1]: for i in 4: d.kleur(q[0] + i, Maat.EINDER - 1 - j, Color("#E9A78F") if j == q[1] - 1 else Color("#F6EEDF") if i < 3 else Color("#DDD6D6"))
		if q[2] == 1: d.kleur(q[0] + 1, Maat.EINDER - 2, Color("#7C93A8"))

# ------------------------------------------------------------------ de grond

## Platte stenen, in rijen die naar voren toe hoger en breder worden.
static func _grond(d: Vel) -> void:
	var y := Maat.KADE + 8
	var rij := 0
	while y < 360:
		var hoog := roundi(5.0 + (y - Maat.KADE) / 21.0)
		var breed := 13.0 + (y - Maat.KADE) / 7.5
		for j in hoog:
			if y + j >= 360: break
			for x in 270:
				var u := (x - 135.0) / breed + (0.5 if rij % 2 else 0.0)
				var k := floori(u)
				var f := (u - k) * breed
				var toon: int = [1, 2, 1, 1, 2, 1, 3, 1, 2][Ruis.heel(k, rij, 21) % 9]
				if j == hoog - 1 or f < 1.0: toon = 4
				elif j == 0 or f > breed - 1.6: toon -= 1
				elif Ruis.punt(x / 2, y + j, 6) < 0.03: toon += 1
				elif Ruis.punt(x, y + j, 7) > 0.985: toon -= 1
				d.zet(x, y + j, R.PLAVEI, maxi(0, toon))
		y += hoog
		rij += 1

## De rand van de kade: een rij lichte, dikke stenen langs het water, met twee ijzeren bolders waar een touw omheen kan.
static func _kade(d: Vel) -> void:
	for y in range(Maat.KADE, Maat.KADE + 9):
		var j := y - Maat.KADE
		for x in 270:
			var k := posmod(x + 9, 34)
			d.zet(x, y, T.STEEN, 5 if k == 0 else 0 if j < 2 or k == 33 else 1 if j < 6 else 3 if j == 6 else 5)
	for m: int in [134, 215]:
		d.ov(m, Maat.KADE + 7, 5.2, 2.2, R.IJZER, 5, {"lijn": false})
		d.blok(m - 2.5, Maat.KADE - 2, m + 2.5, Maat.KADE + 7, R.IJZER, 3, {"rond": 1.0})
		d.blok(m - 4.5, Maat.KADE - 5, m + 4.5, Maat.KADE - 1, R.IJZER, 2, {"rond": 1.6})

# ------------------------------------------------------------------ het huis

## Rechts achteraan staat een smal huis aan het water, roze gepleisterd, met een pannendak. Zijn twee luiken zijn een los ding (huisluiken in kraam.gd): die gaan open als het dag is.
static func _huis(d: Vel) -> void:
	var h := Maat.HUIS
	for y in range(h.position.y + 12, Maat.KADE + 3):
		for x in range(h.position.x, h.end.x):
			var toon := 1 if Ruis.vlek(x * 1.2, y * 0.9, 12.0, 5) < 0.66 else 2
			if x < h.position.x + 2: toon += 2
			elif x > h.end.x - 3: toon -= 1
			if y < h.position.y + 17: toon += 2                 # onder de rand van het dak
			if Ruis.punt(x / 3, y, 9) < 0.02: toon += 1
			d.zet(x, y, KLEUR, toon)
	# een strook tegels onderaan
	for y in range(Maat.KADE - 14, Maat.KADE + 3): for x in range(h.position.x, h.end.x): d.zet(x, y, T.STEEN, 4 if (y - Maat.KADE + 14) % 6 == 5 or posmod(x + (5 if (y - Maat.KADE + 14) / 6 % 2 else 0), 11) == 0 else 1)
	# het dak: twee rijen pannen, en een rand
	for y in range(h.position.y, h.position.y + 13):
		var j := y - h.position.y
		var links := h.position.x - 5 + (4 - mini(4, j / 3))
		for x in range(links, 270):
			var f := fposmod((x + (3.0 if j > 5 else 0.0)) / 6.0, 1.0)
			var bol := 4 if f < 0.16 else 2 if f < 0.36 else 1 if f < 0.62 else 0 if f < 0.84 else 2
			d.zet(x, y, T.DAK, 1 if j == 0 else 5 if j == 12 else bol + (2 if j in [5, 11] else 1 if j in [1, 6] else 0))

const KLEUR: Array = [Color("#FFEFE6"), Color("#FCDDD2"), Color("#F5C8BF"), Color("#E9B0AE"), Color("#D5979F"), Color("#BA7F90"), Color("#9B6A80"), Color("#7D576F"), Color("#62465C"), Color("#4B374A")]
