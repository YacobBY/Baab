# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lucht achter de grote trap, met rechts een stukje zee, in twee lichten: de ochtend (hoofdstukje 11), met dezelfde kleuren als op de kade en de heuvel, en de nacht (15), met links
## een volle maan. Rechts is de haven, links de maan: daar kiest het kind tussen, dus allebei moeten ze ook in het donker goed te zien zijn.
##   Lucht.kleur(x, y, nacht) -> Color      van rij 0 tot waar de stad begint; en onder nul, voor de lucht boven het beeld (een lange telefoon)
##   Lucht.sterren() -> Array               [x, y, kleur, dekking] van elke ster, voor over de nacht heen
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("maten.gd")

const ZON := Vector2(236, 66)
const DAG: Array = [Color("#93C5EC"), Color("#A3CDEE"), Color("#B6D8F0"), Color("#CBE1EF"), Color("#DDE7E9"), Color("#EDE8DF"), Color("#F8E8D2"), Color("#FDE6C5"), Color("#FFE5BC"), Color("#FFEDC9"), Color("#FFF6DF")]
const DAG_BOVEN: Array = [Color("#86BCE8"), Color("#79B3E4"), Color("#6CA9DF"), Color("#5F9FD9")]      ## boven rij 0; de eerste ligt er net boven
const NACHT: Array = [Color("#12173F"), Color("#161C49"), Color("#1B2354"), Color("#222C60"), Color("#2B386C"), Color("#364678"), Color("#435584"), Color("#54658F"), Color("#6A7499"), Color("#85829F")]
const NACHT_BOVEN: Array = [Color("#0F1338"), Color("#0C1031")]
const ZEE: Array = [Color("#FFF8E2"), Color("#E3F2E6"), Color("#C2E6E1"), Color("#A0D8D8"), Color("#83C9D1"), Color("#6BB8C8"), Color("#58A5BD")]
const ZEE_NACHT: Array = [Color("#8C8CAA"), Color("#5F6C98"), Color("#485A8A"), Color("#394A7B"), Color("#2E3D6D"), Color("#26335F"), Color("#202B53")]
const VOL: Array = [Color("#FFFBEA"), Color("#FBF1D6"), Color("#EFE0C2"), Color("#DCCBB4")]      ## de maan

static func kleur(x: int, y: int, nacht: bool) -> Color:
	if y >= M.EINDER: return _zee(x, y, nacht)
	return _nacht(x, y) if nacht else _dag(x, y)

static func _dag(x: int, y: int) -> Color:
	var af := (Vector2(x + 0.5, y + 0.5) - ZON).length()
	if af < 9.6: return Color("#FFFDF2")
	if y < 0:
		var i := -Doek.trap(y / 34.0 + (x - 135) / 270.0 * 1.1, x, y) - 1
		return DAG[0] if i < 1 else DAG_BOVEN[mini(i, DAG_BOVEN.size()) - 1]
	var t := pow(float(y) / M.EINDER, 1.12) * 7.4 + (x - 135) / 270.0 * 1.1      # rechts, waar de zon staat, is het eerder warm
	var gloed := _val(af / 58.0)
	t = lerpf(t, 9.4, gloed * gloed) if af >= 14.0 else 10.0
	return DAG[clampi(Doek.trap(t, x, y), 0, DAG.size() - 1)]

## Diep blauw, met de maan links boven de daken, en een kring van licht eromheen.
static func _nacht(x: int, y: int) -> Color:
	if y < 0:
		var i := -Doek.trap(y / 48.0, x, y) - 1
		return NACHT[0] if i < 1 else NACHT_BOVEN[mini(i, NACHT_BOVEN.size()) - 1]
	var q := Vector2(x + 0.5, y + 0.5) - M.MAAN
	var af := q.length()
	if af < M.MAAN_R: return _maan(q)
	var t := pow(float(y) / M.EINDER, 1.5) * 5.6
	var kring := _val((af - M.MAAN_R) / 46.0)
	t += 4.6 * kring * kring + (1.4 if af < M.MAAN_R + 3.0 else 0.0)
	return NACHT[clampi(Doek.trap(t, x, y), 0, NACHT.size() - 1)]

## Vol en rond, met een paar zachte vlekken.
static func _maan(q: Vector2) -> Color:
	var u := q / M.MAAN_R
	var t := 0.2 + 0.9 * maxf(0.0, u.dot(Vector2(-0.6, 0.5)))
	for k: Array in [[-0.30, -0.28, 0.30, 0.22], [0.26, -0.40, 0.17, 0.13], [0.10, 0.24, 0.32, 0.20], [-0.42, 0.34, 0.16, 0.13], [0.52, 0.10, 0.14, 0.18]]:
		if Vector2((u.x - k[0]) / k[2], (u.y - k[1]) / k[3]).length() < 1.0: t += 1.0
	return VOL[clampi(int(t), 0, 3)]

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _zee(x: int, y: int, nacht: bool) -> Color:
	var diep := y - M.EINDER
	var rij: Array = ZEE_NACHT if nacht else ZEE
	if diep == 0: return rij[1 if nacht else 0]
	var t := 1.3 + sqrt(diep) * 0.66 + (Ruis.vlek(x * 0.55, y * 4.0, 18.0, 3) - 0.5) * 1.5
	var streep := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 9) / (3.0 + diep / 9.0)), y, 8)
	if streep > (0.95 if nacht else 0.88): t -= 1.0
	return rij[clampi(int(t), 1, rij.size() - 1)]

static func _vrij(x: int, y: int) -> bool: return (Vector2(x, y) - M.MAAN).length() > M.MAAN_R + 9.0

static func sterren() -> Array:
	var uit: Array = []
	for i in 210:
		var x := Ruis.heel(i, 1, 29) % 270
		var y := int(pow(Ruis.punt(i, 2, 29), 1.15) * (M.EINDER - 22))
		if Ruis.punt(i, 3, 29) > 0.42 or not _vrij(x, y): continue
		uit.append([x, y, Color("#FFF3D8") if i % 3 else Color("#CBD8FF"), [0.80, 0.42, 0.28, 0.42, 0.24][i % 5]])
	return uit

## En die daarboven, op een doek van `hoog` rijen.
static func sterren_boven(hoog: int) -> Array:
	var uit: Array = []
	for i in 74: uit.append([Ruis.heel(i, 5, 29) % 270, Ruis.heel(i, 6, 29) % hoog, Color("#FFF3D8") if i % 3 else Color("#CBD8FF"), [0.80, 0.42, 0.28, 0.42, 0.24][i % 5]])
	return uit

## De sterren die 's nachts twinkelen: [x, y]. Elk is een eigen klein ding dat af en toe even weg is.
static func twinkelaars() -> Array:
	var uit: Array = []
	for i in 34:
		var q := Vector2i(6 + Ruis.heel(i, 40, 19) % 258, 4 + int(pow(Ruis.punt(i, 50, 19), 1.2) * 110))
		if _vrij(q.x, q.y) and absi(q.x - 135) > 30 and uit.all(func(a: Array) -> bool: return absi(a[0] - q.x) + absi(a[1] - q.y) > 11): uit.append([q.x, q.y])
	return uit.slice(0, 14)

## Zo'n ster. Voetpunt: de ster zelf.
static func ster(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color("#FFF8E4"))
	return Art.Plaat.new(img, 0, 0)

## Glinsteringen op het stukje zee, vier beeldjes. Voetpunt: de einder, bij kolom `VAN`.
const VAN := 180
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270 - VAN, 34, false, Image.FORMAT_RGBA8)
	for y in range(1, 34):
		for x in 270 - VAN:
			var wx := x + VAN + 0.5
			var s := floori((wx + Ruis.heel(y, 7, 3) % 11) / (3.0 + y / 8.0))
			if Ruis.punt(s, y * 4 + (k + s % 3) % 4, 31) < 0.06: img.set_pixel(x, y, Color(Color("#FFFDF0"), 0.85 if y < 14 else 0.6))
	return Art.Plaat.new(img, 0, 0)
