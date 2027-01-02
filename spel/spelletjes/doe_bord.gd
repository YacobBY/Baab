# SPDX-License-Identifier: GPL-3.0-or-later
extends DoeSpel
## Welk bord? (de vierde deur): bovenaan gebeurt er iets: Rana doet de kist open. Eronder hangen vier borden met een doe-woord. Het kind leest ze, en tikt op het bord dat het zegt.
## Niemand zegt het voor: pas als het kind op het plaatje tikt, ernaast tikte of lang zoekt, zegt de stem het.

var _was := ""
var _beeld: DoeBeeld

func _opgave() -> Dictionary:
	var er := woorden()
	if er.size() < 4: return {}
	var b: Dictionary = er.filter(func(x: Dictionary) -> bool: return x["woord"] != _was).pick_random()
	_was = b["woord"]
	_beeld = beeld_van(b["wie"], b["doet"])
	var kaarten: Array = [b] + anders(er, b, 3)
	kaarten = kaarten.map(func(x: Dictionary) -> Dictionary: return {"woord": x["woord"], "zegt": x["zegt"]})
	kaarten.shuffle()
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["woord"] == b["woord"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "help": b["zegt"], "na": b["zegt"], "oefent": "doe_bord"}

func _boven_hoog() -> float: return minf(250.0, vrij.size.y * 0.36)
func _boven_vak() -> Rect2:
	var h := _boven_hoog() - 16.0
	var b := minf(vrij.size.x - 120.0, h * 1.1)
	return Rect2(vrij.get_center().x - b * 0.5 + 30.0, vrij.position.y + 8.0, b, h)

func _teken_boven(v: Rect2) -> void:
	if _beeld != null: teken_doe(v, _beeld)

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_woordbord(v, str(d["woord"]), Color("8a5a33"), float(d["spring"]) > 0.0)
