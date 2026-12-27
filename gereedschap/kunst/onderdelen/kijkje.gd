# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## De atlas spel/beeld/kijkje.png + .json: wat je aan het eind van hoofdstukje 1 door de open poort ziet.  `plein`: 270 x 360, met de donkere rand van de poortboog eromheen; en `boven`:
## 270 x 120, nog meer steen erboven, voor een lange telefoon.
## Het is een foto van het echte plein (plekken/plein), zoals het er even later in hoofdstukje 2 bij staat: Nabil met zijn neus tegen het bord, en de letters op de borden. Een los
## getekend plein leek er bijna op, en dat zag je: de ladder was ineens een bankje. Dit draait dus in het spel zelf, en niet zoals de andere onderdelen:
##   gereedschap/kunst/bak.sh kijkje      Verandert er iets aan het plein of aan Nabil, doe dit dan opnieuw.

const SCHUIF := Vector2i(26, 37)       ## zoveel staat het plein naar rechts en naar beneden: zo zie je de deur met Nabil ervoor in de boog, en op een tablet ook het ei nog
const DONKER: Array[Color] = [Color("#3F395A"), Color("#342F4D"), Color("#2A2641")]
const DAGKANT: Array[Color] = [Color("#FFF4D8"), Color("#FBE3C6"), Color("#EBCDBC"), Color("#D3B1B2"), Color("#B596A8"), Color("#93799A"), Color("#736187"), Color("#5C5078"), Color("#4B4468"), Color("#3F395A")]
const HALF_BREED := 110.0              ## van de poort waar je doorheen kijkt
const BOOGRIJ := 134.0                 ## hier begint de boog
const DREMPEL := 338
const BOVEN := 120                     ## zoveel rijen steen erboven (kern/plekbouw.gd)

func _initialize() -> void:
	await process_frame                                      # nu pas is alles van het spel er; daarom staan de namen hieronder in load()
	load("res://hoofd.gd").rust = true
	var staat: Node = root.get_node("Staat")
	staat.bewaart = false
	staat.begin_opnieuw()
	var vp := SubViewport.new()
	vp.size = Vector2i(270, 520)                             # een eenheid is hier precies een kunstpixel
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var h: Control = load("res://hoofd.tscn").instantiate()
	vp.add_child(h)
	for i in 5: await process_frame
	var borden: Dictionary = load("res://kern/platen.gd").punten("plein")["borden"]
	await h.ga("wereld", {"plek": "plein", "speler": "", "maatje": "", "leven": false, "dicht": ["kade", "werkplaats"], "dieren": [{"id": "nabil", "plaat": "nabil@kaal", "staplek": "nabil_deur", "houding": "leest"}]}, func(w: Control) -> void:
		for q: Array in [["deur", "naab"], ["raam", "naafidha"], ["bakker", "choebz"], ["fontein", "maa_hamza"]]:
			var o: Node2D = load("res://ui/opschrift.gd").maak(q[1], borden[q[0]])
			w.toneel().add_child(o)
			if q[0] == "deur": o.wakker(true)
		w.process_mode = Node.PROCESS_MODE_DISABLED)         # de fontein staat stil: elke keer dezelfde foto
	for i in 30: await process_frame
	await RenderingServer.frame_post_draw
	var foto := vp.get_texture().get_image()
	foto.convert(Image.FORMAT_RGB8)
	var img := Image.create_empty(270, BOVEN + 360, false, Image.FORMAT_RGB8)
	for y in 360: for x in 270: img.set_pixel(x, BOVEN + y, foto.get_pixel(maxi(0, x - SCHUIF.x), absi(y - SCHUIF.y)))      # boven het plein is het gewoon nog lucht
	_poortboog(img)
	var uit := ProjectSettings.globalize_path("res://beeld/kijkje")
	img.save_png(uit + ".png")
	FileAccess.open(uit + ".json", FileAccess.WRITE).store_string('{\n "platen":{\n  "boven":{"x":0,"y":0,"b":270,"h":%d,"dx":0,"dy":%d},\n  "plein":{"x":0,"y":%d,"b":270,"h":360,"dx":0,"dy":0}\n }\n}\n' % [BOVEN, -BOVEN, BOVEN])
	print("KLAAR kijkje")
	quit()

## De binnenkant van de poort ligt in het donker: stenen, een rand die links zon vangt, en een drempel met een streep licht.
static func _poortboog(img: Image) -> void:
	for rij in img.get_height():
		for x in img.get_width():
			var y := rij - BOVEN
			var q := Vector2(x + 0.5 - 135.0, y + 0.5 - BOOGRIJ)
			var af := (q.length() if q.y < 0.0 else absf(q.x)) - HALF_BREED          # onder nul = in de opening
			if y >= DREMPEL:
				var j := y - DREMPEL
				var licht := minf(x - (20.0 - j * 0.9), 238.0 - j * 2.2 - x)
				img.set_pixel(x, rij, Color("#FFF3D6") if j < 2 and licht > 0.0 else Color("#C9B3B4") if j < 2 else Color("#B7A2AC") if licht > 6.0 else Color("#7D7090") if licht > 0.0 else DONKER[1])
				if j > 3 and (j == 13 or posmod(x + j, 46) == 0): img.set_pixel(x, rij, img.get_pixel(x, rij).darkened(0.18))
				continue
			if af < 0.0: continue
			if af < 9.0:                                                       # de dikte van de muur
				var n := -q.normalized() if q.y < 0.0 else Vector2(-signf(q.x), 0.0)      # waar deze kant naartoe kijkt
				var zon := n.dot(Vector2(0.86, -0.5)) * 6.0 - af * 0.34
				img.set_pixel(x, rij, DAGKANT[clampi(6 - roundi(zon), 0, DAGKANT.size() - 1)])
				continue
			if af > RING:                                                      # nog een rij stenen verder, en daarboven gewoon metselwerk
				img.set_pixel(x, rij, _metselwerk(x, y, af))
				continue
			var hoek := rad_to_deg(Vector2(q.x, -q.y).angle()) if q.y < 0.0 else 0.0
			var naad := fposmod(hoek, 15.0) / 180.0 * PI * (HALF_BREED + af) < 1.2 if q.y < 0.0 else posmod(y - int(BOOGRIJ), 27) == 0
			if af > 24.0 and af < 25.2: naad = true
			var steen := int(hoek / 15.0) if q.y < 0.0 else 20 + (y - int(BOOGRIJ)) / 27
			img.set_pixel(x, rij, DONKER[2] if naad else DONKER[_ruis(steen, int(q.x > 0.0) + int(af > 24.0) * 2, 5) % 2])

const RING := 82.0                     ## zo breed is de rand om de boog: net wat er in de hoeken van het beeld zelf nog te zien is
static func _metselwerk(x: int, y: int, af: float) -> Color:
	const HOOG := 27
	const BREED := 54
	var laag := floori(y / float(HOOG))
	var langs := x + posmod(laag, 2) * BREED / 2
	if af < RING + 1.2 or posmod(y, HOOG) == 0 or posmod(langs, BREED) == 0: return DONKER[2]
	return DONKER[_ruis(floori(langs / float(BREED)), laag + 40, 5) % 2]

## Vaste ruis: dezelfde steen is altijd even donker (kern/ruis.gd).
static func _ruis(x: int, y: int, zaad: int) -> int:
	var n := x * 374761393 + y * 668265263 + zaad * 1274126177
	n = ((n ^ ((n >> 13) & 0x7FFFFFFFFFFFF)) * 1274126177) & 0x7FFFFFFFFFFFFFFF
	return (n ^ (n >> 16)) & 0x7FFFFFFF
