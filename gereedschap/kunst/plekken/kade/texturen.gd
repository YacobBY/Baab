# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de kade: het plaveisel, het lichte pad naar de poort, de dekstenen langs het water, en de zee.
## p = de voxel (x, z), px = de pixel. "zee" is het water dichtbij en "zee_ver" (voor verte) dat tot de einder: samen een vlak zonder naad.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["plaveisel", "pad", "deksteen", "zee", "zee_ver", "kust"]

const EINDER := 78                 ## de rij waar de zee ophoudt
const NAAD := 112                  ## tot deze rij komt zee_ver
const NUL := Vector2i(118, 170)    ## de pixel van px (0, 0) op het water: de oorsprong van de plek, en 10 lager

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"zee": return _zee(px.x + NUL.x, px.y + NUL.y, zaad)
		"zee_ver": return _zee(p.x, NAAD - 1 - p.y, zaad)
		"kust": return _kust(p.x, p.y, zaad)
		"pad": return _pad(p, zaad)
		"deksteen": return _deksteen(p, zaad)
	return _tegels(p, zaad, 16, 12, Color("#EFDFC5"), Color("#E9D6B9"), Color("#DBC6A6"))

## Grote platte stenen in halfsteens verband; rustig: weinig verschil, en een zachte voeg.
static func _tegels(p: Vector2i, zaad: int, lang: int, breed: int, licht: Color, midden: Color, voeg: Color) -> Color:
	var rij := floori(p.y / float(breed))
	var x := p.x + (lang / 2 if rij & 1 else 0)
	var k := floori(x / float(lang))
	if posmod(p.y, breed) == 0 or posmod(x, lang) == 0: return voeg
	var c := licht.lerp(midden, Ruis.punt(k, rij, zaad))
	if posmod(p.y, breed) == 1 or posmod(x, lang) == 1: c = c.lerp(Color("#FFF6E4"), 0.3)      # het randje dat licht vangt
	var korrel := Ruis.punt(p.x >> 1, p.y, zaad + 3)
	if korrel < 0.03: return c.lerp(voeg, 0.4)
	if korrel > 0.98: return c.lerp(Color("#FFF6E4"), 0.5)
	return c

## Het pad van de sloep naar de poort: lichter, met aan elke kant een rij terracotta stenen.
const PAD := Vector2i(7, 28)       ## van z tot z
static func _pad(p: Vector2i, zaad: int) -> Color:
	var z := p.y - PAD.x
	var rand := mini(z, PAD.y - 1 - p.y)
	if rand < 2: return Color("#D9B08F") if posmod(p.x, 6) == 0 else Palet.BAKSTEEN[0].lerp(Color("#EBCBA8"), 0.35 + 0.4 * Ruis.punt(floori(p.x / 6.0), int(z > 9), zaad))
	return _tegels(Vector2i(p.x, z - 2), zaad + 4, 12, 9, Color("#F9EEDA"), Color("#F4E5CB"), Color("#E6D3B4"))

## Lange lichte stenen op de rand van de kade.
static func _deksteen(p: Vector2i, zaad: int) -> Color:
	if posmod(p.x, 17) == 0 or p.y == 6: return Color("#C9B39A")
	var c: Color = Palet.PLEISTER[0].lerp(Palet.PLEISTER[2], 0.25 + 0.5 * Ruis.punt(floori(p.x / 17.0), 1, zaad))
	if p.y == 0: return c.lerp(Color.WHITE, 0.45)
	return c

## De zee in de ochtend: aan de einder licht en stil, dichterbij dieper, met platte vlekken die naar achteren smaller worden.
static func _zee(x: int, rij: int, zaad: int) -> Color:
	var ver := maxf(0.0, rij - EINDER)
	if ver < 1.0: return Color("#E9F3E4")
	var diep := 70.0 * log(1.0 + ver / 26.0)                                 # zo ver naar je toe, als je er recht boven hing
	var breed := 26.0 + ver * 0.34
	var v := Ruis.vlek(x + 300.0, diep * 1.9, breed, zaad) * 0.66 + Ruis.vlek(x + 90.0, diep * 2.6, breed * 0.45, zaad + 5) * 0.34
	var t := minf(3.3, 0.5 + sqrt(ver) * 0.36) + (v - 0.5) * 2.1
	# halve tinten ertussen: rustiger dan de grote stappen van het palet
	var i := clampi(roundi(t * 2.0), 0, 8)
	return Palet.ZEE[i / 2] if i % 2 == 0 else Palet.ZEE[i / 2].lerp(Palet.ZEE[i / 2 + 1], 0.5)

## Heel in de verte een lage kust met witte huisjes, voor verte(). y = pixels boven de einder.
static func _kust(x: int, y: int, zaad: int) -> Color:
	var land := (sin(x * 0.045 + 1.2) * 3.4 + 6.0 + (Ruis.vlek(x, 0.0, 9.0, zaad) - 0.5) * 3.0) * clampf((x - 176) / 40.0, 0.0, 1.0)
	if y >= land: return Color(0, 0, 0, 0)
	var k := floori(x / 5.0)
	var h := Ruis.heel(k, 2, zaad)
	var top := 2 + h % 3
	if h % 5 < 3 and x > 200 and y < top + 1 and posmod(x, 5) < 4 and top < land - 1.0:
		return Palet.DAKPAN[1] if y == top else Palet.WITHOUT[0 if posmod(x, 5) > 1 else 1]
	return Palet.LILA[1].lerp(Palet.MOS[2], 0.35) if y > land - 2.0 else Palet.LILA[2].lerp(Palet.MOS[3], 0.4)
