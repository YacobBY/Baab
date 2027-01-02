# SPDX-License-Identifier: GPL-3.0-or-later
class_name ZinSpel
extends DoeSpel
## De basis van de spelletjes van de zesde deur (docs/REEKS.md): een zin zegt wat er gebeurde en wie het deed (فَتَحَ بَابَا الْبَابَ, Baba deed de deur open). Aan het eind van de zin
## stop je. Hier staat welke zinnen er zijn, en hoe zo'n zin breed op een bord komt.

## De zinnen die er zijn, met hun opname: [{"zin": "fataha_baabaa_l_baab", "wie": "baba", "doet": "opent", "ding": "deur", "zegt": "ar/woord_..."}]. Alleen zinnen waar een naam in staat.
static func zinnen() -> Array:
	var uit: Array = []
	var alle: Dictionary = Woorden.bron()["woorden"]
	for id: String in alle:
		var w: Dictionary = alle[id]
		if not w.get("stop", false) or not ResourceLoader.exists("res://stem/ar/woord_%s.ogg" % id): continue
		var q := Doe.van(id)
		if q[1] == "" or not Doe.NAAM.values().has(q[0]): continue
		uit.append({"zin": id, "wie": q[0], "doet": q[1], "ding": q[2], "zegt": "ar/woord_" + id})
	return uit

## `n` andere zinnen naast `b`: eerst waar een ander hetzelfde deed, dan waar dezelfde iets anders deed.
static func andere(er: Array, b: Dictionary, n: int) -> Array:
	var zelfde_daad := er.filter(func(x: Dictionary) -> bool: return x["doet"] == b["doet"] and x["ding"] == b["ding"] and x["wie"] != b["wie"])
	var zelfde_wie := er.filter(func(x: Dictionary) -> bool: return x["wie"] == b["wie"] and x["zin"] != b["zin"])
	var rest := er.filter(func(x: Dictionary) -> bool: return x["zin"] != b["zin"])
	for r: Array in [zelfde_daad, zelfde_wie, rest]: r.shuffle()
	var uit: Array = []
	var al: Array = [b["zin"]]
	for x: Dictionary in zelfde_daad.slice(0, 1) + zelfde_wie.slice(0, 2) + rest:
		if uit.size() < n and not x["zin"] in al:
			uit.append(x)
			al.append(x["zin"])
	return uit

static func beeld_van_zin(b: Dictionary) -> DoeBeeld: return beeld_van(str(b["wie"]), str(b["doet"]), str(b["ding"]))

## Brede borden onder elkaar: een zin is breed.
func rij_vak(i: int, n: int, top: float) -> Rect2:
	var stap := (vrij.end.y - top - 12.0) / maxi(1, n)
	var m := Vector2(minf(vrij.size.x - 24.0, 460.0), minf(stap - 12.0, 120.0))
	return Rect2((Vector2(vrij.get_center().x, top + (i + 0.5) * stap) - m * 0.5).round(), m.round())
