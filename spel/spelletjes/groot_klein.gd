# SPDX-License-Identifier: GPL-3.0-or-later
extends Kiesspel
## Groot of klein (de tweede deur): er hangt een zin van twee woorden, "de deur is klein", en er liggen vier plaatjes: een grote en een kleine deur, een groot en een klein huis. Het kind leest
## de zin zelf, en tikt op het plaatje dat erbij hoort. Dan zegt de stem de zin. Hier wordt niets voorgezegd: het is lezen en begrijpen.

const GROOT := "kabieroen"
const KLEIN := "saghieroen"
var _was := ""

## De zinnen die er zijn: {ding (het grondwoord): {"groot": zin, "klein": zin}}.
static func zinnen() -> Dictionary:
	var uit := {}
	var alle: Dictionary = Woorden.bron()["woorden"]
	for id: String in alle:
		var w: Dictionary = alle[id]
		if not w.has("woorden") or w["woorden"].size() != 2 or not ResourceLoader.exists("res://stem/ar/woord_%s.ogg" % id): continue
		var eerste: Dictionary = Woorden.woord(str(w["woorden"][0]["woord"]))
		var hoe := str(w["woorden"][1]["woord"])
		if eerste.get("regel", "") != "de" or not hoe in [GROOT, KLEIN]: continue
		if not uit.has(eerste["grond"]): uit[eerste["grond"]] = {}
		uit[eerste["grond"]]["groot" if hoe == GROOT else "klein"] = id
	return uit

func _opgave() -> Dictionary:
	var er := zinnen()
	var kan: Array = er.keys().filter(func(g: String) -> bool: return er[g].size() == 2)
	if kan.size() < 2: return {}
	kan.shuffle()
	var kaarten: Array = []
	for g: String in kan.slice(0, 2): for hoe: String in ["groot", "klein"]: kaarten.append({"ding": str(Woorden.woord(g).get("plaatje", "")), "hoe": hoe, "zin": er[g][hoe]})
	kaarten.shuffle()
	var doel_ := range(4).filter(func(i: int) -> bool: return kaarten[i]["zin"] != _was).pick_random() as int
	_was = kaarten[doel_]["zin"]
	return {"kaarten": kaarten, "doel": doel_, "na": "ar/woord_" + str(kaarten[doel_]["zin"]), "oefent": "groot_klein"}

func _boven_hoog() -> float: return minf(220.0, vrij.size.y * 0.38)
func _teken_boven(v: Rect2) -> void:
	if doel < 0: return
	teken_woordbord(Rect2(vrij.position.x + 12.0, v.position.y + 62.0, vrij.size.x - 24.0, v.size.y - 62.0), str(_kaarten[doel]["zin"]))

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_plaatje(v, str(d["ding"]), 1.0 if d["hoe"] == "groot" else 0.42)
