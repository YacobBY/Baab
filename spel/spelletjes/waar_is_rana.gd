# SPDX-License-Identifier: GPL-3.0-or-later
extends WaarSpel
## Waar is Rana? (de derde deur): de stem zegt "fie s-soendoeqi", en het kind tikt op het plaatje waar Rana in de kist zit. Er liggen vier plaatjes: hetzelfde ding met haar op een andere
## plek, en dezelfde plek bij een ander ding. Je moet dus allebei de woorden horen.

var _was := ""

func _opgave() -> Dictionary:
	var er := borden()
	if er.size() < 4: return {}
	var b: Dictionary = er.filter(func(x: Dictionary) -> bool: return x["zin"] != _was).pick_random()
	_was = b["zin"]
	var kaarten: Array = [b] + anders(er, b, 3)
	kaarten = kaarten.map(func(x: Dictionary) -> Dictionary: return {"zin": x["zin"], "zegt": x["zegt"], "beeld": beeld_van(x["ding"], x["rel"])})
	kaarten.shuffle()
	var doel_ := 0
	for i in kaarten.size(): if kaarten[i]["zin"] == b["zin"]: doel_ = i
	return {"kaarten": kaarten, "doel": doel_, "hoor": b["zegt"], "na": b["zegt"], "oefent": "waar_is_rana"}

func _teken_boven(v: Rect2) -> void:
	if doel < 0: return
	var tekst := str(Woorden.woord(str(_kaarten[doel]["zin"]))["latijn"])
	var m := bordje_maat("", tekst)
	teken_bordje(self, Rect2(Vector2(v.get_center().x - m.x * 0.5, v.position.y + 10.0).round(), m), "", _t, false, tekst)

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_waar(v, d["beeld"])
