# SPDX-License-Identifier: GPL-3.0-or-later
class_name WortelSpel
extends Kiesspel
## De basis van de spelletjes van de vijfde deur (docs/REEKS.md): drie letters zijn een familie, en de vorm eromheen zegt wie het doet, wat gedaan is of waar het gebeurt
## (kern/regie/wortel.gd). Hier staat welke woorden er zijn en welke het kind al las.

## In dit hoofdstukje leest het kind de familie voor het eerst; de andere families komen erbij als verhaal 17 uit is.
const LEEST_IN := {"schrijven": 81, "spelen": 84, "opendoen": 85}
const VORM_IN := {"wat": 82, "waar": 83}
const LATER := 85

## De woorden die er zijn, met hun opname: [{"woord": "maktab", "familie": "schrijven", "vorm": "waar", "zegt": "ar/woord_maktab"}]. Alleen wat het kind al las; zijn dat er te weinig, dan allemaal.
static func woorden() -> Array:
	var uit: Array = []
	var tot := 999 if alles_open() else ver()
	for f: String in Wortel.FAMILIES:
		var fam: Dictionary = Wortel.FAMILIES[f]
		for vorm: String in fam: for id: String in ([] if vorm == "drie" else fam[vorm] if vorm == "ook" else [fam[vorm]]):
			if not Woorden.bron()["woorden"].has(id) or not ResourceLoader.exists("res://stem/ar/woord_%s.ogg" % id): continue
			uit.append({"woord": id, "familie": f, "vorm": vorm, "zegt": "ar/woord_" + id, "ver": maxi(int(LEEST_IN.get(f, LATER)), int(VORM_IN.get(vorm, 0)))})
	var kan := uit.filter(func(b: Dictionary) -> bool: return b["ver"] <= tot)
	return kan if kan.size() >= 6 and _families(kan) >= 2 else uit
static func _families(er: Array) -> int:
	var f := {}
	for b: Dictionary in er: f[b["familie"]] = true
	return f.size()

## Een bord met een woord; de drie letters van zijn familie lichten op als `licht` aan is.
func teken_familiebord(v: Rect2, woord: String, aan := false) -> void: teken_woordbord(v, woord, Color("6f4a2b") if not aan else Color("8a5a33"), aan)
