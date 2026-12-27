# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de warme nacht van verhaal 4 (hoofdstukje 5) op het dak bij komt. Alles staat in een eigen vel: dingen4.
##   bedden({"veer": 0})              twee matrasjes naast elkaar, met een groot en een heel klein kussen; veer 1 tot 3: er schudt een veer los. Voetpunt: BEDDEN
##   hierbord({"licht": false})       het grote bord aan de hut van Rana; van binnen 38 bij 30, leeg: het kind schildert er zelf op. Voetpunt: HIER
##   hierglans({"kleur": "geel"})     zijn schijnsel, in de kleur van het kind, tot ver over de daken. Voetpunt: het midden van het bord
##   toren({"brandt": "half"})        de toren met zijn raam halverwege: half, boven (het raam erboven), geen, schim, zwaai0, zwaai1, of laag (een raam lager)
##   ranabriefje()                    een gevouwen briefje van Rana met twee getekende kersen, op het muurtje waar anders de toeter staat. Voetpunt: dat van de toeter
##   bakkerdeur({"beeld": 0})         beneden op het plein, bij de bakker: een luik op een kier, en een wolkje meel; beeld 0 tot 5, rond. Voetpunt: midden onder het luik
## Voor wie het bord is (de toren, of toch Rana) staat hier niet in: dat zegt alleen het verhaal. Hangt het straks ergens anders, verander dan HIER en `borden.hier` in dak.json.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Spullen := preload("spullen.gd")
const Toren := preload("toren.gd")
const R := preload("rijen.gd")

const BEDDEN := Vector2i(106, 306)     ## niet lager: op een tablet schuift het hele dak op tot wie het laagst staat
const HIER := Vector2i(61, 286)
const HIERHOUT := Rect2i(42, 197, 38, 30)      ## op het dak
const KLEUR := {"rood": Color("#FF8A6A"), "geel": Color("#FFD85C"), "blauw": Color("#6FB4FF")}
const RAAM := 25                       ## zo hoog zit het raam halverwege, zoals bij het tuinhuis, de strandpoort en het strand

static func bedden(p := {}) -> Art.Plaat:
	var t := Penseel.new(110, 60)
	t.schuif = Vector2(55, 52)
	for q: Array in [[-22.0, Palet.GEEL, Palet.WITHOUT, 1.0], [22.0, Palet.ROZE, Palet.WITHOUT, 0.62]]:
		var x: float = q[0]
		t.bk(x - 21, -13, x + 21, -1, q[1], {"toon": 2, "rond": 4})
		t.bk(x - 21, -15, x + 21, -6, q[1], {"toon": 0, "rond": 4})
		for k in 5: t.st([[x - 14 + k * 8, -13], [x - 15 + k * 8, -7]], 1.0, q[1], {"toon": 2, "glad": true, "op": true, "lijn": false})
		Spullen._kussen(t, Vector2(x - 3.0, -18.5), Vector2(14.0 * q[3], 6.6 * sqrt(q[3])), -4.0, q[2], 0)
	var veer: int = p.get("veer", 0)
	if veer > 0:
		var m: Vector2 = [Vector2.ZERO, Vector2(-4, -31), Vector2(6, -38), Vector2(13, -27)][veer]
		var h: float = [0.0, -0.7, 0.3, 0.9][veer]
		var om := func(a: float, b: float) -> Array:
			var q := m + Vector2(a, b).rotated(h)
			return [q.x, q.y]
		t.vh([om.call(-5, 0), om.call(-2, -2.4), om.call(3, -2.0), om.call(6, 0.2), om.call(2, 2.0), om.call(-3, 1.6)], [Color("#FFFDF8"), Color("#E4E6F0"), Color("#C3C9DA")], {"toon": 0})
	return Spullen._plaat(t, Vector2i(55, 52))

static func hierbord(p := {}) -> Art.Plaat:
	const RAND := 5
	var t := Penseel.new(HIERHOUT.size.x + RAND * 2 + 6, HIERHOUT.size.y + RAND * 2 + 14)
	var o := Vector2i(RAND + 3, RAND + 8)
	var b := HIERHOUT.size
	for x: int in [o.x + 4, o.x + b.x - 5]:                    # twee lussen touw om de lijn van de hut
		t.bk(x - 1, o.y - 10, x + 1, o.y - 2, Palet.ZAND, {"toon": 2, "glad": true})
	t.bk(o.x - RAND, o.y - RAND, o.x + b.x + RAND, o.y + b.y + RAND, R.HOUT, {"toon": 2, "rond": 2})
	Spullen._nerf(t, Rect2i(o - Vector2i(RAND, RAND), b + Vector2i(RAND, RAND) * 2), R.HOUT, 8, 13)
	t.bk(o.x - 1, o.y - 1, o.x + b.x, o.y + b.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(o.x, o.y, o.x + b.x, o.y + b.y, [Spullen.BORD], {"lijn": false, "glad": true})
	return Spullen._bord(t, o + HIER - HIERHOUT.position, Rect2i(o, b), p)

## Een grote zachte ster van licht om het bord: dichtbij fel, en met brede banen tot ver over de daken. Doorzichtig, met weinig trappen.
static func hierglans(p := {}) -> Art.Plaat:
	const VER := 118
	var k: Color = KLEUR[p.get("kleur", "geel")]
	var half := Vector2(HIERHOUT.size) / 2.0 + Vector2(5, 5)
	var img := Image.create_empty(VER * 2, VER * 2, false, Image.FORMAT_RGBA8)
	for y in VER * 2: for x in VER * 2:
		var q := Vector2(x + 0.5 - VER, y + 0.5 - VER)
		var d := Vector2(maxf(0.0, absf(q.x) - half.x), maxf(0.0, absf(q.y) - half.y)).length()
		var a := 0.50 * maxf(0.0, 1.0 - d / 26.0)
		var baan := absf(fposmod(q.angle() / TAU * 14.0 + 0.5, 1.0) - 0.5)      # 0 = midden op een baan
		if baan < 0.27: a = maxf(a, 0.34 * maxf(0.0, 1.0 - d / 92.0) * (1.0 - baan * 1.4))
		a = floorf(a * 12.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 12.0
		if a > 0.0: img.set_pixel(x, y, Color(k, a))
	return Art.Plaat.new(img, -VER, -VER)

const BRIEFJE := [
	".pppppppppppppp.",
	"pPPPPPPPPPPPPPPr",
	"pPPPPPPPPgPPPPPr",
	"pPPPPPPPggGPPPPr",
	"pPPPPPPgPgGGPPPr",
	"pPPPPPgPPPgPPPPr",
	"pPPPPPgPPPgPPPPr",
	"pPPPkkkPPPkkkPPr",
	"pPPkwkkKPkwkkKPr",
	"pPPkkkkKPkkkkKPr",
	"pPPkkkKKPkkkKKPr",
	"pPPPKKKPPPKKKPPr",
	"pPPPPPPPPPPPPPPr",
	"prrrrrrrrrrrrrrr",
	"rqqqqqqqqqqqqqqq",
	".qqqqqqqqqqqqqqq"]
static func ranabriefje() -> Art.Plaat:
	const K := {"p": "#FFFDF4", "P": "#F6EFDC", "r": "#CDBFA6", "q": "#A89A8C", "g": "#5E8F4E", "G": "#7DB268", "k": "#D9484F", "K": "#A32E40", "w": "#FFC9BE"}
	var img := Image.create_empty(16, BRIEFJE.size(), false, Image.FORMAT_RGBA8)
	for y in BRIEFJE.size(): for x in 16: if BRIEFJE[y][x] != ".": img.set_pixel(x, y, Color(K[BRIEFJE[y][x]]))
	return Art.Plaat.new(img, -8, -46)

# ------------------------------------------------------------------ de toren

const ZWAAI := ["..sss...", ".sSsSs..", ".SsSsggg", "sssSsgog", ".SSSsggg"]
static func toren(p := {}) -> Art.Plaat:
	var brandt: String = p.get("brandt", "half")
	var pl := Toren.toren({"raam": "licht" if brandt == "boven" else "leeg"})
	var zet := func(x: int, y: int, k: Color) -> void: pl.img.set_pixel(x + Toren.B / 2, Toren.H - 1 - y, k)
	var aan := brandt in ["half", "schim", "zwaai0", "zwaai1"]
	for y in range(RAAM - 5, RAAM + 5): for x in range(-5, 5): zet.call(x, y, Toren.WIT[0] if x > -4 else Toren.WIT[2])
	for y in range(RAAM - 3, RAAM + 4): for x in range(-4, 4): zet.call(x, y, Toren.DONKER if not aan else Palet.LICHT if Vector2(x + 0.5, y - RAAM).length() < 2.6 else Palet.LICHT_D)
	for y in range(8, 14): for x in range(-1, 3): zet.call(x, y, Toren.WIT[2] if y == 8 else Toren.DONKER if brandt != "laag" else Palet.LICHT if y > 9 and y < 13 and x in [0, 1] else Palet.LICHT_D)
	if brandt == "schim": for j in 7: for i in 8: if Toren.SCHIM["schim2"][j][i] == "#": zet.call(i - 4, RAAM + 3 - j, Toren.DONKER)
	if brandt.begins_with("zwaai"):
		for j in ZWAAI.size(): for i in 8:
			var c: String = ZWAAI[j][i]
			if c != ".": zet.call(i - 4, RAAM - 4 + ZWAAI.size() - j, {"g": Color("#9CCB74"), "o": Color("#3E3550"), "s": Color("#C69B69"), "S": Color("#94704F")}[c])
		for q: Vector2i in ([Vector2i(4, 1), Vector2i(5, 2), Vector2i(5, 3), Vector2i(5, 4)] if brandt == "zwaai0" else [Vector2i(4, 1), Vector2i(5, 2), Vector2i(6, 3), Vector2i(7, 3)]): zet.call(q.x, RAAM - 3 + q.y, Color("#B5DE86"))
	return pl

# ------------------------------------------------------------------ de vijfde deur

static func bakkerdeur(p := {}) -> Art.Plaat:
	const M := Vector2i(12, 22)
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(25, 26, false, Image.FORMAT_RGBA8)
	var ver_: int = [1, 2, 3, 3, 2, 1][k]
	for y in 26: for x in 25:                                  # het schijnsel uit het luik
		var a := snappedf(0.55 * maxf(0.0, 1.0 - Vector2(x - M.x, (y - M.y + 3) * 1.1).length() / (ver_ + 6.0)), 0.1)
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	for y in range(0, 7): for x in range(-3, 4): img.set_pixelv(M + Vector2i(x, -y), Color("#6B4A5E") if absi(x) == 3 or y == 6 else Palet.LICHT if y < 3 and absi(x) < 2 else Palet.LICHT_D)
	for x in range(-3, 4): for y in 2: img.set_pixelv(M + Vector2i(x, -7 - y), Color("#8A5D66") if y == 0 else Color("#A97374"))      # het luik, half omhoog
	for i in range(-ver_, ver_ + 1): for q: Vector2i in [M + Vector2i(i, -2), M + Vector2i(0, -2 + i)]: if q.y < 26: img.set_pixelv(q, Palet.LICHT)
	var wolk: Array = [[[2, 10, 1.6]], [[3, 12, 2.2], [1, 10, 1.4]], [[4, 14, 2.8], [1, 13, 2.0], [6, 12, 1.8]], [[5, 17, 2.6], [2, 16, 2.2], [7, 15, 1.6]], [[6, 19, 1.8], [3, 18, 1.4]], [[7, 20, 1.0]]][k]
	for q: Array in wolk: for y in range(-4, 5): for x in range(-4, 5): if Vector2(x, y).length() <= q[2]:
		var w := M + Vector2i(q[0] + x, -q[1] + y)
		if w.x >= 0 and w.y >= 0 and w.x < 25: img.set_pixelv(w, Color("#F3EDF6") if y < 0 else Color("#C6BFDC"))
	return Art.Plaat.new(img, -M.x, -M.y)
