# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er aan de wanden hangt: de acht borden, het raam, en een plank met oude bordjes. Het hout van een bord is leeg en een kleur: het spel tekent de letters erop. Aan de lijst zie je
## wat er straks op staat (een boek, de zee, een boot, een kopje, een lamp, een bed, een rivier, een winkel), dus elk bord hoort bij een woord: dat staat in
## spel/plekken/werkplaats/werkplaats.json. Verschuif je hier een bord, verander het daar ook (test_werkplaats.gd vergelijkt ze).
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Kamer := preload("kamer.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

const LEEG: Color = Palet.HOUT[6]            ## dezelfde kleur als de borden op de kade
## nummer -> [links, boven, rechts, onder] van het lege hout, en hoeveel het bord omlaag loopt per pixel naar rechts
const BORDEN := {
	1: [92, 11, 132, 31, 0.0], 2: [145, 11, 175, 32, 0.05], 3: [142, 40, 176, 68, 0.0], 4: [89, 41, 132, 63, -0.045],
	5: [86, 73, 134, 98, 0.0], 6: [46, 13, 83, 35, 0.0], 7: [145, 79, 172, 102, -0.055], 8: [189, 27, 223, 52, 0.0]}

static func voetpunt(nr: int) -> Vector2i: return Vector2i((BORDEN[nr][0] + BORDEN[nr][2]) / 2, BORDEN[nr][3])

static func bord(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 1)
	var q: Array = BORDEN[nr]
	var v := Vel.new()
	var f: Callable = [_boek, _zee, _boot, _kopje, _lamp, _bed, _rivier, _winkel][nr - 1]
	f.call(v, float(q[0]), float(q[1]), float(q[2]), float(q[3]))
	for y in range(int(q[1]) - 1, int(q[3]) + 1):                             # het hout ligt iets dieper dan de lijst
		for x in range(int(q[0]) - 1, int(q[2]) + 1):
			if x < q[0] or x >= q[2] or y < q[1] or y >= q[3]: v.zet(x, y, R.BORD, 6 if y < q[1] or x >= q[2] else 3)
			else: v.kleur(x, y, LEEG)
	return _scheef(v.plaat(voetpunt(nr), Kamer.licht), q[4])

## Hangt het bord scheef, dan schuift elke kolom een stukje, net als de letters (Opschrift).
static func _scheef(pl: Art.Plaat, helling: float) -> Art.Plaat:
	if helling == 0.0: return pl
	var b := pl.img.get_width()
	var ruim := ceili(absf(helling) * b) + 1
	var uit := Image.create_empty(b, pl.img.get_height() + ruim * 2, false, Image.FORMAT_RGBA8)
	for x in b: uit.blit_rect(pl.img, Rect2i(x, 0, 1, pl.img.get_height()), Vector2i(x, ruim + roundi((x + pl.dx) * helling)))
	var r := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(r), pl.dx + r.position.x, pl.dy - ruim + r.position.y)

static func _boek(v: Vel, l: float, t: float, r: float, o: float) -> void:
	v.blok(l - 3, t - 3, r + 4, o + 3, R.TEAL, 3, {"rond": 1.0})
	for y in range(int(t) - 1, int(o) + 2): v.zet(int(l) - 3, y, R.STEEN, 0 if y % 2 else 2)      # de bladzijden
	for x in range(int(l) - 3, int(r) + 1): v.zet(x, int(o) + 1, R.STEEN, 1 if x % 9 else 2)
	for y: float in [t + 2, o - 4]: v.blok(r + 1, y, r + 4, y + 2, R.GOUD, 2, {"lijn": false, "kant": false})
	v.vh([[l + 6, o + 2], [l + 10, o + 2], [l + 10, o + 7], [l + 8, o + 5], [l + 6, o + 7]], R.ROOD, 3, {"kant": false})
	v.omlijn(6)

static func _zee(v: Vel, l: float, t: float, r: float, o: float) -> void:
	v.blok(l - 3, t - 2, r + 3, o + 3, R.BLAUW, 4, {"rond": 1.0})
	for x in range(int(l) - 2, int(r) + 2): if posmod(x, 10) < 4: v.zet(x, int(o) + 1, R.BLAUW, 2)
	for x in range(int(l) - 3, int(r) + 3):                                   # golfjes langs de bovenkant, met schuim
		var hoog: int = [2, 3, 5, 5, 5, 4, 3, 2, 2][posmod(x - int(l) + 3, 9)]
		for y in hoog: v.zet(x, int(t) - 2 - y, R.STEEN if y >= hoog - 2 else R.BLAUW, -1 if y == hoog - 1 else 0 if y == hoog - 2 else 3)
	v.omlijn(6)

static func _boot(v: Vel, l: float, t: float, r: float, o: float) -> void:
	v.blok(l - 3, t - 3, r + 3, o + 1, R.HOUT, 3, {"rond": 1.0})
	v.vh([[l - 5, o - 7], [l - 2, o - 2], [r + 2, o - 2], [r + 5, o - 7], [r + 4, o + 1], [r - 1, o + 5], [l + 1, o + 5], [l - 4, o + 1]], R.LAK, 3)
	v.st([[l - 4, o - 4], [l, o + 1.4], [r, o + 1.4], [r + 4, o - 4]], 1.3, R.STEEN, 1, {"kant": false, "op": true})
	v.omlijn(6)

static func _kopje(v: Vel, l: float, t: float, r: float, o: float) -> void:
	for y in range(int(t) - 1, int(o) + 3): for x in range(int(l) - 11, int(l) - 1):      # het oor
		var d := Vector2((x + 0.5 - l + 2.5) / 7.0, (y + 0.5 - (t + o) * 0.5) / 7.4).length()
		if d < 1.0 and d > 0.56: v.zet(x, y, R.STEEN, 1 if y < (t + o) * 0.5 else 3)
	v.vh([[l - 3, t - 3], [r + 3, t - 3], [r + 3, o - 2], [r - 1, o + 3], [l + 1, o + 3], [l - 3, o - 2]], R.STEEN, 1)
	for x in range(int(l) - 2, int(r) + 2): v.zet(x, int(t) - 2, R.BLAUW, 3)
	for x in range(int(l) + 2, int(r) - 1): if posmod(x, 6) < 2: v.zet(x, int(o) + 1, R.BLAUW, 3)
	v.omlijn(5)

static func _lamp(v: Vel, l: float, t: float, r: float, o: float) -> void:
	v.blok(l - 4, t - 4, r + 4, o + 4, R.ROOD, 2, {"rond": 2.0})
	for i in 9: for y: float in [t - 2, o + 2]: _lampje(v, lerpf(l - 2, r + 2, i / 8.0), y)      # lampjes rondom
	for i in range(1, 4): for x: float in [l - 2, r + 2]: _lampje(v, x, lerpf(t - 2, o + 2, i / 4.0))
	v.omlijn(6)

static func _lampje(v: Vel, x: float, y: float) -> void:
	for q: Array in [[-1, -1, 1], [0, -1, 0], [-1, 0, 3], [0, 0, 2]]: v.zet(roundi(x) + q[0], roundi(y) + q[1], R.GOUD, q[2])

static func _bed(v: Vel, l: float, t: float, r: float, o: float) -> void:
	for x: float in [l - 4, r + 1]:
		v.blok(x, t - 4, x + 3, o + 6, R.HOUT, 4)
		v.ov(x + 1.5, t - 5, 2.4, 2.4, R.HOUT, 3, {"bol": true})
	v.blok(l - 1, t - 3, r + 1, t, R.HOUT, 3, {"lijn": false})
	for x in range(int(l) - 1, int(r) + 1):                                   # een lappendeken
		for y in 4:
			var lap := (x - int(l) + 1) / 5
			v.zet(x, int(o) + y, [R.ROOD, R.STEEN, R.BLAUW, R.GOUD, R.TEAL][lap % 5], ([2, 0, 2, 1, 2][lap % 5] as int) + (1 if y == 3 or (x - int(l) + 1) % 5 == 4 else 0))
	v.omlijn(6)

static func _rivier(v: Vel, l: float, t: float, r: float, o: float) -> void:
	v.blok(l - 4, t - 4, r + 4, o + 4, R.STEEN, 1, {"rond": 3.0})
	var om := [[l - 2, t - 2], [r + 2, t - 2], [r + 2, o + 2], [l - 2, o + 2], [l - 2, t - 2]]
	for y in range(int(t) - 4, int(o) + 4):                                   # het water loopt om het bord heen
		for x in range(int(l) - 4, int(r) + 4):
			if Vel.tot_lijn(Vector2(x + 0.5, y + 0.5), om) < 1.6: v.zet(x, y, R.BLAUW, 3 if posmod(x + y, 8) > 2 else 1)
	v.omlijn(5)

static func _winkel(v: Vel, l: float, t: float, r: float, o: float) -> void:
	v.blok(l - 3, t - 3, r + 3, o + 3, R.HOUT, 3, {"rond": 1.0})
	for x in range(int(l) - 5, int(r) + 5):                                   # een zonnescherm met een geschulpte rand
		var u := x - int(l) + 5
		var baan := u / 5 % 2
		for y in 10 if u % 5 in [1, 2, 3] else 9: v.zet(x, int(t) - 9 + y, R.ROOD if baan == 0 else R.STEEN, (2 if baan == 0 else 0) + (1 if y > 5 else 0) - (1 if y == 0 else 0))
	v.omlijn(6)

# ------------------------------------------------------------------ het raam

const RAAM := Vector2i(66, 108)
const GLAS := [55, 51, 77, 101]              ## links, boven, rechts, onder

## Het raam: witte huisjes, de zee en een zeilbootje dat voorbijvaart. beeld: 0 tot 7; vogel: "" of "land" "zit" "kijkt" "roept".
static func raam(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var l: int = GLAS[0]
	var t: int = GLAS[1]
	var r: int = GLAS[2]
	var o: int = GLAS[3]
	v.blok(l - 3, t - 3, r + 3, o + 2, R.DEUR, 3, {"rond": 1.0})
	for y in range(t, o): for x in range(l, r): v.kleur(x, y, _uitzicht(x - l, y - t, k) if not p.get("nacht", false) else _uitzicht_nacht(x - l, y - t))
	for q: Array in [[l - 1, t - 1, r + 1, t], [l - 1, t, l, o]]: v.blok(q[0], q[1], q[2], q[3], R.DEUR, 6, {"kant": false, "lijn": false})
	v.blok(65, t, 67, o, R.DEUR, func(x: int, _y: int) -> int: return 1 if x == 66 else 3, {"kant": false, "lijn": false})
	v.blok(l, t + 17, r, t + 19, R.DEUR, func(_x: int, y: int) -> int: return 1 if y == t + 17 else 3, {"kant": false, "lijn": false})
	# de vensterbank, met een bloempot
	v.blok(l - 5, o + 1, r + 5, o + 5, R.STEEN, func(_x: int, y: int) -> int: return 0 if y < o + 3 else 2, {})
	_vogel(v, p.get("vogel", ""))
	for q: Array in [[69, 88, 0], [75, 86, 1], [72, 83, 0], [77, 89, 1], [67, 92, 1], [74, 91, 0]]: v.ov(q[0], q[1], 3.2, 2.8, R.GROEN, 3 + q[2])
	for q: Array in [[68, 86], [74, 83], [77, 87], [71, 90], [76, 92]]:
		v.ov(q[0], q[1], 1.9, 1.9, R.BLOEM, 2)
		v.zet(q[0], q[1] - 1, R.BLOEM, 0)
	v.vh([[67, 93], [78, 93], [77, 102], [69, 102]], R.POT, 2)
	v.blok(66, 92, 79, 95, R.POT, 1)
	v.omlijn(6)
	return v.plaat(RAAM, Kamer.licht)

static func _uitzicht(x: int, y: int, k: int) -> Color:
	var zee := 27
	var u := x - roundi(23.0 - k * 3.8)                                        # het zeilbootje, in de verte
	if y in range(zee - 6, zee + 2) and u in range(0, 6):
		var c: String = ["..w...", "..ww..", "..www.", "..www.", ".wwwww", "...h..", "rrrrrr", ".rrrr."][y - zee + 6][u]
		if c != ".": return {"w": Palet.WITHOUT[0], "h": Palet.HOUT[4], "r": Palet.DAKPAN[2]}[c]
	if y < zee:
		for w: Array in [[17, 10, 8.0], [5, 18, 6.0]]:
			var q := Vector2((x + 0.5 - w[0]) / w[2], (y + 0.5 - w[1]) / 2.6)
			if q.length() < 1.0 and q.y < 0.5: return Color("#FFFDF6")
		return [Color("#9FD1F1"), Color("#B4DDF4"), Color("#CAE8F4"), Color("#DFF0EE")][mini(3, y * 4 / zee)]
	if y < 36: return Palet.ZEE[2] if (x + y * 3 + k) % 9 > 1 else Palet.ZEE[1]
	# de huisjes langs de haven
	for h: Array in [[0, 9, 38, 0], [9, 18, 34, 1], [18, 26, 40, 2]]:
		if x < h[0] or x >= h[1]: continue
		if y < h[2]: return Palet.ZEE[3] if (x + y) % 7 else Palet.ZEE[2]
		if y < h[2] + 3: return Palet.DAKPAN[1 if (x + y) % 3 else 2]
		if (x - h[0]) in [3, 4] and y in range(h[2] + 6, h[2] + 10): return Palet.BLAUW[4]
		return [Palet.WITHOUT[0], Palet.ROZE[0], Palet.PLEISTER[1]][h[3]] if x < h[1] - 1 else Palet.WITHOUT[2]
	return Palet.WITHOUT[1]

## In de nacht (verhaal 3): een donkere zee, een paar sterren, de maan laag boven het water, en een huisje waar nog licht brandt.
static func _uitzicht_nacht(x: int, y: int) -> Color:
	var maan := Vector2(x + 0.5 - 18.0, y + 0.5 - 9.0).length()
	if maan < 4.0: return Color("#FFF3CF") if Vector2(x + 0.5 - 16.6, y + 0.5 - 8.0).length() > 1.2 else Color("#EFE0C4")
	if Vector2i(x, y) in [Vector2i(3, 4), Vector2i(8, 14), Vector2i(6, 21), Vector2i(23, 22), Vector2i(11, 3)]: return Color("#F4F1E2")
	if y < 27: return Color("#5468B4") if maan < 6.6 else [Color("#26336F"), Color("#2C3B7C"), Color("#354689"), Color("#435596")][mini(3, y * 4 / 27)]
	if y < 36 and absf(x - 17.5) < 2.0 + (y % 3) and y % 2: return Color("#C9C6DC")
	if x in [21, 22] and y in range(46, 49): return Palet.LICHT_D
	return _uitzicht(x, y, 7).lerp(Color("#2C3A7E"), 0.78)

const VEREN := {"w": [R.STEEN, -2], "s": [R.STEEN, 2], "g": [R.IJZER, 0], "k": [R.IJZER, 6], "o": [R.LAK, 1], "O": [R.LAK, 2]}

## Een meeuw landt op de vensterbank, kijkt naar binnen, zegt aaa, en is weer weg.
static func _vogel(v: Vel, doet: String) -> void:
	var beeld: Array = {
		"land0": ["ww......ww", ".wgw..wgw.", "..wwwwww..", "...wwww..."],
		"land1": ["...wwww...", "..wwkwwk..", "wwwwwoow..", "gwwwwwwwwg", ".gwwwwwg..", "...wwww...", "...o..o..."],
		"zit": ["..wwww..", ".wwwwww.", ".wkwwkw.", ".wwoOww.", "..wOww..", ".wwwwww.", "gwwwwwwg", "gwwwwwwg", "gswwwwsg", ".gswwsg.", "...oo..."],
		"kijkt": ["...wwww.", "..wwwwww", "..kwwkww", "..woOwww", "..wOwww.", ".wwwwww.", "gwwwwwwg", "gwwwwwwg", "gswwwwsg", ".gswwsg.", "...oo..."],
		"roept": ["..wwww..", ".wwwwww.", ".wkwwkw.", ".woooww.", ".wOkOww.", ".wOOOww.", "gwwwwwwg", "gwwwwwwg", "gswwwwsg", ".gswwsg.", "...oo..."]}.get(doet, [])
	if beeld.is_empty(): return
	var hoek := Vector2i(56, GLAS[3] + 1 - beeld.size()) if not doet.begins_with("land") else Vector2i(57, 60 if doet == "land0" else 78)
	var los := {}
	for y in beeld.size(): for x in beeld[y].length(): if beeld[y][x] != ".": los[hoek + Vector2i(x, y)] = beeld[y][x]
	for q: Vector2i in los: for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: if not los.has(q + d): v.zet(q.x + d.x, q.y + d.y, R.IJZER, 3)
	for q: Vector2i in los: v.zet(q.x, q.y, VEREN[los[q]][0], VEREN[los[q]][1])

# ------------------------------------------------------------------ de rest van de honderd borden

const PLANK := Vector2i(251, 82)

## Een plank aan de rechterwand, vol oude bordjes met alleen streepjes.
static func planken(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	for q: Array in [[258, 268, 28, 3, 1], [249, 262, 22, 4, 2], [241, 252, 33, 3, 1], [236, 247, 25, 4, 2]]:
		var t: int = PLANK.y - q[2]
		v.blok(q[0], t, q[1], PLANK.y, R.HOUT, q[3])
		v.blok(q[0] + 2, t + 2, q[1] - 1, PLANK.y - 2, R.BORD, 4, {"kant": false, "lijn": false})
		for k in (q[2] as int) / 9: v.blok(q[0] + 3 + (k + q[4]) % 2, t + 5 + k * 6, q[0] + 7 + (k * 2) % 3, t + 7 + k * 6, R.IJZER, 1, {"kant": false, "lijn": false})
	v.blok(234, PLANK.y, 270, PLANK.y + 4, R.HOUT, 2)
	for x: int in [239, 262]: v.vh([[x, PLANK.y + 4], [x + 4, PLANK.y + 4], [x + 2, PLANK.y + 10], [x, PLANK.y + 10]], R.HOUT, 4)
	v.omlijn(6)
	return _scheef(v.plaat(PLANK, Kamer.licht), 0.5)
