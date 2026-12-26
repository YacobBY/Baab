# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De twee trappen, met hun leuning en een lantaarn per tree. De rechter begint naast de deur, loopt van je af en zwaait dan met een bocht naar rechts, het beeld uit; de linker is zijn spiegelbeeld.
##   Trappen.treden(v, "rechts")                 tekent de treden en de muur eronder op een doek (vel.gd); ze zitten vast in de achtergrond
##   Trappen.leuning({"kant": "links"})          de leuning, los: de bootjes, de maan en de stad zitten erachter
##   Trappen.lantaarn({"aan": true})             een lantaarn. Voetpunt: waar hij op de leuning staat
##   Trappen.tree("rechts", 4)                   -> Vector2: het midden van tree 4 in beeld (0 is de onderste), waar iemand op kan staan
##   Trappen.lamp("rechts", 4)                   -> Vector2i: het voetpunt van de lantaarn bij tree 4
## Een punt van de trap is (x, r, hoog): kolom, de rij waar het recht eronder de grond raakt, en hoeveel pixels het daarboven zit. In beeld staat het op rij r - hoog.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("vel.gd")
const T := preload("res://beeld1/rijen.gd")
const R := preload("res://plekken/dak/rijen.gd")

const AANTAL := 10                     ## zoveel treden zie je
const HOOG := 10                       ## een tree is zo hoog
const MIDDEN := Vector2(285, 301)      ## hier draait de bocht omheen (x, r)
const BINNEN := 59.0                   ## van daar tot de kant waar geen leuning zit ...
const BUITEN := 105.0                  ## ... en tot de leuning, naast de deur
const PLAT := 0.45                     ## van je af is alles zoveel korter
const HOEK := PI / 22.5                ## een tree draait zo ver (8 graden)
const LEUNING := 21                    ## zo hoog is de leuning boven de treden

## Van een straal en een hoek naar (x, r), voor de rechter trap.
static func _bij(straal: float, hoek: float) -> Vector2: return Vector2(MIDDEN.x - straal * cos(hoek), MIDDEN.y - straal * sin(hoek) * PLAT)
static func _kant(p: Vector2, kant: String) -> Vector2: return p if kant == "rechts" else Vector2(270.0 - p.x, p.y)

static func tree(kant: String, i: int, straal := 82.0) -> Vector2:
	var p := _bij(straal, (i + 0.5) * HOEK)
	return _kant(Vector2(p.x, p.y - (i + 1) * HOOG), kant)

static func lamp(kant: String, i: int) -> Vector2i:
	var p := _bij(BUITEN, (i + 0.5) * HOEK)
	return Vector2i(_kant(Vector2(p.x, p.y - (i + 1) * HOOG - LEUNING), kant).round())

## Wat je op dit punt van het beeld van de rechter trap ziet: [soort, tree, a, b, r]; soort: "top" (a = hoek binnen de tree 0 tot 1, b = straal), "stoot" (a = langs de tree, b = hoogte
## boven de tree eronder), "muur" (a = langs de bocht, b = hoogte boven de grond). [] = niets. Wat het dichtst bij je is wint: dat staat op de laagste rij van de grond.
static func _raak(x: float, y: float) -> Array:
	var beste: Array = []
	var ver := -1e9
	var dx := MIDDEN.x - x
	if dx < BINNEN and dx > -20.0:                             # de ronde muur onder de treden
		var hoek := acos(clampf(dx / BINNEN, -1.0, 1.0))
		var r := MIDDEN.y - BINNEN * sin(hoek) * PLAT
		var h := r - y
		var i := floori(hoek / HOEK)
		if h >= 0.0 and h <= (i + 1) * HOOG and i <= AANTAL:
			beste = ["muur", i, BINNEN * hoek, h, r]
			ver = r
	for i in AANTAL + 2:
		var h0 := i * HOOG
		var hoek := i * HOEK
		if cos(hoek) > 0.02:
			var straal := dx / cos(hoek)
			if straal >= BINNEN and straal <= BUITEN:
				var r := MIDDEN.y - straal * sin(hoek) * PLAT
				var h := r - y
				if h >= h0 and h <= h0 + HOOG and r > ver:
					beste = ["stoot", i, straal - BINNEN, h - h0, r]
					ver = r
		var rt := y + h0 + HOOG
		var q := Vector2(dx, (MIDDEN.y - rt) / PLAT)
		if q.length() < BINNEN or q.length() > BUITEN: continue
		var w := q.angle()
		if w >= hoek and w < hoek + HOEK and rt > ver:
			beste = ["top", i, (w - hoek) / HOEK, q.length(), rt]
			ver = rt
	return beste

static func treden(v: Vel, kant: String) -> void:
	var rechts := kant == "rechts"
	for y in range(120, 304):
		for xx in range(176, 270):
			var q := _raak(xx + 0.5, y + 0.5)
			if q.is_empty(): continue
			var x: int = xx if rechts else 269 - xx
			var draai := sin((q[1] + 0.5) * HOEK)
			match q[0]:
				"top":
					var toon := (0.7 if rechts else 1.0) + (Ruis.vlek(xx * 1.0, y * 2.2, 7.0, 3) - 0.5) * 0.9
					var voor: float = q[2] * HOEK * q[3]                    # zoveel pixels achter de rand van de tree
					if voor < 1.6: toon -= 0.9
					elif q[2] > 0.72: toon += (q[2] - 0.72) * 5.0           # in de hoek is het donkerder
					if q[3] > BUITEN - 3.0: toon += 0.8
					v.zet(x, y, T.STEEN, toon)
				"stoot": _stoot(v, x, y, q, 2.0 + (1.5 * draai if rechts else -0.8 * draai))
				"muur":
					var laag := floori(q[3] / 9.0)
					var steen := posmod(floori(q[2] + (laag % 2) * 7.0), 15)
					var toon := (2.0 if rechts else 3.4) - (0.6 if rechts else -0.4) * draai + (Ruis.heel(floori((q[2] + (laag % 2) * 7.0) / 15.0), laag, 5) % 3) * 0.35
					if fposmod(q[3], 9.0) < 1.0 or steen == 0: toon += 1.5
					elif fposmod(q[3], 9.0) > 8.0: toon -= 0.5
					if q[3] < 3.0: toon += 1.2
					if q[3] > (q[1] + 1) * HOOG - 2.0: toon -= 1.2          # de rand van de tree
					v.zet(x, y, T.MUUR, toon)

## De voorkant van een tree: witte tegeltjes met een blauw ruitje erop, onder een rand van steen.
static func _stoot(v: Vel, x: int, y: int, q: Array, toon: float) -> void:
	var h: float = HOOG - q[3]                                # vanaf boven
	if h < 2.0: return v.zet(x, y, T.STEEN, toon - 0.7 if h < 1.0 else toon + 1.6)
	if h >= HOOG - 1.0: return v.zet(x, y, T.STEEN, toon + 1.6)
	var u := fposmod(q[2] + (q[1] % 2) * 4.0, 8.0)
	var af := absf(u - 4.0) + absf(h - 5.5) * 1.1
	if af < 3.0: v.zet(x, y, R.STREEP, toon + (1.4 if af > 1.4 else 0.2))
	elif u < 1.0: v.zet(x, y, T.STEEN, toon + 0.9)
	else: v.zet(x, y, T.STEEN, toon - 0.7)

# ------------------------------------------------------------------ de leuning

static func _rand(kant: String, hoek: float, op: float) -> Array:
	var p := _kant(_bij(BUITEN, hoek) - Vector2(0.0, (hoek / HOEK + 0.5) * HOOG + op), kant)
	return [p.x, p.y]

static func leuning(p := {}) -> Art.Plaat:
	var kant: String = p.get("kant", "rechts")
	var v := Vel.new(176 if kant == "rechts" else 0, 96, 94, 208)
	var rail := []
	var laag := []
	for k in range(1, 28):
		rail.append(_rand(kant, k * HOEK * 0.45, LEUNING))
		laag.append(_rand(kant, k * HOEK * 0.45, 5.0))
	v.lijn(laag, 1.5, T.DEUR, 5.0)
	for i in AANTAL * 2 + 3:                                  # spijlen: bij elke lantaarn een dikke, ertussen een dunne
		var hoek := (i + 1) * HOEK / 2.0
		var dik := i % 2 == 0
		v.lijn([_rand(kant, hoek, 0.0 if dik else 5.0), _rand(kant, hoek, LEUNING)], 2.0 if dik else 1.0, T.DEUR, 4.0 if dik else 4.6)
	v.lijn(rail, 3.0, T.DEUR, 3.0)
	# de paal waar ze begint: steen, met een bol erop
	var m := _kant(Vector2(181, 303), kant)
	v.vul(Rect2i(int(m.x) - 5, 271, 10, 32), T.STEEN, func(x: int, y: int) -> float:
		return 2.4 - (x - m.x) * 0.22 + (1.0 if y > 299 else 0.0) + (1.3 if y in [276, 298] else 0.0) - (0.8 if y < 273 else 0.0))
	v.vul(Rect2i(int(m.x) - 6, 269, 12, 3), T.STEEN, func(x: int, y: int) -> float: return 1.6 - (x - m.x) * 0.15 + (y - 269) * 0.7)
	v.bol(m.x, 264.5, 4.6, 4.6, T.DEUR, 3.4)
	return v.klaar()

# ------------------------------------------------------------------ een lantaarn

const SCHIJN := 23                     ## zo ver schijnt hij
## Een kleine koperen lantaarn. aan: er brandt een kaars in, en er hangt licht omheen.
static func lantaarn(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var t := Penseel.new(15, 20)
	t.schuif = Vector2(7.5, 18)
	var glas: Array = [Palet.LICHT, Palet.LICHT_D, Palet.VUUR] if aan else [Color("#C9DCEA"), Color("#9DB6CF"), Color("#7893B4")]
	t.bk(-1, -3, 1, 1, R.KOPER, {"toon": 5, "glad": true})
	t.bk(-4, -4.2, 4, -2.4, R.KOPER, {"toon": 4, "glad": true})
	t.vh([[-4.6, -11], [0, -15.4], [4.6, -11]], R.KOPER, {"toon": 2, "glad": true})
	t.bk(-4, -12, 4, -4, R.KOPER, {"toon": 4, "glad": true, "lijn": false})
	t.bk(-3, -11, 3, -4, glas, {"toon": 0, "glad": true, "lijn": false})
	if aan: t.bk(-1, -8, 1, -4, glas, {"toon": 2, "glad": true, "lijn": false})
	else: t.bk(-3, -11, -1, -4, glas, {"toon": 1, "glad": true, "lijn": false})
	t.bk(-0.8, -17, 0.8, -14.6, R.KOPER, {"toon": 3, "glad": true})
	var pl := Art.Plaat.new(t.klaar(), -7, -18)
	if not aan: return pl
	const S := SCHIJN
	var img := Image.create_empty(S * 2 + 1, S * 2 + 1, false, Image.FORMAT_RGBA8)
	for y in S * 2 + 1: for x in S * 2 + 1:
		var af := Vector2(x - S, y - S).length() / S
		var a := snappedf(0.66 * pow(maxf(0.0, 1.0 - af), 1.35) + (0.025 if (x + y) & 1 else -0.025), 0.1)
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(S + pl.dx, S + 8 + pl.dy))
	return Art.Plaat.new(img, -S, -S - 8)
