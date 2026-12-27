# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De toren van binnen: een ronde muur van blauwe steen, een vloer in ringen, en boven je hoofd de trap van onderen, die om een donker gat heen omhoog draait.
##   Toren.teken() -> Vel          270 bij 480: de bovenste 120 rijen zijn wat er op een lange telefoon nog boven het beeld zit (BOVEN)
##   Toren.licht(x, y) -> float    zoveel trappen onder vol licht; ook voor alles wat er los staat
##   Toren.muur(d, x, y, o)        een steentje van de muur, voor wie zelf een stuk toren tekent (de deur van de lamp). o = zoveel rijen boven rij 0 op dit doek
##   Toren.bord(v, rand, hout, o)  een bord met leeg donker hout. o: {"licht": true} het hout van een bord dat wakker is, "ketting": rij waar het aan hangt
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/trapgat/maten.gd")
const R := preload("res://plekken/trapgat/rijen.gd")
const BOVEN := 120
const HOUTLEEG := Color("#4A3140")
const HOUTLICHT := Color("#5B3A3E")

static func licht(x: int, y: int) -> float:
	var raam := clampf(1.0 - (Vector2(x, y) - Vector2(214, 190)).length() / 210.0, 0.0, 1.0)
	var t := 1.7 - 1.5 * raam
	if y < 116: t += minf(1.8, (116 - y) / 70.0)
	return t

## Voor losse dingen: in halve trappen, anders lopen er stippels over elk plankje; en iets lichter dan de muur, zodat je ziet wat er staat.
static func los(x: int, y: int) -> float: return floorf(licht(x, y) * 2.0) / 2.0 - 0.5
static func hel(_x: int, _y: int) -> float: return 0.0

static func muur(d: Vel, x: int, y: int, o: int) -> void:
	var h := (y - M.OOG) / M.bol(x)
	var rij := floori(h / 13.0)
	var a := asin(clampf((x + 0.5 - 135.0) / 152.0, -1.0, 1.0)) * 128.0 + (12.0 if rij % 2 == 0 else 0.0) + 600.0
	var k := floori(a / 24.0)
	var in_h := h - rij * 13.0
	var in_a := a - k * 24.0
	var t := 3 + (1 if Ruis.heel(k, rij, 17) % 4 == 0 else 0) - (1 if Ruis.heel(k, rij, 5) % 5 == 0 else 0)
	if in_h > 11.9 or in_a < 1.1: t = 6                                          # voeg
	elif in_h < 1.2 or in_a > 22.8: t -= 1
	elif Ruis.punt(x, y, 3) > 0.975: t += 1
	d.zet(x, y + o, R.TOREN, t)

static func teken() -> Vel:
	var d := Vel.new(270, 360 + BOVEN)
	for y in range(-BOVEN, 360): for x in 270:
		if y < M.plafond(x): trap_boven(d, x, y, BOVEN)
		elif y < M.vloer(x): muur(d, x, y, BOVEN)
		else: vloer(d, x, y, BOVEN)
	for x in 270:
		for i in 9: if i < 5 or (x + i) % 2 == 0: d.tint(x, int(M.plafond(x)) + 1 + i + BOVEN, 2 if i < 3 else 1)      # onder de trap is het donker
		for i in 5: d.zet(x, int(M.vloer(x)) - 6 + i + BOVEN, R.TOREN, 5 if i == 0 else 7 if i == 4 else 6)      # een plint
	return d

## De onderkant van de treden, als een waaier om het gat. In het gat draait de trap verder, steeds kleiner en donkerder, tot een heel klein beetje avondlicht in de nok.
static func trap_boven(d: Vel, x: int, y: int, o: int, midden := M.GAT) -> void:
	var p := (Vector2(x + 0.5, y + 0.5) - midden) / M.GATR
	var hoek := fposmod(atan2(p.y, p.x), TAU) / TAU
	var ver := p.length() * (1.0 + 0.16 * hoek)                                  # een slinger, en geen ringen
	var diep := 0
	while ver < 1.0 and diep < 5:
		ver *= 1.62
		diep += 1
	if diep >= 5: return d.zet(x, y + o, R.TOREN, 3 if ver < 0.55 else 6)
	var trede := hoek * 22.0 + diep * 0.5
	var in_t := trede - floorf(trede)
	var t := 5 + diep + (1 if diep > 0 else 0) - (1 if int(trede) % 2 == 0 else 0)
	var rand := 0.10 if diep == 0 else 0.16
	if ver < 1.0 + rand:                                                         # de leuning
		return d.zet(x, y + o, R.LEUNING, 3 + diep + (1 if diep > 0 else 0) + (1 if ver > 1.0 + rand * 0.6 else 0))
	if ver < 1.0 + rand * 1.9: t += 2
	elif in_t < 0.07 / maxf(0.35, minf(ver - 0.6, 2.4)): t += 2
	elif in_t > 0.80: t -= 1
	d.zet(x, y + o, R.TOREN, t)

static func vloer(d: Vel, x: int, y: int, o: int) -> void:
	var p := (Vector2(x + 0.5, y + 0.5) - Vector2(135, 292)) / Vector2(1.0, 0.34)
	var r := p.length()
	var ring := floori(r / 34.0)
	var n := maxi(1, ring * 9)
	var a := fposmod(atan2(p.y, p.x) / TAU + ring * 0.031, 1.0) * n
	var in_a := a - floorf(a)
	var t := 3 + Ruis.heel(floori(a), ring, 23) % 2
	if r - ring * 34.0 < 2.6 or ring > 0 and in_a * TAU * r / n < 1.6: t = 6
	elif Ruis.vlek(x * 0.7, y * 2.0, 5.0, 9) > 0.78: t += 1
	if ring == 0: t = 4 if r > 8.0 else 5
	d.zet(x, y + o, R.TOREN, t)

static func schaduw(x: int, y: int) -> float:
	return maxf(0.0, 1.6 - (y - M.vloer(x)) / 9.0) if y >= M.vloer(x) else 0.0

static func nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 13.0), y, zaad)
	return toon + (1 if n < 0.15 else -1 if n > 0.94 else 0)

static func bord(v: Vel, rand: Rect2i, hout: Rect2i, o := {}) -> void:
	if o.has("ketting"): for x: int in [rand.position.x + 7, rand.end.x - 8]: for y in range(int(o["ketting"]), rand.position.y): v.zet(x, y, R.IJZER, 2 if y % 3 else 5)
	v.blok(rand.position.x, rand.position.y, rand.end.x, rand.end.y, o.get("rij", R.HOUT), func(x: int, y: int) -> int: return nerf(x, y, o.get("toon", 2), 7), {"rond": 2.0})
	for y in range(hout.position.y, hout.end.y): for x in range(hout.position.x, hout.end.x): v.kleur(x, y, HOUTLICHT if o.get("licht", false) else HOUTLEEG)
	for x in range(hout.position.x - 1, hout.end.x + 1): v.zet(x, hout.position.y - 1, R.HOUT, 7)
	for y in range(hout.position.y, hout.end.y): v.zet(hout.position.x - 1, y, R.HOUT, 6)
	if o.get("licht", false):
		for x in range(hout.position.x - 1, hout.end.x + 1): v.kleur(x, hout.end.y, Color("#FFE9A0"))
		for y in range(hout.position.y, hout.end.y): v.kleur(hout.end.x, y, Color("#FFE9A0"))
