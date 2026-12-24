# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De stenen van het plein: "eigen/plein" = lichte tegels, in kringen om de fontein en daarbuiten in rijen; groot en rustig, want er lopen dieren over.
## "eigen/zee_ver" = het streepje zee tussen de huizen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["plein", "zee_ver"]
const FONTEIN := Vector2(61, 22)     ## het midden van de fontein, dezelfde plek als in plek.gd
const KRING := 20.0                  ## tot hier liggen de stenen rond

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "zee_ver":                                   # y = pixels boven de voet; aan de einder licht
		var onder := px.y - p.y
		if onder < 3: return Color("#E2F2E6")
		if onder % 5 == 2 and Ruis.punt(floori((p.x + onder * 3) / 9.0), onder, 4) < 0.4: return Palet.ZEE[0]
		return Palet.ZEE[1 if onder < 9 else 2]
	var q := Vector2(p) - FONTEIN
	var r := q.length()
	var c: Color = Palet.PLEISTER[1].lerp(Palet.ZAND[1], 0.45)
	var voeg: Color = Palet.PLEISTER[3].lerp(Palet.PLEISTER[2], 0.35)
	if r >= KRING and r < KRING + 3.0:                       # een band van blauwe en witte steentjes
		var n := posmod(floori(q.angle() / TAU * 46.0), 2)
		return (Palet.BLAUW[2] if n else Palet.WITHOUT[0]) if r > KRING + 0.8 and r < KRING + 2.4 else voeg
	var rij := floori(p.y / 8.0)
	var naad := posmod(p.y, 8) == 0
	var licht := posmod(p.y, 8) == 1
	var steen := 0
	if r < KRING:
		rij = floori(r / 5.0)
		var n := maxi(6, roundi((rij * 5.0 + 2.5) * TAU / 9.0))
		var a := fposmod(q.angle() / TAU + 0.5 * (rij & 1) / n, 1.0) * n
		steen = int(a)
		naad = fposmod(r, 5.0) < 0.9 or (a - steen) * (r * TAU / n) < 0.9
		licht = false
	else:
		var x := p.x + (7 if rij & 1 else 0) + Ruis.heel(rij, 2, 3) % 4
		steen = floori(x / 15.0) + 1000
		naad = naad or posmod(x, 15) == 0
		licht = licht or posmod(x, 15) == 1
	if naad: return c.lerp(voeg, 0.75)
	var t := Ruis.punt(steen, rij, zaad)
	if t > 0.80: c = c.lerp(Palet.PLEISTER[0], 0.5)
	elif t < 0.18: c = c.lerp(Palet.PLEISTER[2], 0.45)
	elif t < 0.28: c = c.lerp(Palet.BAKSTEEN[0], 0.14)
	var korrel := Ruis.punt(p.x >> 1, p.y, zaad + 3)
	if korrel < 0.025: return c.lerp(voeg, 0.35)
	return c.lerp(Color("#FFF8EA"), 0.4) if licht or korrel > 0.985 else c
