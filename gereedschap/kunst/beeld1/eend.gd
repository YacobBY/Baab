# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Yasmin, de eend, klein, en haar plas. Ze woont in verhaal 2 bij het tuinhuis en in verhaal 3 op het water van de haven: elke plek roept deze twee functies aan. Van dichtbij, met wat er onder
## water zit, staat ze in kern/dieren/_yasmin.gd: dezelfde eend, en dan is ze de letter Jaa.
##   Eend.yasmin({"stand": "zwemt0"})      zwemt0 zwemt1 (ze deint)   trappelt0 trappelt1 (vleugels op, het spat)   slaapt (kop op haar rug; past ook op het gras)
##                                         duikt (alleen haar staartje steekt nog boven water)   jojos (aan elke poot een jojo, onder water)
##                                         jojo (een jojo alleen: het midden is het voetpunt)
##        {"kurk": true}                   met een kurk in haar snavel (bij zwemt0 en zwemt1)
##        {"nacht": true}                  al in de kleuren van de nacht, en een beetje lichter dan de rest: anders vind je haar niet
##        {"water": false}                 zonder de kringetjes om haar heen. Bij slaapt zijn die er alleen met "water": true
##   Eend.plas({"beeld": 1})               een plas van 60 bij 14: 0 is hij stil; 1 en 2 loopt er een kring over
## Ze kijkt naar rechts. Voetpunt van de eend: midden onder, op de waterlijn. Van de plas: het midden.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Yara := preload("res://kern/dieren/yara.gd")
const Groot := preload("res://kern/dieren/_yasmin.gd")

const WATER: Array = [Color("#D9F3F6"), Color("#A9E0EA"), Color("#7CC9DE"), Color("#5AAFD0"), Color("#438FBB"), Color("#3A7BA6")]
const KL := {"o": Color("#9A6A2E"), "y": Color("#FFD84F"), "l": Color("#FFEB9C"), "g": Color("#EDAF3F"), "v": Color("#F4B43C"), "V": Color("#D9922F"), "s": Color("#F58A35"), "S": Color("#B95A2A"),
	"z": Color("#4A2F38"), "w": Color("#FFFFFF"), "b": Color("#FFB18A"), "k": Color("#C99A6B"), "K": Color("#8E6649"), "d": Color("#2F66AD"), "B": Color("#4F93DC"), "L": Color("#A9D3F7"), "1": Color("#D9F3F6"), "2": Color("#A9E0EA")}

const ZWEMT := [
	"............oooo......",
	"...........oylyyo.....",
	"..........oyllyyyo....",
	"..........oyyywzyoSSS.",
	"..o.......oyyyzzysssS.",
	".oyo......oyyyyybSSS..",
	".oyyo......oyyyyo.....",
	".oyyyo....oyyyyo......",
	".oyyyyoooooyyyyyo.....",
	".oyyyvvvvvvyyyylyo....",
	"..oyyvvVVVvyyyylyo....",
	"..oyyyVvvvyyyyyyyo....",
	"...oyyyyyyyyyyyyo.....",
	"....ogggyyyyyygo......"]
const TRAPPELT := [
	"......................",
	"....oo......oooo......",
	"...oylo....oylyyo.....",
	"...oylyo..oyllyyyoSS..",
	"....oyyyo.oyyywzysssS.",
	"..o.ovyyyooyyyzzyoSS..",
	".oyo.oVvyyoyyyyybsSS..",
	".oyyo.oVvyyoyyyyo.....",
	".oyyyo.oovyoyyyyo.....",
	".oyyyyooooyyyyyylo....",
	"..oyyyyyyyyyyyyylo....",
	"..oyyyyyyyyyyyyyyo....",
	"...oyyyyyyyyyyyyo.....",
	"....ogggyyyyyygo......"]
const TRAPPELT_LAAG := [
	"......................",
	"............oooo......",
	"...........oylyyo.....",
	"..........oyllyyyoSS..",
	"..........oyyywzysssS.",
	"..o.......oyyyzzyoSS..",
	".oyo......oyyyyybsSS..",
	".oyyo......oyyyyo.....",
	".oyyyoooooooyyyyo.....",
	".ooovyyyyyyyyyyylo....",
	"oylyyyyvvVyyyyyylo....",
	".ooooVVVooyyyyyyyo....",
	"...oyyoooyyyyyyyo.....",
	"....ogggyyyyyygo......"]
const SLAAPT := [
	".........ooooo........",
	"........oyllyyo.......",
	"..o....oyyyyyyyo......",
	".oyo...ozyyzyyyyo.....",
	".oyyoSSSyzzyyyyyyoo...",
	".oyyysssssbyyyyyyyyo..",
	"..oyyyssSyyyvyyyyylyo.",
	"..oyyvvvvvvvVyyyyylyo.",
	"..oyyyvVVVVVyyyyyyyyo.",
	"...oyyyvvvvyyyyyyyyo..",
	"....ogggyyyyyyyyggo...",
	".....oooooooooooo....."]
const DUIKT := [
	"......oo......",
	".....oylo.....",
	"....oylyo.....",
	"...oyyyyo.....",
	"...oyyyyyo....",
	"..oyyyyyyyo...",
	"..oyyvyyyyyo..",
	".oyyvvvyyyyo..",
	".ogyyyyyyygo.."]
const KRING := [["12221....................12221", "..1222222..............222221.", "......112222222222222211......"], [".1221......................12221", "...12222................22221...", ".......11222222222222222211....."]]
const JOJO := [".ddd.", "dLLBd", "dLwBd", "dBBBd", ".ddd."]
const KURK := ["kkk", "kKk", "kkk", "KKK"]

static func _stip(img: Image, rijen: Array, x: int, y: int) -> void:
	for j in rijen.size(): for i in (rijen[j] as String).length(): if KL.has(rijen[j][i]) and Rect2i(Vector2i.ZERO, img.get_size()).has_point(Vector2i(x + i, y + j)): img.set_pixel(x + i, y + j, KL[rijen[j][i]])

static func yasmin(p := {}) -> Art.Plaat:
	var stand := str(p.get("stand", "zwemt0"))
	var img := Image.create_empty(40, 40, false, Image.FORMAT_RGBA8)
	if stand == "jojo":
		var los := Image.create_empty(5, 5, false, Image.FORMAT_RGBA8)
		_stip(los, JOJO, 0, 0)
		return Art.Plaat.new(los, -2, -2)
	const V := Vector2i(20, 28)                                  # het voetpunt op dit vel
	var rijen: Array = {"trappelt0": TRAPPELT, "trappelt1": TRAPPELT_LAAG, "slaapt": SLAAPT, "duikt": DUIKT}.get(stand, ZWEMT)
	var laag := 1 if stand in ["zwemt1", "trappelt1"] else 0
	if stand == "jojos":
		for x: int in [-5, 2]:
			for y in range(0, 3): _stip(img, ["s"], V.x + x + 2, V.y + y)
			_stip(img, JOJO, V.x + x, V.y + 2)
	var br := (rijen[0] as String).length()
	_stip(img, rijen, V.x - br / 2, V.y - rijen.size() + laag)
	if laag == 1: for x in img.get_width(): for y in range(V.y, V.y + 2): img.set_pixel(x, y, Color(0, 0, 0, 0))      # ze zakt een beetje in het water
	if p.get("kurk", false): _stip(img, KURK, V.x + 9, V.y - 11 + laag)
	if p.get("water", stand != "slaapt"):
		var k: Array = KRING[laag]
		_stip(img, k, V.x - (k[0] as String).length() / 2 - 1, V.y - 2)
		if stand == "jojos": for x: int in [-5, 2]: _stip(img, JOJO, V.x + x, V.y + 2)
	if stand.begins_with("trappelt"):
		for q: Array in ([[-13, -5], [-11, -9], [10, -4], [13, -7], [-15, -2]] if laag == 0 else [[-15, -7], [-12, -4], [12, -6], [14, -3], [9, -2]]):
			_stip(img, ["1", "2"], V.x + q[0], V.y + q[1])
	if p.get("nacht", false): for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.0: img.set_pixel(x, y, (c * Color(0.74, 0.72, 0.86)).lerp(Color("#4A4C86"), 0.16))
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), uit.position.x - V.x, uit.position.y - V.y)

static func plas(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(64, 18, false, Image.FORMAT_RGBA8)
	const V := Vector2(32, 9)
	for y in 18:
		for x in 64:
			var q := Vector2(x + 0.5, y + 0.5) - V
			var bobbel := 1.0 + 0.05 * sin(q.angle() * 3.0 + 0.6) + 0.03 * sin(q.angle() * 7.0)
			var d := Vector2(q.x / 29.5, q.y / 6.8).length() / bobbel
			if d > 1.0: continue
			var c: Color = WATER[3]
			if d > 0.93 and q.y < 0: c = WATER[5]                    # achter ligt de rand in de schaduw, voor glimt hij
			elif d > 0.92: c = WATER[1]
			elif d > 0.72: c = WATER[3] if q.y > 0 else WATER[4]
			elif d < 0.5: c = WATER[2]
			if k > 0:
				var r := Vector2(q.x / 2.0, q.y).length()
				if absf(r - (3.0 if k == 1 else 5.4)) < 0.5: c = WATER[0]
			elif int(q.y) == -2 and q.x > -19 and q.x < -7 or int(q.y) == 3 and q.x > 6 and q.x < 16 or int(q.y) == 1 and q.x > -14 and q.x < -9: c = WATER[1]
			img.set_pixel(x, y, c)
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), uit.position.x - int(V.x), uit.position.y - int(V.y))
