# SPDX-License-Identifier: GPL-3.0-or-later
extends ZinSpel
## Wie deed het? (de zesde deur): er hangt een zin van drie woorden. Het kind leest hem, en tikt op wie het deed: Baba, Rana of Nabil. De naam staat midden in de zin, of aan
## het eind. Niemand zegt het voor: pas als het kind op het bord tikt, ernaast tikte of lang zoekt, zegt de stem de zin.

const WIE := ["baba", "rana", "nabil"]
var _was := ""

func _opgave() -> Dictionary:
	var er := zinnen()
	var kan := er.filter(func(x: Dictionary) -> bool: return x["zin"] != _was)
	if kan.is_empty(): return {}
	var wie_: String = WIE.filter(func(w: String) -> bool: return kan.any(func(x: Dictionary) -> bool: return x["wie"] == w)).pick_random()      # elk even vaak, ook al heeft Nabil minder zinnen
	var b: Dictionary = kan.filter(func(x: Dictionary) -> bool: return x["wie"] == wie_).pick_random()
	_was = b["zin"]
	return {"kaarten": WIE.map(func(w: String) -> Dictionary: return {"wie": w}), "doel": WIE.find(wie_), "zin": b["zin"], "help": b["zegt"], "na": b["zegt"], "oefent": "wie_deed"}

func _kol() -> int: return 3
func _boven_hoog() -> float: return minf(230.0, vrij.size.y * 0.4)
func _teken_boven(v: Rect2) -> void:
	if _op.has("zin"): teken_woordbord(Rect2(vrij.position.x + 12.0, v.position.y + 62.0, vrij.size.x - 24.0, v.size.y - 62.0), str(_op["zin"]))

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void:
	var m := minf(v.size.x, v.size.y)
	teken_plaatje(Rect2(v.get_center() - Vector2(m, m) * 0.5, Vector2(m, m)), str(d["wie"]))
