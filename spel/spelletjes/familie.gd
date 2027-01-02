# SPDX-License-Identifier: GPL-3.0-or-later
extends WortelSpel
## Wie hoort erbij? (de vijfde deur): bovenaan hangt een woord. Eronder hangen vier borden, en een daarvan is van dezelfde familie: dezelfde drie letters, in een andere vorm.
## De andere drie hebben dezelfde vorm als het goede, dus aan de vorm zie je het niet: je moet de drie letters zoeken.

var _was := ""

func _opgave() -> Dictionary:
	var er := woorden()
	var kan := er.filter(func(x: Dictionary) -> bool: return x["woord"] != _was and er.any(func(y: Dictionary) -> bool: return y["familie"] == x["familie"] and y["woord"] != x["woord"]))
	if kan.is_empty(): return {}
	var boven: Dictionary = kan.pick_random()
	_was = boven["woord"]
	var goed: Dictionary = er.filter(func(y: Dictionary) -> bool: return y["familie"] == boven["familie"] and y["woord"] != boven["woord"]).pick_random()
	var rest := er.filter(func(y: Dictionary) -> bool: return y["familie"] != boven["familie"])
	rest.shuffle()
	rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["vorm"] == goed["vorm"]) > int(b["vorm"] == goed["vorm"]))      # eerst wie dezelfde vorm heeft
	var naast: Array = []
	var al := {}
	for y: Dictionary in rest:                                   # van elke andere familie hoogstens een
		if naast.size() < 3 and not al.has(y["familie"]):
			naast.append(y)
			al[y["familie"]] = true
	var kaarten: Array = ([goed] + naast).map(func(x: Dictionary) -> Dictionary: return {"woord": x["woord"], "zegt": x["zegt"]})
	kaarten.shuffle()
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["woord"] == goed["woord"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "woord": boven["woord"], "help": boven["zegt"], "na": goed["zegt"], "oefent": "familie"}

func _boven_hoog() -> float: return minf(190.0, vrij.size.y * 0.3)
func _boven_vak() -> Rect2: return Rect2(vrij.position.x + 100.0, vrij.position.y + 8.0, vrij.size.x - 112.0, _boven_hoog() - 16.0)
func _teken_boven(v: Rect2) -> void:
	if _op.has("woord"): teken_woordbord(v, str(_op["woord"]), Color("7a4a3a"))

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_familiebord(v, str(d["woord"]), float(d["spring"]) > 0.0)
