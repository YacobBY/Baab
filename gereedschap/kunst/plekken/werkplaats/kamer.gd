# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kamer zelf: drie wanden, de vloer, het kleed, en het licht. In het midden een platte achterwand, zodat de letters op de borden recht staan; links en rechts loopt een
## wand schuin naar ons toe. Alles wordt met rijen en tonen getekend (vel.gd); hoeveel licht er ergens valt zegt licht().
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

const O := Vector2i(136, 112)      ## de pixel van voxel (0, 0, 0); hier staat in beeld niets: de achterwand snijdt die hoek af
const VOET := 160                  ## de rij waar de achterwand de vloer raakt
const LINKS := 40                  ## de achterwand loopt van deze kolom ...
const RECHTS := 232                ## ... tot deze
const BOOG := Vector3(207, 90, 20) ## de opening van de trap: midden, rij waar de boog begint, straal
const DREMPEL := 122               ## tot deze rij is die opening open: daar begint de bovenste tree
const DEUR := Vector2(2, 18)       ## de deur in de rechterwand: van en tot, in voxels vanaf de hoek
const DEURHOOG := 31.0             ## en zo hoog, in voxels, met een ronde bovenkant
const KLEED := Rect2(64, 203, 156, 62)
static var nacht := false          ## dan komt er geen zon door de deur, en is het buiten donker (verhaal 3)

# ------------------------------------------------------------------ waar ben ik

## De rij waar de wand in kolom x de vloer raakt.
static func voet(x: float) -> float:
	return VOET + (LINKS - x) * 0.5 if x < LINKS else VOET + (x - RECHTS) * 0.5 if x > RECHTS else float(VOET)

## Hoe diep binnen de opening van de trap; onder nul = zoveel erbuiten.
static func in_boog(x: float, y: float) -> float:
	return BOOG.z - Vector2(x - BOOG.x, y - BOOG.y).length() if y < BOOG.y else BOOG.z - absf(x - BOOG.x)

## Hetzelfde voor de deur, in voxels.
static func in_deur(x: float, y: float) -> float:
	var a := (x - RECHTS) * 0.5 - (DEUR.x + DEUR.y) * 0.5
	var v := (voet(x) - y) * 0.5
	var half := (DEUR.y - DEUR.x) * 0.5
	return half - Vector2(a, v - DEURHOOG + half).length() if v > DEURHOOG - half else minf(half - absf(a), v + 9.0)

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## Hoeveel trappen onder vol licht: het komt door de deur, van boven bij de trap, en een beetje door het raam. Links achterin is het schemerig.
static func licht(x: int, y: int) -> float:
	if nacht: return 1.4 + 1.1 * _val((x + y * 0.6) / 170.0) + 0.9 * clampf((y - 290.0) / 70.0, 0.0, 1.0)
	var l := 2.3
	l += 0.9 * _val((x + y * 0.6) / 170.0)                                    # de hoek linksboven
	l += 0.7 * clampf((26.0 - y) / 26.0, 0.0, 1.0)                            # onder het plafond
	l -= 0.9 * _om(x, y, Vector2(250, 160), Vector2(80, 70))                  # bij de deur
	l -= 0.9 * _om(x, y, Vector2(206, 96), Vector2(70, 60))                   # bij de trap
	l -= 1.0 * _om(x, y, Vector2(66, 84), Vector2(58, 62))                    # bij het raam
	l -= 0.7 * _om(x, y, Vector2(140, 236), Vector2(130, 66))                 # midden in de kamer
	l += 0.9 * clampf((y - 290.0) / 70.0, 0.0, 1.0)
	return maxf(0.0, l) if y < voet(x + 0.5) else maxf(-1.0, l - 2.4 * zonlicht(x + 0.5, y + 0.5))

## Hoe vol de zon door de open deur hier op de vloer schijnt, 0 tot 1.
static func zonlicht(x: float, y: float) -> float:
	if nacht: return 0.0
	var s := y - O.y
	var d := (x - O.x) * 0.5
	var uit := (s - d) * 0.5                                                  # zo ver van de rechterwand
	var langs := (s + d) * 0.5 - 48.0 + uit * 0.35
	if uit < 0.0 or uit > 46.0: return 0.0
	return clampf(minf(langs - DEUR.x - 0.6, DEUR.y - 0.6 - langs) * 1.2 + 0.5, 0.0, 1.0) * clampf((46.0 - uit) / 24.0, 0.0, 1.0)

# ------------------------------------------------------------------ tekenen

static func teken() -> Vel:
	var v := Vel.new()
	_vloer(v)
	_wanden(v)
	_schaduwen(v)
	_boog(v)
	_deur(v)
	_kleed(v)
	_sporen(v)
	load("res://plekken/werkplaats/spullen.gd").bankje(v)                    # niet met preload: die twee gebruiken deze kamer zelf ook
	load("res://plekken/werkplaats/fornuis.gd").pijp(v)
	return v

## Een beetje rommelig: druppels verf bij de ezel, en een spoor van pootjes, van de rode pot naar de verfkast. Wie zou daar zitten?
static func _sporen(v: Vel) -> void:
	for q: Array in [[60, 181, 4.0, 1.8, R.ROOD], [71, 178, 1.6, 1.0, R.GOUD], [76, 184, 1.4, 0.9, R.BLAUW], [101, 201, 2.0, 1.1, R.BLAUW], [118, 198, 1.4, 0.9, R.TEAL], [82, 197, 1.2, 0.8, R.GOUD], [34, 206, 1.4, 0.9, R.TEAL]]:
		v.ov(q[0], q[1], q[2], q[3], q[4], 2, {"kant": false, "lijn": false, "op": true})
	for i in POOTJES.size(): pootje(v, POOTJES[i].x, POOTJES[i].y, 2 + int(i > 5))

const POOTJES: Array[Vector2i] = [Vector2i(68, 187), Vector2i(77, 192), Vector2i(86, 199), Vector2i(97, 201), Vector2i(107, 199), Vector2i(117, 201), Vector2i(126, 197)]

## Een rood pootafdrukje van een klein poesje.
static func pootje(v: Vel, x: int, y: int, toon: int, rij: Array = R.ROOD) -> void:
	for d: Vector2i in [Vector2i(-1, -2), Vector2i(1, -2), Vector2i(-3, -1), Vector2i(3, -1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(-2, 1), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]: v.zet(x + d.x, y + d.y, rij, toon)

## Blokken natuursteen om de opening van de trap, zoals om de deuren in de stad.
static func _boog(v: Vel) -> void:
	v.vul(Rect2i(176, 58, 60, DREMPEL - 58), R.STEEN, func(x: int, y: int):
		var a := -in_boog(x + 0.5, y + 0.5)
		if a <= 0.0 or a > 6.4 or x >= RECHTS: return null
		if a > 5.4: return 4
		var naad := false
		var t := 0
		if y < BOOG.y:
			var hoek := rad_to_deg(Vector2(x + 0.5 - BOOG.x, BOOG.y - y - 0.5).angle())
			naad = fposmod(hoek, 22.5) / 180.0 * PI * (BOOG.z + a) < 1.0
			t = [0, 1, 0, 1, 1, 0, 1, 0][clampi(int(hoek / 22.5), 0, 7)]
		else:
			naad = posmod(y - int(BOOG.y), 11) == 10
			t = (y - int(BOOG.y)) / 11 % 2
		return 3 if naad else 3 if a < 1.0 else t)

# ------------------------------------------------------------------ de deur naar het plein

const DIK := 3.0                   ## zo dik is de muur, in voxels

static func _deur(v: Vel) -> void:
	for x in range(RECHTS, v.b):
		for y in range(90, ceili(voet(x + 0.5)) + 1):
			var hier := in_deur(x + 0.5, y + 0.5)
			if y >= voet(x + 0.5): continue
			if hier <= 0.0:
				if hier > -2.6: v.zet(x, y, R.DEUR, 4 if hier < -2.1 or hier > -0.5 else 2 if hier < -1.0 else 1)
				continue
			# je kijkt schuin door de muur heen: naar de hoek toe en omlaag
			var d := 0.0
			while d < DIK and in_deur(x + 0.5 - d * 2.0, y + 0.5 + d) > 0.0 and y + 0.5 + d * 2.0 < voet(x + 0.5): d += 0.5
			if d < DIK: v.zet(x, y, R.STEEN, -1 if y + 0.5 + d * 2.0 >= voet(x + 0.5) else 0)
			else: v.kleur(x, y, _plein(x, y) if not nacht else _plein_nacht(x, y))

## Wat je door de deur ziet: het plein in de zon, met de fontein.
static func _plein(x: int, y: int) -> Color:
	var P := Palet
	var grond := 141.0 + (x - 250.0) * 0.12
	# de fontein: een ronde bak met blauwe en witte tegeltjes, en een straaltje
	var u := (x + 0.5 - 257.0)
	var rand := sqrt(maxf(0.0, 1.0 - u * u / 121.0))
	if absf(u) < 11.0:
		if y > 146.0 - rand * 3.4 and y < 146.0 + rand * 3.4: return P.WATER[1] if int(u * 0.7 + y) % 4 else P.WATER[0] if absf(u) < 9.0 and y < 146.0 + rand * 2.2 else P.WITHOUT[1]
		if y >= 146.0 + rand * 3.4 and y < 153.0 + rand * 3.4: return P.WITHOUT[1] if y < 147.4 + rand * 3.4 else P.BLAUW[2] if (int(u + 40.0) / 3 + y / 3) % 2 else P.WITHOUT[0]
	if absf(u) < 1.0 and y > 133 and y < 146: return P.WATER[0]
	if absf(u) < 4.0 and y > 131.0 + absf(u) * 1.1 and y < 134.0 + absf(u) * 1.8: return P.WATER[0]
	if y < grond:
		var top := 112.0 + (x - 250.0) * 0.5
		if y < top - 3.0: return Color("#BFE2F5") if y > 104 else Color("#A9D6F2")
		if y < top: return P.WITHOUT[0]
		var cipres := Vector2((x + 0.5 - 244.0) / 4.4, (y + 0.5 - 134.0) / (17.0 if y < 134 else 9.0)).length()
		if cipres < 1.0: return P.LOOF[5] if cipres > 0.84 and x < 244 else P.LOOF[4] if (x * 2 + y) % 5 < 2 or x < 243 else P.LOOF[3]
		return P.ROZE[0].lerp(P.PLEISTER[1], 0.5) if y < grond - 3.0 else P.PLEISTER[2]
	var s := y + 0.5 - 130.0
	var dd := (x + 0.5 - 250.0) * 0.5
	var naad := fposmod((s + dd) * 0.5, 7.0) < 0.6 or fposmod((s - dd) * 0.5, 7.0) < 0.6
	return Color("#EBD9B8") if naad else Color("#FFF3D6")

## Hetzelfde in de nacht: een donkere lucht met een ster, en het plein in het maanlicht.
static func _plein_nacht(x: int, y: int) -> Color:
	if y < 112.0 + (x - 250.0) * 0.5 - 3.0: return Color("#F4F1E2") if Vector2i(x, y) in [Vector2i(256, 104), Vector2i(262, 98), Vector2i(247, 101)] else Color("#3A4C96") if y > 104 else Color("#303F86")
	return _plein(x, y).lerp(Color("#3C4C94"), 0.62)

## De wand boven het beeld, tot aan de zoldering, met de pijp van het fornuis: een doek van `hoog` rijen, waarvan de onderste tegen rij 0 ligt.
const ZOLDER := -46                ## de rij waar de zoldering begint, boven de achterwand
static func teken_boven(hoog: int) -> Vel:
	var v := Vel.new(270, hoog)
	for x in v.b: for y in range(-hoog, 0):
		var af := ZOLDER - (voet(x + 0.5) - VOET) - y                             # zo ver boven de rand van de zoldering
		if af <= -5.0: v.zet(x, y + hoog, R.MUUR, _wandtoon(x, y))
		elif af <= 0.0: v.zet(x, y + hoog, R.HOUT, 3 if af > -1.2 else 1 if af < -4.0 else 2)      # een lijst, net als de plint
		else: v.zet(x, y + hoog, R.HOUT, 3 if fposmod(af, 11.0) < 1.0 else 2)      # planken
	load("res://plekken/werkplaats/fornuis.gd").pijp_boven(v, hoog)
	return v

static func _kant(x: int) -> int: return 0 if x < LINKS else 1 if x < RECHTS else 2

## Hoe licht de kale wand daar is: hier en daar een veeg, en in de hoeken wat donkerder.
static func _wandtoon(x: int, y: int) -> int:
	var kant := _kant(x)
	var t := [1, 0, 1][kant] as int
	var veeg := Ruis.punt(floori((x + y * 3) / 7.0), y, 11)
	if veeg < 0.03: t += 1
	elif veeg > 0.985: t -= 1
	return t + int(kant == 2) + int((kant == 0 and x > LINKS - 3) or (kant == 1 and (x < LINKS + 2 or x > RECHTS - 3)) or (kant == 2 and x < RECHTS + 1))

static func _wanden(v: Vel) -> void:
	for x in v.b:
		var onder := voet(x + 0.5)
		var kant := _kant(x)
		for y in ceili(onder):
			var hoog := onder - y
			if kant == 1 and in_boog(x + 0.5, y + 0.5) > 0.0 and y < DREMPEL: continue
			var t := [1, 0, 1][kant] as int
			var veeg := Ruis.punt(floori((x + y * 3) / 7.0), y, 11)
			if veeg < 0.03: t += 1
			elif veeg > 0.985: t -= 1
			var rij: Array = R.MUUR
			if hoog < 5.0:                                                    # de plint
				rij = R.HOUT
				t = 3 if hoog < 1.2 else 1 if hoog > 4.0 else 2
			elif hoog < 38.0: t += 1
			elif hoog < 46.0:                                                 # een rand van tegeltjes: blauwe ruitjes op wit
				var u := posmod(x, 8)
				var w := int(hoog - 38.0)
				rij = R.STEEN
				t = 0
				if u == 0 or w in [0, 7]: t = 3
				elif absf(u - 4.0) + absf(w - 3.5) < 2.8:
					rij = R.BLAUW
					t = 2
			if kant == 2: t += 1
			if (kant == 0 and x > LINKS - 3) or (kant == 1 and (x < LINKS + 2 or x > RECHTS - 3)) or (kant == 2 and x < RECHTS + 1): t += 1      # de hoeken
			v.zet(x, y, rij, t)

static func _vloer(v: Vel) -> void:
	for y in range(VOET - 4, v.h):
		for x in v.b:
			var s := y + 0.5 - O.y
			var d := (x + 0.5 - O.x) * 0.5
			var p := Vector2(s + d, s - d) * 0.5
			var ix := floori(p.x / 10.0)
			var iz := floori(p.y / 10.0)
			var f := Vector2(fposmod(p.x, 10.0), fposmod(p.y, 10.0))
			var t := 1
			var r := Ruis.punt(ix, iz, 5)
			if r < 0.16: t = 2
			if f.x < 0.5 or f.y < 0.5: t = 2 if r >= 0.16 else 3                 # de voeg
			elif f.x < 1.0 or f.y < 1.0: t -= 1                                  # het randje dat licht vangt
			v.zet(x, y, R.VLOERTEGEL, t)

## Een gevlochten kleed, rond en blauw, met een lichte rand.
static func _kleed(v: Vel) -> void:
	var m := KLEED.get_center()
	var straal := KLEED.size * 0.5
	for y in range(int(KLEED.position.y) - 2, int(KLEED.end.y) + 4):
		for x in range(int(KLEED.position.x) - 5, int(KLEED.end.x) + 4):
			var q := Vector2((x + 0.5 - m.x) / straal.x, (y + 0.5 - m.y) / straal.y)
			var af := (1.0 - q.length()) * 12.0
			if af <= 0.0:
				if Vector2((x + 3.0 - m.x) / straal.x, (y - 1.5 - m.y) / straal.y).length() < 1.0: v.tint(x, y, 1)      # het ligt een beetje op
				continue
			var ring := int(af)
			var vlecht := fposmod(q.angle() / TAU * (72.0 - ring * 5.0) + (0.5 if ring % 2 else 0.0), 1.0)
			var rij: Array = R.STEEN if ring in [2, 6] else R.BLAUW
			var t: int = [3, 3, 0, 2, 2, 2, 0, 1, 1, 1, 1, 1][mini(ring, 11)]
			if vlecht < 0.14 and ring not in [2, 6]: t += 1
			if fposmod(af, 1.0) < 0.16: t += 1
			v.zet(x, y, rij, t)

# ------------------------------------------------------------------ schaduw

## Het licht komt van rechtsboven, dus alles wat er staat of hangt maakt links onder zich de vloer of de muur wat donkerder.
static func _schaduwen(v: Vel) -> void:
	for q: Array in VLEKKEN:
		for y in range(q[1] - q[3], q[1] + q[3] + 1):
			for x in range(q[0] - q[2], q[0] + q[2] + 1):
				var af := Vector2((x + 0.5 - q[0]) / float(q[2]), (y + 0.5 - q[1]) / float(q[3])).length()
				if af < 1.0 and y >= voet(x + 0.5): v.tint(x, y, 1 if af > 0.72 else 2)
	for q: Array in HANGT:
		for y in range(q[1], q[3]): for x in range(q[0], q[2]): if y < voet(x + 0.5) - 1.0: v.tint(x, y, 1)

## Op de vloer: midden x, y, en hoe breed en hoog. Aan de muur: links, boven, rechts, onder.
const VLEKKEN := [[22, 197, 32, 7], [62, 169, 22, 5], [90, 194, 9, 3], [124, 194, 9, 3], [108, 187, 8, 3], [148, 177, 26, 5], [241, 231, 24, 7]]
const HANGT := [[39, 11, 88, 44], [86, 11, 134, 38], [83, 42, 134, 70], [79, 72, 138, 105], [139, 12, 177, 39], [136, 42, 178, 77], [138, 79, 175, 109], [182, 21, 225, 58],
	[1, 0, 6, 150], [12, 69, 50, 106], [134, 111, 178, 160], [48, 141, 84, 160], [49, 50, 79, 108]]

# ------------------------------------------------------------------ stofjes

const STOF := Vector2i(214, 212)

## Stofjes die in het zonlicht bij de deur zweven. Acht beeldjes, rond.
static func stofjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(96, 96, false, Image.FORMAT_RGBA8)
	for i in 13:
		var t := TAU * (k / 8.0 + Ruis.punt(i, 1, 41))
		var q := Vector2(8 + 80 * Ruis.punt(i, 2, 41) + sin(t) * 2.4, 8 + 80 * Ruis.punt(i, 3, 41) + cos(t * (1 if i % 2 else -1)) * 3.2).floor()
		var fel := 0.5 + 0.5 * sin(t + i)
		if fel > 0.18: img.set_pixelv(q, Color(Palet.LICHT.lerp(Color.WHITE, 0.4), 0.35 + 0.5 * snappedf(fel, 0.25)))
	return Art.Plaat.new(img, -48, -96)
