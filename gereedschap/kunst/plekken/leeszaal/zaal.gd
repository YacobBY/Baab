# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zaal zelf: de wand met kasten vol boeken, de nis van het raam, wat je door de deur ziet, de houten vloer met het kleed, en het licht van de lampen.
## Alles wordt met rijen en tonen getekend (vel.gd van de werkplaats); hoeveel licht er ergens valt zegt licht(). Dit is de zaal als de lampen aan zijn. Donker, en het licht van
## de middag, legt het spel eroverheen (spel/plekken/leeszaal/zaallicht.gd): zo is het een beeld.
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Kast := preload("kast.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## Hoeveel trappen onder vol licht. Elke lamp geeft een plas licht, en er komt daglicht door de deur en het raam. Boven tegen het dak is het schemerig.
static func licht(x: int, y: int) -> float:
	var l := 2.1
	l += 1.1 * clampf((70.0 - y) / 150.0, 0.0, 1.0)
	for q: Vector2i in M.LAMPEN: l -= 1.25 * _om(x, y, Vector2(q) + Vector2(0, 6), Vector2(62, 58))
	l -= 0.8 * _om(x, y, Vector2(244, 176), Vector2(56, 70))
	l -= 0.7 * _om(x, y, Vector2(164, 176), Vector2(52, 52))
	l -= 0.8 * _om(x, y, Vector2(150, 262), Vector2(150, 74))
	l += 1.0 * clampf((y - 300.0) / 70.0, 0.0, 1.0)
	if y >= M.VLOER: l -= 1.3 * deurlicht(x + 0.5, y + 0.5)
	return maxf(-1.0, l)

## Hoe vol het daglicht door de open deur op de vloer schijnt, 0 tot 1: een baan die naar links vooraan loopt en daar zachter wordt.
static func deurlicht(x: float, y: float) -> float:
	var s := y - M.VLOER
	if s < 0.0 or s > 96.0: return 0.0
	var links: float = M.DEUR[0] - s * 1.25
	var rechts: float = M.DEUR[2] - s * 0.85
	return clampf(minf(x - links, rechts - x) * 0.3 + 0.5, 0.0, 1.0) * clampf((96.0 - s) / 52.0, 0.0, 1.0)

# ------------------------------------------------------------------ tekenen

## De hele zaal, met `M.BOVEN` rijen erbij aan de bovenkant: rij 0 van het beeld ligt dus op rij M.BOVEN van dit doek.
static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	Kast.wand(v, M.BOVEN)
	_nis(v, M.BOVEN)
	_deur(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	_kleed(v, M.BOVEN)
	_schaduwen(v, M.BOVEN)
	return v

## De nis van het raam: een geverfde wand met panelen, en een lijst eromheen.
static func _nis(v: Vel, o: int) -> void:
	for y in range(M.NIS[1], M.NIS[3]):
		for x in range(M.NIS[0], M.NIS[2]):
			var t := 3
			var u: int = x - M.NIS[0]
			if Ruis.punt(floori((x + y * 3) / 7.0), y, 11) < 0.03: t += 1
			if y - M.NIS[1] < 3: t += 2                                          # de schaduw van de plank erboven
			if u < 3 or u > 64: t += 1
			if y > M.VLOER - 6: t = 5 if y == M.VLOER - 6 else 3 if y == M.VLOER - 5 else 4
			v.zet(x, y + o, R.PETROL, t)

## Wat je door de deur ziet: de grote trap in de ochtendzon, met een lantaarn en de lucht erboven.
static func _deur(v: Vel, o: int) -> void:
	for y in range(M.DEURNIS[1], M.DEURNIS[3]):
		for x in range(M.DEURNIS[0], M.DEURNIS[2]):
			if x >= M.DEUR[0] and x < M.DEUR[2] and y >= M.DEUR[1]:
				v.kleur(x, y + o, buiten(x, y))
				continue
			var af: int = maxi(maxi(M.DEUR[0] - 1 - x, x - M.DEUR[2]), M.DEUR[1] - 1 - y)      # de lijst: drie randen
			var t := 6 if af == 0 else 2 if af == 1 else 3 if af < 4 else 4
			if y < M.DEURNIS[1] + 3: t = [2, 3, 5][y - M.DEURNIS[1]]
			v.zet(x, y + o, R.NOOT, t)

const LANTAARNS := [[261, 127], [251, 143], [241, 159]]      ## op de leuning, die schuin naar beneden loopt

static func buiten(x: int, y: int) -> Color:
	var P := Palet
	if y >= 198: return Color("#EFD9BB") if posmod(x - (y - 198) * 2, 24) == 0 or y == 205 else Color("#FFF1D8")      # de stoep, in de zon
	# de leuning: groenblauw, met koperen lantaarns, net als aan de andere kant (plekken/grotetrap)
	var hoog := 128.0 + (264.0 - x) * 1.6                                    # hier loopt de bovenkant van de leuning
	for q: Array in LANTAARNS:
		var l := Vector2(x + 0.5 - q[0], y + 0.5 - q[1])
		if absf(l.x) < 3.0 and absf(l.y) < 4.0: return Color("#FFF4D2") if absf(l.x) < 2.0 and absf(l.y) < 3.0 else Color("#C8794F")
		if absf(l.x) < 1.0 and l.y < -3.0 and l.y > -6.0: return Color("#A85F47")
	if y >= hoog and y < hoog + 3.0: return R.TEAL[3] if y < hoog + 1.5 else R.TEAL[5]
	if y >= hoog + 3.0 and y < hoog + 20.0 and posmod(x, 7) == 0: return R.TEAL[4]
	# de treden: wit, met blauwe ruitjes op de voorkant
	if y >= hoog + 14.0 + maxf(0.0, x - 246.0) * 0.4 or y > 176:
		var k := posmod(y - 176, 8)
		if k < 3: return P.WITHOUT[0]
		return R.BLAUW[3] if absf(posmod(x, 9) - 4.0) + absf(k - 5.0) < 1.6 else P.WITHOUT[1] if k < 7 else P.WITHOUT[2]
	# witte en roze huisjes, het water, en de lucht
	if x < 238 and y > 146 - (4 if x < 230 else 0): return P.DAKPAN[1] if y < 150 - (4 if x < 230 else 0) else P.BLAUW[3] if x in [226, 227, 234, 235] and y in range(155, 159) else P.WITHOUT[0] if x < 230 else P.ROZE[0]
	if y > 142: return P.ZEE[2] if (x + y * 3) % 9 > 1 else P.ZEE[1]
	var wolk := minf(Vector2((x - 234.0) / 8.0, (y - 122.0) / 3.0).length(), Vector2((x - 239.0) / 5.0, (y - 120.0) / 3.6).length())
	if wolk < 1.0 and y < 124: return Color("#FFFDF6")
	return [Color("#A9D2F0"), Color("#BDDDF2"), Color("#D5E6EC"), Color("#F0E8DC")][clampi((y - 108) / 9, 0, 3)]

const PLANKEN := [214, 221, 230, 241, 254, 269, 286, 305, 326, 349, 374]      ## de naden van de vloer: hoe dichterbij, hoe breder

static func _vloer(v: Vel, o: int) -> void:
	for i in PLANKEN.size() - 1:
		var a: int = PLANKEN[i]
		var z: int = PLANKEN[i + 1]
		for y in range(a, mini(z, 360)):
			for x in v.b:
				var lang := 62 + i * 9
				var p := x + int(Ruis.punt(i, 3, 9) * 97.0)
				var nr := p / lang
				var in_ := p % lang
				var r := Ruis.punt(nr, i, 5)
				var t := 2 if r < 0.3 else 1 if r < 0.8 else 0
				if y == a: t += 2
				elif y == a + 1: t -= 1
				elif in_ == 0: t += 2
				elif Ruis.punt(floori((x + nr * 13) / (9.0 + i)), y, 21) < 0.10: t += 1      # een nerf
				v.zet(x, y + o, R.HOUT, t + 1)

## Het kleed: petrol, met een lichte rand, een rij ruitjes, en franje opzij.
static func _kleed(v: Vel, o: int) -> void:
	var q: Array = M.KLEED
	for y in range(q[1], q[3] + 1):
		var t: float = float(y - q[1]) / (q[3] - q[1])
		var l := lerpf(q[0], q[0] - 22.0, t)
		var r := lerpf(q[2], q[2] + 22.0, t)
		for x in range(maxi(0, int(l) - 5), mini(270, int(r) + 6)):
			var opzij := minf(x + 0.5 - l, r - x - 0.5)
			if opzij < 0.0:
				if opzij > -4.0 and y % 3 != 0 and y < q[3]: v.zet(x, y + o, R.STEEN, 2 + int(opzij < -2.0))
				continue
			var hoog: float = minf(y - q[1], q[3] - y) * 1.35
			var rand := minf(opzij, hoog)
			var toon := 3
			var rij: Array = R.PETROL
			if rand < 3.0: toon = 4
			elif rand < 5.0:
				rij = R.STEEN
				toon = 1
			elif rand < 8.0: toon = 4
			elif rand < 17.0:
				var u := x + 0.5 - 139.0 if hoog < opzij else (y + 0.5 - 305.0) * 1.35
				var d := absf(fposmod(u, 14.0) - 7.0) * 0.8 + absf(rand - 12.5)
				if d < 3.6:
					rij = R.LAK if d > 1.6 else R.STEEN
					toon = 2 if d > 1.6 else 1
				else: toon = 4
			elif rand < 19.0:
				rij = R.STEEN
				toon = 1
			else:
				var a := Vector2((x + 0.5 - 139.0) / 26.0, (y + 0.5 - 305.0) / 13.0)      # een grote ster in het midden
				var h := a.angle()
				var ster := a.length() * (1.0 + 0.22 * cos(h * 8.0))
				if ster < 0.42: toon = 2
				elif ster < 0.62:
					rij = R.STEEN
					toon = 1
				elif ster < 1.0:
					rij = R.LAK
					toon = 2
				elif ster < 1.12: toon = 5
			if (x + y * 2) % 5 == 0 and rij == R.PETROL: toon += 1                # geweven
			v.zet(x, y + o, rij, toon)

## Het licht komt van boven en van rechts: onder en links van wat er staat is de vloer donkerder. Midden x, y, en hoe breed en hoog.
const VLEKKEN := [[54, 276, 66, 8], [161, 280, 64, 8], [208, 227, 14, 4]]

static func _schaduwen(v: Vel, o: int) -> void:
	for x in 270: for y in range(M.VLOER, M.VLOER + 5): v.tint(x, y + o, 2 if y < M.VLOER + 2 else 1)      # onder aan de kasten
	for q: Array in VLEKKEN:
		for y in range(maxi(M.VLOER, q[1] - q[3]), q[1] + q[3] + 1):
			for x in range(q[0] - q[2], q[0] + q[2] + 1):
				var af := Vector2((x + 0.5 - q[0]) / float(q[2]), (y + 0.5 - q[1]) / float(q[3])).length()
				if af < 1.0: v.tint(x, y + o, 1 if af > 0.76 else 2)
	for q: Array in [[M.NACHTBORD[0] - 7, M.NACHTBORD[1] - 2, M.NACHTBORD[2] + 2, M.NACHTBORD[3] + 8], [M.GORDIJN[0] - 3, M.GORDIJN[1], M.GORDIJN[2] - 2, M.GORDIJN[3]]]:
		for y in range(q[1], q[3]): for x in range(q[0], q[2]): v.tint(x, y + o, 1)
