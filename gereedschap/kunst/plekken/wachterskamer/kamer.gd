# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De ronde kamer zelf: een muur van bleke blokken waarvan de rijen meebuigen, planken onderaan, een kap van balken die naar het midden wijzen, en een houten vloer met een rond kleed. Het licht komt laag door het raam rechts.
##   Kamer.teken() -> Vel        270 bij 480: de bovenste 120 rijen zijn wat er op een lange telefoon nog boven het beeld zit (BOVEN)
##   Kamer.licht(x, y) -> float  zoveel trappen onder vol licht; ook voor alles wat er los staat
##   Kamer.grond(x) -> float     op welke rij de wand hier ophoudt
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/wachterskamer/maten.gd")
const R := preload("res://plekken/wachterskamer/rijen.gd")
const BOVEN := 120

static func _boog(x: float) -> float: return pow((x - M.HART) / 135.0, 2.0)      # 0 in het midden, 1 aan de rand
static func grond(x: float) -> float: return M.GROND + 13.0 * _boog(x)

## Voor alles wat er los staat: alleen bij de deur is het een trap donkerder.
static func licht(x: int, _y: int) -> float: return 1.0 if x < 38 else 0.0

## Op de muur, de vloer en de kap valt het licht per blok en per plank: naar links wordt het donkerder, zonder strepen of stippels.
static func _zon(x: float, k: int, rij: int, sterk := 2.0) -> int: return floori(sterk * clampf((165.0 - x) / 165.0, 0.0, 1.0) + 0.75 * Ruis.punt(k, rij, 12))

static func teken() -> Vel:
	var d := Vel.new(270, 360 + BOVEN)
	_muur(d)
	_lambri(d)
	_kap(d)
	_vloer(d)
	return d

## Rijen blokken: boven het midden buigen ze naar beneden, eronder naar boven. Zo zie je dat de muur rond is.
static func _muur(d: Vel) -> void:
	for y in range(-BOVEN, M.GROND + 14): for x in 270:
		var u := asin(clampf((x - M.HART) / 150.0, -1.0, 1.0)) * 118.0      # opzij worden de blokken smaller
		var v := y - (150.0 - y) * -0.10 * _boog(x) * -1.0
		var rij := floori(v / 17.0)
		var schuif := 13.0 if posmod(rij, 2) == 0 else 0.0
		var k := floori((u + schuif) / 26.0)
		var in_x := u + schuif - k * 26.0
		var in_y := v - rij * 17.0
		var t := 1 + _zon(M.HART + (k * 26.0 + 13.0 - schuif) * 1.1, k, rij)
		if in_y < 1.0 or in_x < 0.9: t = 4
		elif in_y < 2.0: t -= 1
		elif Ruis.punt(x, y, 3) > 0.985: t += 1
		d.zet(x, y + BOVEN, R.BLOKKEN, t)

static func _lambri(d: Vel) -> void:
	for x in 270:
		var top := M.LAMBRI + 5.0 * _boog(x)
		var u := asin(clampf((x - M.HART) / 150.0, -1.0, 1.0)) * 118.0
		for y in range(floori(top), M.GROND + 14):
			var h := y - floori(top)
			var t := 1 if h == 0 else 2 if h < 4 else 6 if h == 4 else 5 if posmod(floori(u), 11) == 0 else 3 + _zon(M.HART + floorf(u / 11.0) * 12.0, floori(u / 11.0), 40, 1.6)
			d.zet(x, y + BOVEN, R.PETROL, t)

## De kap: een ronde balk waar de wand ophoudt, en balken naar het midden.
static func _kap(d: Vel) -> void:
	for y in range(-BOVEN, 90): for x in 270:
		var rand := 62.0 - 20.0 * _boog(x)
		if y >= rand + 11: continue
		if y >= rand:
			var h := y - rand
			d.zet(x, y + BOVEN, R.HOUT, 1 if h < 2 else 5 if h > 9 else 3 + (1 if Ruis.punt(floori((x + y * 5) / 13.0), y, 6) < 0.18 else 0))
			continue
		var q := Vector2(x + 0.5 - M.HART, y + 0.5 - 420.0)              # de balken komen samen, hoog boven je
		var hoek := atan2(q.x, -q.y - 150.0) * 8.4
		var f := hoek - floorf(hoek)
		var balk := f < 0.24
		d.zet(x, y + BOVEN, R.HOUT if balk else R.TEAL, (6 if f < 0.03 else 2 if f > 0.20 else 4) if balk else 6 + (1 if posmod(floori(y + 9.0 * _boog(x)), 13) == 0 else 0))
	for x in 270:
		var onder := floori(62.0 - 20.0 * _boog(x)) + 11
		for i in 5: if i < 3 or (x + i) % 2 == 0: d.tint(x, onder + i + BOVEN, 1)

static func _vloer(d: Vel) -> void:
	for x in 270: for y in range(ceili(grond(x)), 360):
		var diep := (y - 236.0) / 124.0
		var u := (x - M.HART) / (0.55 + diep) + 400.0                    # de planken lopen naar je toe
		var k := floori(u / 24.0)
		var t := 3 + _zon(M.HART + (k * 24.0 - 388.0) * 0.9, k, 2, 1.4) - (1 if Ruis.punt(k, floori(y / 3.0), 9) > 0.93 else 0)
		if u - k * 24.0 < 1.4: t = 6
		elif posmod(floori(y + Ruis.heel(k, 5, 3) % 41), 41) == 0: t = 5
		d.zet(x, y + BOVEN, R.HOUT, t)
	for x in 270: for i in 4: if i < 2 or (x + i) % 2 == 0: d.tint(x, ceili(grond(x)) + i + BOVEN, 2)
	# het ronde kleed, in ringen als het schild van een schildpad
	for y in range(262, 322): for x in range(40, 232):
		var r := ((Vector2(x + 0.5, y + 0.5) - Vector2(136, 291)) / Vector2(92, 28)).length()
		if r > 1.0: continue
		var b := floori(r * 5.0)
		var rij: Array = [R.OKER, R.SCHELP, R.LAKEN, R.TEAL, R.SCHELP][b]
		var t: int = 3 if r > 0.965 else [2, 3, 2, 3, 3][b]
		if posmod(floori(atan2(y - 291, (x - 136) / 3.3) * 14.0) + b, 2) == 0: t += 1 if b % 2 == 0 else 0
		d.zet(x, y + BOVEN, rij, t + (1 if r > 0.965 else 0))

## Zoveel donkerder is het onder en achter wat er staat (alleen op de vloer).
static func schaduw(x: int, y: int) -> float:
	if y < grond(x): return 0.0
	var p := Vector2(x + 0.5, y + 0.5)
	for q: Array in [[122, 258, 52, 6], [36, 308, 34, 5], [226, 307, 36, 5], [86, 292, 16, 3]]: if ((p - Vector2(q[0], q[1])) / Vector2(q[2], q[3])).length() < 1.0: return 1.0
	return 0.0
