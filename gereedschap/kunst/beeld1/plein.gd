# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het plein achter de poort, in de ochtendzon: links het huis van de bordenschilder, in het midden de fontein, en voor de deur een grote grijze rug.
const Nabil := preload("res://beeld1/nabil.gd")
const Stenen := preload("res://beeld1/texturen.gd")

const NABIL := Vector2(24, 38)         ## waar hij staat: voor de deur
const DONKER: Array = [Color("#3F395A"), Color("#342F4D"), Color("#2A2641")]
const DAGKANT: Array = [Color("#FFF4D8"), Color("#FBE3C6"), Color("#EBCDBC"), Color("#D3B1B2"), Color("#B596A8"), Color("#93799A"), Color("#736187"), Color("#5C5078"), Color("#4B4468"), Color("#3F395A")]
const HALF_BREED := 110.0              ## van de poort waar je doorheen kijkt
const BOOGRIJ := 134.0                 ## hier begint de boog
const DREMPEL := 338

func _init() -> void:
	id = "plein"
	map = "res://beeld1"

func bouw() -> void:
	maat(270, 360, Vector2i(135, 164))
	lucht("dag", 142, {})
	wolk(172, 74, 34, 4)
	wolk(112, 58, 22, 7)
	verte("zee", 142, 16, {"zaad": 3, "nevel": 0.15})
	grond("zand", 138)
	vlak(vak(0, -6, 400, 400), "eigen/plein")
	vlak(vak(-60, -40, 40, 0), "eigen/plein")
	zet("huisje", -16, -14, {"p": {"b": 12, "h": 12, "k": Palet.WITHOUT[0]}})
	zet("huisje", -8, -28, {"p": {"b": 12, "h": 9, "k": Palet.ROZE[0]}})
	zet("cipres", 3, -3, {"p": {"zaad": 2}})
	zet("schilder", 4, 9)
	zet("nest", -4, 22, {"y": 53, "d": 40, "schaduw": false})
	zet("was", -9, 33, {"y": 40, "d": 30, "schaduw": false})
	zet("bakker", 13, -3)
	zet("leiter", 5, 54)
	zet("bloempot", 47, 5, {"p": {"zaad": 3}})
	zet("bron", Stenen.FONTEIN.x, Stenen.FONTEIN.y)

func maak_af() -> Image:
	na_grond(_schaduw_nabil)
	var img := super()
	var n := Nabil.new().beeld()
	var p := pixel(NABIL.x, NABIL.y)
	img.blend_rect(n.img, Rect2i(Vector2i.ZERO, n.img.get_size()), p + Vector2i(n.dx, n.dy))
	_poortboog(img)
	return img

func _schaduw_nabil() -> void:
	var p := pixel(NABIL.x, NABIL.y)
	for y in range(-14, 18):
		for x in range(-46, 40):
			if Vector2((x + 6) / 40.0, (y - 1) / 14.0).length() < 1.0: punt(p.x + x, p.y + y, Color("#6A5F8A"), 0.32)

# ------------------------------------------------------------------ de poort waar je doorheen kijkt

## De binnenkant van de poort ligt in het donker: stenen, een rand die links zon vangt, en een drempel met een streep licht.
static func _poortboog(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2(x + 0.5 - 135.0, y + 0.5 - BOOGRIJ)
			var af := (q.length() if q.y < 0.0 else absf(q.x)) - HALF_BREED          # onder nul = in de opening
			if y >= DREMPEL:
				var j := y - DREMPEL
				var licht := minf(x - (20.0 - j * 0.9), 238.0 - j * 2.2 - x)
				img.set_pixel(x, y, Color("#FFF3D6") if j < 2 and licht > 0.0 else Color("#C9B3B4") if j < 2 else Color("#B7A2AC") if licht > 6.0 else Color("#7D7090") if licht > 0.0 else DONKER[1])
				if j > 3 and (j == 13 or posmod(x + j, 46) == 0): img.set_pixel(x, y, img.get_pixel(x, y).darkened(0.18))
				continue
			if af < 0.0: continue
			if af < 9.0:                                                       # de dikte van de muur
				var n := -q.normalized() if q.y < 0.0 else Vector2(-signf(q.x), 0.0)      # waar deze kant naartoe kijkt
				var zon := n.dot(Vector2(0.86, -0.5)) * 6.0 - af * 0.34
				img.set_pixel(x, y, DAGKANT[clampi(6 - roundi(zon), 0, DAGKANT.size() - 1)])
				continue
			var hoek := rad_to_deg(Vector2(q.x, -q.y).angle()) if q.y < 0.0 else 0.0
			var naad := fposmod(hoek, 15.0) / 180.0 * PI * (HALF_BREED + af) < 1.2 if q.y < 0.0 else posmod(y - int(BOOGRIJ), 27) == 0
			if af > 24.0 and af < 25.2: naad = true
			var steen := int(hoek / 15.0) if q.y < 0.0 else 20 + (y - int(BOOGRIJ)) / 27
			img.set_pixel(x, y, DONKER[2] if naad else DONKER[(Ruis.heel(steen, int(q.x > 0.0) + int(af > 24.0) * 2, 5) % 2)])
