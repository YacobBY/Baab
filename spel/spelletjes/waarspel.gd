# SPDX-License-Identifier: GPL-3.0-or-later
class_name WaarSpel
extends Kiesspel
## De basis van de spelletjes van de derde deur (docs/REEKS.md): het kleine woord zegt waar. Een bord heeft twee woorden (فِي الْبَيْتِ), en er hoort een plaatje bij: Rana in het huis
## (ui/waarbeeld.gd). Hier staat welke borden er zijn, welke het kind al las, en hoe zo'n plaatje op een kaart komt.

## In dit hoofdstukje leest het kind het kleine woord, of het ding, voor het eerst. Eerder komt het niet in een spelletje.
const LEEST_IN := {"fie": 51, "alaa": 52, "tahta": 52, "chalfa": 53, "amaama": 53, "fawqa": 54, "al_baabi": 55}
const LEI := Color("4a4468")
const LEI_RAND := Color("2a2340")

## De borden die er zijn, met hun opname: [{"zin": "fie_l_bajti", "rel": "in", "ding": "huis", "zegt": "ar/woord_fie_l_bajti"}]. Alleen wat het kind al las; zijn dat er te weinig, dan allemaal.
static func borden() -> Array:
	var uit: Array = []
	var alle: Dictionary = Woorden.bron()["woorden"]
	var tot := 999 if alles_open() else ver()
	for id: String in alle:
		var w: Dictionary = alle[id]
		if not w.has("woorden") or w["woorden"].size() != 2 or not ResourceLoader.exists("res://stem/ar/woord_%s.ogg" % id): continue
		var klein := str(w["woorden"][0]["woord"])
		var ding_ := str(w["woorden"][1]["woord"])
		if not Waar.REL.has(klein) or not Waar.DING.has(ding_): continue
		uit.append({"zin": id, "rel": Waar.REL[klein], "ding": Waar.DING[ding_], "zegt": "ar/woord_" + id, "ver": maxi(int(LEEST_IN.get(klein, 0)), int(LEEST_IN.get(ding_, 0)))})
	var kan := uit.filter(func(b: Dictionary) -> bool: return b["ver"] <= tot)
	return kan if kan.size() >= 4 else uit

## `n` andere borden naast `b`: eerst hetzelfde ding met een ander klein woord, dan hetzelfde kleine woord bij een ander ding. Wie maar naar een van de twee woorden kijkt weet het dan nog niet.
static func anders(er: Array, b: Dictionary, n: int) -> Array:
	var ding_ := er.filter(func(x: Dictionary) -> bool: return x["ding"] == b["ding"] and x["rel"] != b["rel"])
	var rel_ := er.filter(func(x: Dictionary) -> bool: return x["rel"] == b["rel"] and x["ding"] != b["ding"])
	var rest := er.filter(func(x: Dictionary) -> bool: return x["zin"] != b["zin"])
	for r: Array in [ding_, rel_, rest]: r.shuffle()
	var uit: Array = []
	var al: Array = [b["zin"]]
	for x: Dictionary in ding_.slice(0, 2) + rel_.slice(0, 1) + rest:
		if uit.size() < n and not x["zin"] in al:
			uit.append(x)
			al.append(x["zin"])
	return uit

static func beeld_van(ding_: String, rel_: String) -> WaarBeeld:
	var b := WaarBeeld.new()
	b.zet(ding_, rel_, true)
	return b

## Zoveel keer groter dan een kunstpixel past het plaatje in `v`, en daar staat het midden van zijn onderkant.
const BREED := 100.0
const HOOG := 104.0
static func keer(v: Rect2) -> float: return minf(v.size.x / BREED, v.size.y / HOOG)
static func voet(v: Rect2) -> Vector2: return Vector2(v.get_center().x, minf(v.end.y - 10.0 * keer(v), v.get_center().y + HOOG * 0.5 * keer(v) - 6.0 * keer(v))).round()

## Een donker bordje met het plaatje erop.
func teken_waar(v: Rect2, b: WaarBeeld) -> void:
	draw_rect(v.grow(3), LEI_RAND)
	draw_rect(v, LEI)
	var k := keer(v)
	draw_set_transform(voet(v), 0.0, Vector2(k, k))
	b.teken(self, 84.0, _t)
	draw_set_transform(Vector2.ZERO)
