# SPDX-License-Identifier: GPL-3.0-or-later
extends ZinSpel
## Wat gebeurde er? (de zesde deur): de stem zegt een hele zin, "fatahat Ranaa l-baab". Er liggen vier plaatjes waar iets gebeurt. Het kind tikt op wat de zin zegt: wie het deed,
## en wat. Ernaast ligt een ander die hetzelfde doet, en dezelfde die iets anders doet.

var _was := ""

func _opgave() -> Dictionary:
	var er := zinnen()
	if er.size() < 4: return {}
	var b: Dictionary = er.filter(func(x: Dictionary) -> bool: return x["zin"] != _was).pick_random()
	_was = b["zin"]
	var kaarten: Array = ([b] + andere(er, b, 3)).map(func(x: Dictionary) -> Dictionary: return {"zin": x["zin"], "zegt": x["zegt"], "beeld": beeld_van_zin(x)})
	kaarten.shuffle()
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["zin"] == b["zin"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "hoor": b["zegt"], "na": b["zegt"], "oefent": "zin_plaatje"}

func _teken_boven(v: Rect2) -> void:
	if doel < 0: return
	var tekst := str(Woorden.woord(str(_kaarten[doel]["zin"]))["latijn"])
	var ruim := vrij.size.x - 112.0                            # een zin is lang: dan staat hij er kleiner
	var maat := 30
	while maat > 16 and Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x + 62.0 > ruim: maat -= 2
	var m := Vector2(Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x + 62.0, 48.0)
	teken_bordje(self, Rect2(Vector2(vrij.position.x + 100.0, v.position.y + 10.0).round(), m), "", _t, false, tekst, maat)

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_doe(v, d["beeld"])
