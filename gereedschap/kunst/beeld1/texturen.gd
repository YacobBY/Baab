# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De stenen van het plein (beeld1/plein.gd): "eigen/plein" = lichte tegels, in kringen om de fontein en daarbuiten in rijen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["plein"]
const FONTEIN := Vector2(74, 40)     ## het midden van de fontein, dezelfde plek als in plein.gd
const KRING := 27.0                  ## tot hier liggen de stenen rond

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, _soort: String) -> Color:
	var q := Vector2(p) - FONTEIN
	var r := q.length()
	var c: Color = Palet.PLEISTER[1].lerp(Palet.ZAND[1], 0.4)
	var voeg: Color = Palet.PLEISTER[3].lerp(Palet.ROTS[2], 0.30)
	if r >= KRING and r < KRING + 3.0:                       # een band van blauwe en witte steentjes
		var n := posmod(floori(q.angle() / TAU * 60.0), 2)
		return (Palet.BLAUW[2] if n else Palet.WITHOUT[0]) if r > KRING + 0.8 and r < KRING + 2.4 else voeg
	var rij := floori(p.y / 6.0)
	var naad := posmod(p.y, 6) == 0
	var steen := 0
	if r < KRING:
		rij = floori(r / 5.0)
		var n := maxi(6, roundi((rij * 5.0 + 2.5) * TAU / 9.0))
		var a := fposmod(q.angle() / TAU + 0.5 * (rij & 1) / n, 1.0) * n
		steen = int(a)
		naad = fposmod(r, 5.0) < 0.9 or (a - steen) * (r * TAU / n) < 0.9
	else:
		var x := p.x + (5 if rij & 1 else 0) + Ruis.heel(rij, 2, 3) % 3
		steen = floori(x / 11.0) + 1000
		naad = naad or posmod(x, 11) == 0
	var t := Ruis.punt(steen, rij, zaad)
	if t > 0.78: c = c.lerp(Palet.PLEISTER[0], 0.55)
	elif t < 0.20: c = c.lerp(Palet.PLEISTER[2], 0.6)
	elif t < 0.30: c = c.lerp(Palet.BAKSTEEN[0], 0.18)
	return c.lerp(voeg, 0.55) if naad else c
