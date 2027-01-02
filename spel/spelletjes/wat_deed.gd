# SPDX-License-Identifier: GPL-3.0-or-later
extends DoeSpel
## Wat gebeurde er? (de vierde deur): bovenaan hangt een doe-woord. Het kind leest het, en tikt op het plaatje waar dat gebeurt: wie het doet, en wat.
## Niemand zegt het voor: pas als het kind op het bord tikt, ernaast tikte of lang zoekt, zegt de stem het.

var _was := ""

func _opgave() -> Dictionary:
	var er := woorden()
	if er.size() < 4: return {}
	var b: Dictionary = er.filter(func(x: Dictionary) -> bool: return x["woord"] != _was).pick_random()
	_was = b["woord"]
	var kaarten: Array = [b] + anders(er, b, 3)
	kaarten = kaarten.map(func(x: Dictionary) -> Dictionary: return {"woord": x["woord"], "zegt": x["zegt"], "beeld": beeld_van(x["wie"], x["doet"])})
	kaarten.shuffle()
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["woord"] == b["woord"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "woord": b["woord"], "help": b["zegt"], "na": b["zegt"], "oefent": "wat_deed"}

func _boven_hoog() -> float: return minf(190.0, vrij.size.y * 0.3)
func _boven_vak() -> Rect2: return Rect2(vrij.position.x + 100.0, vrij.position.y + 8.0, vrij.size.x - 112.0, _boven_hoog() - 16.0)
func _teken_boven(v: Rect2) -> void:
	if _op.has("woord"): teken_woordbord(v, str(_op["woord"]))

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_doe(v, d["beeld"])
