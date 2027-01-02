# SPDX-License-Identifier: GPL-3.0-or-later
extends WortelSpel
## Welk woord? (de vijfde deur): de stem zegt "mal'ab", en het kind tikt op het bord waar dat op staat. Er hangen vier borden: dezelfde familie in een andere vorm, en dezelfde vorm
## van een andere familie. Wie alleen de drie letters herkent weet het nog niet, en wie alleen de vorm herkent ook niet.

var _was := ""

func _opgave() -> Dictionary:
	var er := woorden()
	if er.size() < 4: return {}
	var b: Dictionary = er.filter(func(x: Dictionary) -> bool: return x["woord"] != _was).pick_random()
	_was = b["woord"]
	var zelfde_familie := er.filter(func(x: Dictionary) -> bool: return x["familie"] == b["familie"] and x["woord"] != b["woord"])
	var zelfde_vorm := er.filter(func(x: Dictionary) -> bool: return x["vorm"] == b["vorm"] and x["familie"] != b["familie"])
	var rest := er.filter(func(x: Dictionary) -> bool: return x["woord"] != b["woord"])
	for r: Array in [zelfde_familie, zelfde_vorm, rest]: r.shuffle()
	var kaarten: Array = [b]
	for x: Dictionary in zelfde_familie.slice(0, 2) + zelfde_vorm.slice(0, 1) + rest:
		if kaarten.size() < 4 and not kaarten.any(func(k: Dictionary) -> bool: return k["woord"] == x["woord"]): kaarten.append(x)
	kaarten = kaarten.map(func(x: Dictionary) -> Dictionary: return {"woord": x["woord"], "zegt": x["zegt"]})
	kaarten.shuffle()
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["woord"] == b["woord"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "hoor": b["zegt"], "na": b["zegt"], "oefent": "welk_woord"}

func _teken_boven(v: Rect2) -> void:
	if doel < 0: return
	var tekst := str(Woorden.woord(str(_kaarten[doel]["woord"]))["latijn"])
	var m := bordje_maat("", tekst)
	teken_bordje(self, Rect2(Vector2(v.get_center().x - m.x * 0.5, v.position.y + 10.0).round(), m), "", _t, false, tekst)

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_familiebord(v, str(d["woord"]), float(d["spring"]) > 0.0)
