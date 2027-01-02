# SPDX-License-Identifier: GPL-3.0-or-later
extends WaarSpel
## Welk bord? (de derde deur): bovenaan zit Rana ergens, onder het bed bijvoorbeeld. Eronder hangen vier borden. Het kind leest ze, en tikt op het bord dat zegt waar ze zit.
## Niemand zegt het voor: pas als het kind op het plaatje tikt, ernaast tikte of lang zoekt, zegt de stem het.

var _was := ""
var _beeld: WaarBeeld

func _opgave() -> Dictionary:
	var er := borden()
	if er.size() < 4: return {}
	var b: Dictionary = er.filter(func(x: Dictionary) -> bool: return x["zin"] != _was).pick_random()
	_was = b["zin"]
	_beeld = beeld_van(b["ding"], b["rel"])
	var kaarten: Array = [b] + anders(er, b, 3)
	kaarten = kaarten.map(func(x: Dictionary) -> Dictionary: return {"zin": x["zin"], "zegt": x["zegt"]})
	kaarten.shuffle()
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["zin"] == b["zin"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "help": b["zegt"], "na": b["zegt"], "oefent": "lees_waar"}

func _boven_hoog() -> float: return minf(250.0, vrij.size.y * 0.36)
func _boven_vak() -> Rect2:
	var h := _boven_hoog() - 16.0
	var b := minf(vrij.size.x - 120.0, h * 1.1)
	return Rect2(vrij.get_center().x - b * 0.5 + 30.0, vrij.position.y + 8.0, b, h)
## Vier brede borden onder elkaar: een bord met twee woorden is breed.
func _vak(i: int) -> Rect2:
	var top := vrij.position.y + _boven_hoog()
	var stap := (vrij.end.y - top - 12.0) / maxi(1, _kaarten.size())
	var m := Vector2(minf(vrij.size.x - 28.0, 440.0), minf(stap - 12.0, 112.0))
	return Rect2((Vector2(vrij.get_center().x, top + (i + 0.5) * stap) - m * 0.5).round(), m.round())

func _teken_boven(v: Rect2) -> void:
	if _beeld != null: teken_waar(v, _beeld)

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_woordbord(v, str(d["zin"]), Color("8a5a33"), float(d["spring"]) > 0.0)
