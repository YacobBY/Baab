# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De ochtendlucht en de zee boven de heuvel. Dezelfde ochtend als op de kade, dus dezelfde kleuren; de zon staat rechts, en van daar komt het licht.
##   Lucht.kleur(x, y) -> Color      van rij 0 tot waar de stad begint; en onder nul, voor de lucht boven het beeld
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")

const EINDER := 152                    ## de rij waar de zee ophoudt
const ZON := Vector2(214, 62)
const DAG: Array = [Color("#93C5EC"), Color("#A3CDEE"), Color("#B6D8F0"), Color("#CBE1EF"), Color("#DDE7E9"), Color("#EDE8DF"), Color("#F8E8D2"), Color("#FDE6C5"), Color("#FFE5BC"), Color("#FFEDC9"), Color("#FFF6DF")]
const HOGER: Array = [Color("#86BCE8"), Color("#79B3E4"), Color("#6CA9DF"), Color("#5F9FD9")]      ## boven rij 0; de eerste ligt er net boven
const ZEE: Array = [Color("#FFF8E2"), Color("#E3F2E6"), Color("#C2E6E1"), Color("#A0D8D8"), Color("#83C9D1"), Color("#6BB8C8"), Color("#58A5BD")]
const KUST: Array = [Color("#DCD3DA"), Color("#CBC3D2")]

static func kleur(x: int, y: int) -> Color:
	if y >= EINDER: return _zee(x, y)
	if y >= EINDER - _kust(x): return KUST[0 if y == EINDER - _kust(x) or x > 250 else 1]
	var af := (Vector2(x + 0.5, y + 0.5) - ZON).length()
	if af < 9.6: return Color("#FFFDF2")
	if y < 0:
		var i := -Doek.trap(y / 34.0 + (x - 135) / 270.0 * 1.1, x, y) - 1
		return DAG[0] if i < 1 else HOGER[mini(i, HOGER.size()) - 1]
	var t := pow(float(y) / EINDER, 1.12) * 7.4 + (x - 135) / 270.0 * 1.1      # rechts, waar de zon staat, is het eerder warm
	var gloed := _val(af / 58.0)
	t = lerpf(t, 9.4, gloed * gloed) if af >= 14.0 else 9.99
	if af < 14.0: t = 10.0
	return DAG[clampi(Doek.trap(t, x, y), 0, DAG.size() - 1)]

## Een landtong aan de overkant, heel ver weg.
static func _kust(x: int) -> int:
	if x < 206 or x > 262: return 0
	var u := (x - 206) / 56.0
	return roundi(5.0 * pow(sin(u * PI), 0.8) * (0.7 + 0.3 * sin(x * 0.31)))

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _zee(x: int, y: int) -> Color:
	var diep := y - EINDER
	if diep == 0: return ZEE[0]
	var t := 1.2 + sqrt(diep) * 0.62 + (Ruis.vlek(x * 0.55, y * 4.0, 18.0, 3) - 0.5) * 1.5
	var streep := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 9) / (3.0 + diep / 9.0)), y, 8)
	t -= 1.1 * _val(absf(x - ZON.x) / 40.0)
	var baan := absf(x + 0.5 - ZON.x) / (4.0 + diep * 0.28)                   # de zon glinstert in een baan die naar je toe breder wordt
	if baan < 1.0 and streep < 0.62 - baan * 0.4: return ZEE[0]
	if baan < 2.0 and streep < 0.16: return ZEE[1]
	if streep > 0.95: t -= 1.0
	return ZEE[clampi(int(t), 1, ZEE.size() - 1)]

## Glinsteringen op zee, vier beeldjes. Voetpunt: de einder, bij `VAN`.
const VAN := 194
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270 - VAN, 46, false, Image.FORMAT_RGBA8)
	for y in range(1, 46):
		for x in 270 - VAN:
			var wx := x + VAN + 0.5
			var breed := 3.0 + y / 8.0
			var s := floori((wx + Ruis.heel(y, 7, 3) % 11) / breed)
			var kans := 0.035 + 0.15 * _val(absf(wx - ZON.x) / (9.0 + y * 0.6))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < kans: img.set_pixel(x, y, Color(Color("#FFFDF0"), 0.85 if y < 16 else 0.6))
	return Art.Plaat.new(img, 0, 0)
