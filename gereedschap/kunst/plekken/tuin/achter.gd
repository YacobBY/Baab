# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in de tuin nooit verandert, recht van voren: boomtoppen achter de muur, de muur zelf met zijn dekpannen, de poort naar de heuvel, de strook aarde, en het gras.
##   Achter.teken(schaduw) -> Image      schaduw(x, y) -> 0 tot 1: hoeveel er een schaduw op de grond ligt. Waar lucht is, is het plaatje doorzichtig
const Doek := preload("res://beeld1/doek.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Groen := preload("res://beeld1/groen.gd")
const Ruis := preload("res://kern/ruis.gd")
const R := preload("res://plekken/tuin/rijen.gd")
const Licht := preload("res://plekken/tuin/licht.gd")
const Maat := preload("res://plekken/tuin/maten.gd")

const B := 270
const H := 360
const MUUR := Maat.MUUR                ## hier begint de muur, onder zijn dekpannen; bij de poort is hij hoger
const POORTMUUR := 214                 ## vanaf deze kolom
const POORTTOP := 113
const POORT := Vector3(240, 150, 16)   ## de opening: midden, de rij waar de boog begint, straal
const DREMPEL := 199
const STROOK := [176, 197, 60, 222]    ## de aarde achter het hekje: van en tot welke rij, van en tot welke kolom

static func in_poort(x: float, y: float) -> float: return POORT.z - Vector2(x - POORT.x, y - POORT.y).length() if y < POORT.y else POORT.z - absf(x - POORT.x)

static func teken(schaduw: Callable) -> Image:
	var v := Vel.new()
	_boomtoppen(v)
	_muur(v)
	_poort(v)
	_gras(v)
	_pad(v)
	_aarde(v)
	_stapstenen(v)
	_klein_groen(v)
	return v.klaar(func(x: int, y: int) -> float: return Licht.grond(x, y) + 2.0 * clampf(schaduw.call(x, y), 0.0, 1.0))

# ------------------------------------------------------------------ achter de muur

static func _boomtoppen(v: Vel) -> void:
	for q: Array in [[[[196, 128, 22, 16], [180, 132, 16, 12], [212, 126, 14, 13]], 5, 1], [[[104, 134, 18, 11], [90, 132, 14, 13]], 8, 1], [[[70, 130, 22, 20], [52, 126, 18, 18]], 11, 0]]:
		Groen.bos(v, q[0], Groen.BLAD, R.VER, {"zaad": q[1], "toon": q[2], "vol": true, "stap": 4.0, "steil": 1.6})
	for q: Array in [[168, 90, 5.0], [177, 100, 4.4]]:                      # twee cipressen
		for y in range(q[1], 134):
			var half: float = q[2] * minf(1.0, 0.16 + (y - q[1]) / 44.0 * 1.5)
			for x in range(floori(q[0] - half), ceili(q[0] + half)):
				var u: float = (x + 0.5 - q[0]) / half
				if absf(u) + 0.35 * Ruis.punt(x, y / 2, 5) > 1.0: continue
				v.zet(x, y, R.VER, (2 if u > 0.2 else 4) + int(Ruis.punt(x, y / 3, 9) < 0.25))

# ------------------------------------------------------------------ de muur

static func _top(x: int) -> int: return POORTTOP if x >= POORTMUUR else MUUR

static func _muur(v: Vel) -> void:
	for x in B:
		for y in range(_top(x) + 5, Maat.GROND + 2):
			var j := y - _top(x) - 5
			var t := 1
			var veeg := Ruis.punt(floori((x + y * 3) / 8.0), y, 11)
			if veeg < 0.05: t = 2
			elif veeg > 0.97: t = 0
			if j < 3: t += 2                                            # de schaduw van de dekpannen
			elif j < 5: t += 1
			if Ruis.vlek(x, y * 1.5, 26.0, 4) < 0.24 and (x < 60 or x > POORTMUUR): t += 1      # achter de planten blijft de muur egaal
			if x >= POORTMUUR and x < POORTMUUR + 2: t -= 1                 # de hoek waar hij hoger wordt
			elif x < POORTMUUR and x > POORTMUUR - 9 and y < 172: t += 1       # en de schaduw daarvan
			v.zet(x, y, R.MUUR, t)
	for k in range(-1, 28): _pan(v, k * 10 + 4, MUUR, 0, POORTMUUR)
	for k in range(0, 8): _pan(v, POORTMUUR + 1 + k * 10, POORTTOP, POORTMUUR - 4, B)

## Een dekpan, van voren: een ronde kop, met een schaduw eronder.
static func _pan(v: Vel, m: int, onder: int, van: int, tot: int) -> void:
	for y in range(onder - 4, onder + 6):
		for x in range(m - 5, m + 5):
			if x < van or x >= tot: continue
			var u := x - m + 0.5
			if y < onder - 3 + absf(u) * 0.42 or Vector2(u, maxf(0.0, y - onder + 0.5) * 0.95).length() > 5.0: continue
			var rand := Vector2(u, maxf(0.0, y + 0.5 - onder + 0.5) * 0.95 + 1.0).length() > 5.0 or absf(u) > 4.2
			v.zet(x, y, R.DAK, 5 if rand else 0 if y == onder - 3 + ceili(absf(u) * 0.42) else (1 if u > 0.0 else 2) + int(y > onder + 2))

# ------------------------------------------------------------------ de poort naar de heuvel

static func _poort(v: Vel) -> void:
	# natuursteen eromheen, zoals om elke deur in de stad
	for y in range(118, DREMPEL + 3):
		for x in range(216, 264):
			var a := -in_poort(x + 0.5, y + 0.5)
			if a <= 0.0 or a > 6.0: continue
			var naad := false
			var t := 0
			if y < POORT.y:
				var hoek := rad_to_deg(Vector2(x + 0.5 - POORT.x, POORT.y - y - 0.5).angle())
				naad = fposmod(hoek, 25.7) / 180.0 * PI * (POORT.z + a) < 1.0
				t = [0, 1, 0, 1, 0, 1, 0][clampi(int(hoek / 25.7), 0, 6)]
			else:
				naad = posmod(y - int(POORT.y), 11) == 10
				t = ((y - int(POORT.y)) / 11 + int(x > POORT.x)) % 2
			v.zet(x, y, R.STEEN, 4 if a > 5.0 else 3 if naad else 4 if a < 1.0 and x > POORT.x else 2 if a < 1.0 else t)
	for y in range(134, DREMPEL + 3):
		for x in range(224, 256):
			var a := in_poort(x + 0.5, y + 0.5)
			if a <= 0.0: continue
			if a < 3.0 and x < POORT.x: v.zet(x, y, R.STEEN, 0 if a > 1.0 else 1)       # de dikte van de muur, in de zon
			elif a < 2.0: v.zet(x, y, R.STEEN, 5)
			else: _heuvel(v, x, y)
	_deur(v)

## Wat je door de poort ziet: de lucht, de zee ver beneden, en het pad naar de stad.
static func _heuvel(v: Vel, x: int, y: int) -> void:
	if y < 164: v.kleur(x, y, R.LUCHT[clampi(Doek.trap(1.0 + (y - 134) / 7.0, x, y), 0, 6)])
	elif y < 173: v.zet(x, y, R.ZEE, 0 if Ruis.punt(x / 3, y, 4) > 0.86 else 1 if y == 164 else 2)
	else:
		var kam := 173.0 + 3.0 * sin((x - 224) * 0.16)
		var midden := 240.0 + 5.0 * sin((y - 173) * 0.12) - (y - 199) * 0.12
		var half := 2.0 + (y - 173) * 0.42
		if y < kam: v.zet(x, y, R.ZEE, 2)
		elif absf(x + 0.5 - midden) < half: v.zet(x, y, R.VLOER, 0 if absf(x + 0.5 - midden) < half - 1.0 else 2)
		else: v.zet(x, y, R.GRAS, 1 if Ruis.punt(x / 2, y, 7) > 0.22 else 2)

## De groene deur staat open, naar ons toe: je ziet hem bijna van opzij, tot de rand van het beeld.
static func _deur(v: Vel) -> void:
	for x in range(256, B):
		var u := (x + 0.5 - 256.0) / 14.0                                  # 0 bij het scharnier, 1 aan de rand van het beeld
		var top := POORT.y - 14.0 * sqrt(maxf(0.0, 1.0 - pow(1.0 - u * 0.62, 2.0))) - u * 5.0
		var onder := DREMPEL + 1.0 + u * 9.0
		for y in range(floori(top), ceili(onder)):
			var w := (y - top) / (onder - top)
			var plank := x in [260, 265]
			var t := 2 if plank else 1
			if y < top + 1.0: t = 0
			elif x == 256: t = 4
			elif y > onder - 1.4: t = 5
			if absf(w - 0.30) < 0.030 or absf(w - 0.78) < 0.030: v.zet(x, y, R.IJZER, 3 if absf(w - 0.30) < 0.012 or absf(w - 0.78) < 0.012 else 5)      # de scharnieren
			else: v.zet(x, y, R.DEURGROEN, t + 1)

# ------------------------------------------------------------------ de grond

static func _gras(v: Vel) -> void:
	for y in range(Maat.GROND, H):
		var ver := clampf((y - Maat.GROND) / 130.0, 0.0, 1.0)
		for x in B:
			var t := 1
			var w := Ruis.wolk(x, y * 2.2, 34.0, 6)
			if w < 0.36: t = 2
			elif w > 0.66: t = 0
			if y < Maat.GROND + 4: t += 2 if y < Maat.GROND + 2 else 1
			v.zet(x, y, R.GRAS, t)
		for i in int(8 + 5 * ver):                                       # sprietjes, naar voren toe groter
			var x := Ruis.heel(i, y, 31) % B
			if Ruis.punt(i, y, 32) > 0.5: continue
			var s: Array = [[[0, 0], [1, -1], [3, 0], [2, -1]], [[0, 0], [0, -1], [2, 0]], [[0, 0], [1, -1], [1, -2], [3, -1], [3, 0]]][Ruis.heel(i, y, 33) % (2 if ver < 0.35 else 3)]
			for q: Array in s: v.tint(x + q[0], y + q[1], 1)
			if ver > 0.2: v.tint(x + 1, y, -1)

static func _aarde(v: Vel) -> void:
	for y in range(STROOK[0], STROOK[1]):
		for x in range(STROOK[2], STROOK[3]):
			var rand: float = STROOK[0] + 2.0 + 1.8 * sin(x * 0.31) + 1.2 * sin(x * 0.13 + 2.0)
			if y < rand: continue
			var t := 2
			if y < rand + 1.0: t = 1
			var kluit := Ruis.punt(x / 3, y / 2, 14)
			if kluit < 0.22: t += 1
			elif kluit > 0.84: t -= 1
			v.zet(x, y, R.AARDE, t)

## Het zandpad van de poort naar voren: [rij, midden, half zo breed]. Naast het bloembed is het breed en licht: daar hangt een plant voor, en groen op groen zie je slecht.
const PAD := [[196, 240, 15], [206, 235, 16], [214, 222, 21], [224, 208, 24], [240, 203, 24], [256, 203, 23], [270, 201, 22], [282, 196, 21], [292, 188, 19], [299, 178, 13], [303, 172, 5]]
static func _pad(v: Vel) -> void:
	for i in PAD.size() - 1:
		for y in range(PAD[i][0], PAD[i + 1][0]):
			var q: float = (y - PAD[i][0]) / float(PAD[i + 1][0] - PAD[i][0])
			var m := lerpf(PAD[i][1], PAD[i + 1][1], q)
			var half := lerpf(PAD[i][2], PAD[i + 1][2], q)
			for x in range(floori(m - half - 5.0), ceili(m + half + 5.0)):
				var rand := half - absf(x + 0.5 - m) + 3.6 * (Ruis.vlek(x * 1.2, y * 2.0, 6.0, 18) - 0.5) - 1.6 * Ruis.punt(x / 2, y, 19)
				if rand < 0.0: continue
				var t := 0 if rand > 2.0 else 1
				if rand < 0.9: t = 3
				elif Ruis.vlek(x, y * 2.6, 13.0, 20) < 0.32: t += 1
				if Ruis.punt(x / 2, y, 23) < 0.035: t += 1
				v.zet(x, y, R.VLOER, t - 1)

## En vandaar platte stenen in het gras, voor het bed langs. Ze houden op bij de klimop.
const STENEN := [[150, 304, 17, 5.8], [112, 306, 17, 5.8], [76, 298, 16, 5.4], [65, 281, 14, 5.0], [63, 265, 12, 4.4]]
static func _stapstenen(v: Vel) -> void:
	for i in STENEN.size():
		var s: Array = STENEN[i]
		var in_ := func(x: float, y: float) -> float:
			var q := Vector2((x - s[0]) / s[2], (y - s[1]) / s[3]).abs()
			return pow(pow(q.x, 2.5) + pow(q.y, 2.5), 0.4) + 0.05 * sin((x - s[0]) * 0.33 + i * 1.7)      # tussen rond en een blokje in
		for y in range(floori(s[1] - s[3] * 1.4), ceili(s[1] + s[3] * 1.4) + 2):
			for x in range(floori(s[0] - s[2] * 1.3), ceili(s[0] + s[2] * 1.3)):
				var a: float = in_.call(x + 0.5, y + 0.5)
				if a < 1.0:
					var t: int = [1, 0, 1, 2][i % 4] + int(Ruis.vlek(x, y * 2.0, 6.0, 40 + i) < 0.28)
					if in_.call(x + 0.5, y - 0.5) >= 1.0 or in_.call(x + 1.5, y + 0.5) >= 1.0: t -= 1
					elif in_.call(x + 0.5, y + 1.5) >= 1.0 or in_.call(x - 0.5, y + 0.5) >= 1.0: t += 2
					v.zet(x, y, R.KEI, t)
				elif in_.call(x + 0.5, y - 0.5) < 1.0 or in_.call(x + 1.5, y - 0.5) < 1.0: v.tint(x, y, 2)       # een randje schaduw in het gras

## Polletjes onder aan de muur, en hier en daar een plukje blad in het gras. Geen bloemetjes met een licht hartje: een los stipje lijkt hier een lichtje.
static func _klein_groen(v: Vel) -> void:
	for i in 34:
		var x := Ruis.heel(i, 2, 51) % B
		if x > 222 and x < 258: continue
		for k in 3 + Ruis.heel(i, 3, 51) % 3:
			var hoog := 2 + Ruis.heel(i, k, 52) % 4
			for j in hoog: v.zet(x + k * 2 - 3 + (j if (k + i) % 2 else 0) / 3, Maat.GROND + 2 - j, R.GRAS, 3 - int(j > hoog - 2) * 2)
	# vooraan in de hoeken een bos hortensia's, onder de rij waar iedereen staat: op een lange telefoon is dat te zien
	for q: Array in [[[[4, 360, 24, 20], [24, 366, 18, 16]], 61, R.BLOEM], [[[266, 362, 24, 19], [246, 368, 17, 15]], 64, R.LILA]]:
		Groen.bos(v, q[0], Groen.BLAD, R.GROEN, {"zaad": q[1], "toon": 1, "vol": true})
		Groen.bos(v, q[0], Groen.BLOEM, q[2], {"zaad": q[1] + 20, "stap": 4.4, "kaal": 0.40, "steil": 2.0, "krimp": 0.06})
	for q: Array in [[252, 232, 5], [52, 340, 7], [206, 342, 7], [118, 346, 8], [168, 336, 7], [84, 352, 8], [10, 322, 6], [262, 300, 6]]:
		for k in q[2]:
			var u: float = (k - q[2] / 2.0 + 0.5) / (q[2] / 2.0)
			for j in 6 - int(absf(u) * 3.0): v.zet(roundi(q[0] + u * (4.0 + j * 0.8)), q[1] - j, R.GRAS, 4 - mini(3, j))
