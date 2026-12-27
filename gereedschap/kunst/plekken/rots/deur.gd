# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De torendeur, het zeewier dat eraan hangt, wat je erdoorheen ziet, en het bord erboven.
##   deur({"stand": "dicht"})       dicht (er valt een streepje licht onderdoor), kraakt0 en kraakt1, wier_valt0 tot 2, kier, half, open. "maan": true = open bij nacht, met de lamp boven aan
##   bord({"licht": false})         van binnen 62 bij 30, leeg en donker: het spel tekent er de letters op
## Voetpunt van allebei: midden onder in de opening (M.HART, M.VOET).
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const M := preload("res://plekken/rots/maten.gd")
const R := preload("res://plekken/rots/rijen.gd")

const VOET := Vector2i(M.HART, M.VOET)
static func licht(_x: int, _y: int) -> float: return 0.0

static func _in(x: float, y: float) -> bool:
	if y >= M.VOET or absf(x - M.HART) > M.DEUR: return false
	return y >= M.BOOG or Vector2(x - M.HART, y - M.BOOG).length() <= M.DEUR

static func deur(p := {}) -> Art.Plaat:
	var stand := str(p.get("stand", "dicht"))
	var v := Vel.new(270, 270)
	var weg: float = {"kier": 0.16, "half": 0.55, "open": 0.84}.get(stand, 0.0)
	if weg > 0.0: _binnen(v)
	_blad(v, weg, {"kraakt0": -1, "kraakt1": 1}.get(stand, 0))
	var valt := int(stand.right(1)) if stand.begins_with("wier_valt") else -1
	if weg == 0.0: _wier(v, valt, {"kraakt0": -1, "kraakt1": 1}.get(stand, 0))
	else: _hoopjes(v)
	return v.plaat(VOET, licht)

## De deur draait naar binnen, om zijn linkerkant: dan wordt hij smaller, en loopt hij onderaan naar achteren.
static func _blad(v: Vel, weg: float, schok: int) -> void:
	var breed := M.DEUR * 2.0 * (1.0 - weg)
	for y in range(M.BOOG - M.DEUR, M.VOET): for i in ceili(breed):
		var u := (i + 0.5) / breed * M.DEUR * 2.0 - M.DEUR       # daar zat dit stukje toen hij dicht was
		var schuin := (i / breed) * 11.0 * weg
		var yy := y + schuin * (0.3 if y < M.BOOG else 0.3 - 1.3 * (y - M.BOOG) / float(M.VOET - M.BOOG))
		if not _in(M.HART + u, y + 0.5): continue
		var bron := _hout(u, y + 0.5, schok)
		var x := M.HART - M.DEUR + i
		if bron[0] is Color:
			if weg == 0.0: v.kleur(x, roundi(yy), bron[0])
			else: v.zet(x, roundi(yy), R.OUD, 6)
		else: v.zet(x, roundi(yy), bron[0], mini(9, bron[1] + (2 if weg > 0.0 else 0) + (2 if i >= ceili(breed) - 2 and weg > 0.0 else 0)))

## Het hout, van voren: [rij, toon], of [Color] waar er licht onderdoor schijnt. x vanaf het midden. Hij was petrolblauw, zoals je hem van zee ziet; van dichtbij is er na al die jaren meer grijs dan blauw.
static func _hout(x: float, y: float, schok: int) -> Array:
	var q := Vector2(x, y - M.BOOG)
	if y >= M.VOET - 2 - absi(schok): return [Color("#FFE9A6")] if absf(x) < M.DEUR - 2 else [Color("#F4C978")]
	var r := q.length() if q.y < 0.0 else absf(x)
	if r > M.DEUR - 1.4: return [R.OUD, 8]
	# twee ijzeren banden, en een koperen ring
	for b: float in [-6.0, 42.0]:
		if q.y >= b and q.y < b + 7.0 and x < 20.0:
			if q.y < b + 1.0: return [R.IJZER, 4]
			if q.y >= b + 6.0: return [R.IJZER, 8]
			return [R.IJZER, 3] if absf(fposmod(x + 26.0, 12.0) - 6.0) < 1.6 and absf(q.y - b - 3.4) < 1.6 else [R.IJZER, 6]
	var ring := Vector2(x - 21.0, q.y - 20.0).length()
	if absf(ring - 4.6) < 1.3: return [R.OKER, 3 if q.y < 20.0 else 5]
	if ring < 2.0 and q.y < 17.0: return [R.OKER, 6]
	if Vector2(x - 21.0, q.y - 14.6).length() < 2.6: return [R.OKER, 2]
	var plank := floori((x + M.DEUR) / 12.0)
	var f := fposmod(x + M.DEUR, 12.0)
	if f < 1.0: return [R.OUD, 8]
	var nerf := Ruis.punt(floori(f * 0.9) + plank * 13, floori((y + plank * 9) / 13.0), 17)
	var t := 2 + plank % 2 + (1 if nerf < 0.24 else -1 if nerf > 0.88 else 0) + (1 if f > 10.6 else -1 if f < 2.0 else 0)
	if Vector2(f - 6.0, fposmod(y + plank * 17.0, 41.0) - 20.0).length() < 1.7: t += 3      # een kwast in het hout
	if y > M.VLOED: t += 2
	var verf := Ruis.vlek(x * 1.3 + 90.0, y * 0.8, 8.0, 33) - clampf((y - 168.0) / 90.0, -0.10, 0.5)
	if verf > 0.56: return [R.PETROL, clampi(t + 1, 2, 8)]
	return [R.OUD, clampi(t, 0, 9)]

## Zeewier: slierten van een rij die tot halverwege komt. valt -1 = het hangt; 0, 1, 2 = het glijdt naar beneden.
static func _wier(v: Vel, valt: int, schok: int) -> void:
	var zakt: int = 0 if valt < 0 else [10, 28, 46][valt]
	for i in 15:
		var x := M.HART - M.DEUR + 2.0 + i * 4.1
		var top := M.VLOED - 4 + Ruis.heel(i, 3, 4) % 10 + zakt + (Ruis.heel(i, 6, 4) % 8 if valt >= 0 else 0)
		var lang := 20 + Ruis.heel(i, 4, 4) % 19
		var zwaai := 1.6 * sin(i * 1.7) + schok * 1.2
		var onder := mini(top + lang, M.VOET - 2)
		if onder - top < 3: continue
		v.slinger([[x, top], [x + zwaai, lerpf(top, onder, 0.4)], [x - zwaai, lerpf(top, onder, 0.75)], [x + zwaai * 0.6, onder]], 3.0 + (i % 3) * 0.5, R.WIER, 2 + (i * 7) % 4, {"lijn": i % 2 == 0})
		for k in 3:                                              # de blaasjes van blaaswier
			var y := top + 5 + k * 9 + i % 4
			if y < onder - 2: v.ov(x + zwaai * (0.6 if k == 0 else -0.6), y, 1.8, 1.8, R.WIER, 1, {"lijn": false})
	if valt == 2: _hoopjes(v)

## Wat er na het vallen links en rechts op de bovenste tree ligt.
static func _hoopjes(v: Vel) -> void:
	for k: int in [-1, 1]: for i in 5:
		var q := Vector2(M.HART + k * (M.DEUR + 1 + i * 2.6), M.VOET + 3 - absf(i - 2.0))
		v.ov(q.x, q.y, 4.0, 2.4, R.WIER, 2 + (i * 5) % 3, {"lijn": i == 2})

## Binnen: een ronde muur van oude steen, en brede treden die naar rechts omhoog draaien. Het lampje van de wachter staat op de drempel, dus het licht komt van onderen.
static func _binnen(v: Vel) -> void:
	for y in range(M.BOOG - M.DEUR, M.VOET): for x in range(M.HART - M.DEUR, M.HART + M.DEUR):
		if not _in(x + 0.5, y + 0.5): continue
		var u := (x + 0.5 - M.HART) / M.DEUR
		var bol := (1.0 - sqrt(maxf(0.0, 1.0 - u * u * 0.8))) * -8.0
		var rij := floori((y + bol) / 9.0)
		var s := x + (8 if rij % 2 else 0)
		var af := Vector2(x - (M.HART + 12), (y - (M.VOET - 8)) * 1.1).length()
		var t := 1.0 + af / 11.0 + (1.4 if fposmod(y + bol, 9.0) < 1.0 or posmod(s, 16) == 0 else 0.0) + (Ruis.punt(s / 16, rij, 3) - 0.5)
		v.zet(x, y, R.GLOED if t < 7.4 else R.ROTS, clampi(Vel.trap(t, x, y), 0, 9))
	for i in 7:                                                  # de treden: elke tree een stukje hoger, en verder naar rechts achter
		var y0 := M.VOET - 1 - i * 9
		var x0 := M.HART - 24 + i * 9
		for y in range(y0 - 8, M.VOET): for x in range(x0, M.HART + M.DEUR):
			if not _in(x + 0.5, y + 0.5) or y > y0 and i > 0: continue
			var top := y < y0 - 4
			v.zet(x, y, R.GLOED, clampi((1 if top else 4) + i / 2 + (2 if y == y0 or x == x0 else 0) - (1 if y == y0 - 8 else 0), 0, 9))
	# de leuning, die met de trap mee draait
	v.slinger([[M.HART - 14, M.VOET - 40], [M.HART + 4, M.VOET - 52], [M.HART + 18, M.VOET - 66], [M.HART + 26, M.VOET - 76]], 3.0, R.HOUT, 3)
	v.st([[M.HART - 14, M.VOET - 39], [M.HART - 14, M.VOET - 9]], 2.6, R.HOUT, 4)
	for y in range(M.BOOG - M.DEUR, M.VOET): for x in range(M.HART - M.DEUR, M.HART + M.DEUR): if not _in(x + 0.5, y + 0.5): v.wis(x, y)

# ------------------------------------------------------------------ het bord

## Aan twee haken boven de boog, zoals op zee. Er groeit een beetje mos op.
static func bord(p := {}) -> Art.Plaat:
	const RAND := 6
	var r := M.BORD
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2)
	for x: int in [12, r.size.x - 16]: t.bk(RAND + x, RAND - 4, RAND + x + 4, RAND + 3, R.IJZER, {"toon": 4})
	t.bk(RAND, RAND, RAND + r.size.x, RAND + r.size.y, R.HOUT, {"toon": 2, "rond": 2})
	Spullen._nerf(t, Rect2i(RAND, RAND, r.size.x, r.size.y), R.HOUT, 9, 23)
	var h := Rect2i(M.HOUT.position - r.position + Vector2i(RAND, RAND), M.HOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Spullen.BORD], {"lijn": false, "glad": true})
	for q: Vector2i in [Vector2i(2, 2), Vector2i(r.size.x - 3, 2), Vector2i(2, r.size.y - 3), Vector2i(r.size.x - 3, r.size.y - 3)]: t.stip([[RAND + q.x, RAND + q.y]], R.IJZER[4])
	return TuinLicht.bord(t, Vector2i(RAND, RAND) + VOET - r.position, h, p.get("licht", false))
