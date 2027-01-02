# SPDX-License-Identifier: GPL-3.0-or-later
extends ZinSpel
## Welke zin? (de zesde deur): bovenaan gebeurt er iets: Rana doet de kist open. Eronder hangen drie zinnen. Het kind leest ze, en tikt op de zin die het zegt.
## Niemand zegt het voor: pas als het kind op het plaatje tikt, ernaast tikte of lang zoekt, zegt de stem de zin.

var _was := ""
var _beeld: DoeBeeld

func _opgave() -> Dictionary:
	var er := zinnen()
	if er.size() < 3: return {}
	var b: Dictionary = er.filter(func(x: Dictionary) -> bool: return x["zin"] != _was).pick_random()
	_was = b["zin"]
	_beeld = beeld_van_zin(b)
	var kaarten: Array = ([b] + andere(er, b, 2)).map(func(x: Dictionary) -> Dictionary: return {"zin": x["zin"], "zegt": x["zegt"]})
	kaarten.shuffle()
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["zin"] == b["zin"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "help": b["zegt"], "na": b["zegt"], "oefent": "plaatje_zin"}

func _boven_hoog() -> float: return minf(250.0, vrij.size.y * 0.36)
func _boven_vak() -> Rect2:
	var h := _boven_hoog() - 16.0
	var b := minf(vrij.size.x - 120.0, h * 1.1)
	return Rect2(vrij.get_center().x - b * 0.5 + 30.0, vrij.position.y + 8.0, b, h)
func _vak(i: int) -> Rect2: return rij_vak(i, _kaarten.size(), vrij.position.y + _boven_hoog())

func _teken_boven(v: Rect2) -> void:
	if _beeld != null: teken_doe(v, _beeld)

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_woordbord(v, str(d["zin"]), Color("8a5a33"), float(d["spring"]) > 0.0)
