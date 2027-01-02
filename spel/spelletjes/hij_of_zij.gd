# SPDX-License-Identifier: GPL-3.0-or-later
extends DoeSpel
## Wie deed het? (de vierde deur): de stem zegt een doe-woord, "fatahat". Er liggen twee kaarten: op de ene doet Nabil het, op de andere Rana. Hoor je een t aan het eind, dan was zij het.
## Hij ligt altijd links en zij rechts: het gaat om de staart van het woord.

var _was := ""

func _opgave() -> Dictionary:
	var er := woorden()
	var kan := er.filter(func(x: Dictionary) -> bool: return x["woord"] != _was)
	if kan.is_empty(): return {}
	var b: Dictionary = kan.pick_random()
	_was = b["woord"]
	var ding_ := str(DINGEN[b["doet"]].pick_random())
	var kaarten: Array = []
	for wie_: String in ["hij", "zij"]:
		var zelfde := er.filter(func(x: Dictionary) -> bool: return x["doet"] == b["doet"] and x["wie"] == wie_)
		kaarten.append({"wie": wie_, "beeld": beeld_van(wie_, b["doet"], ding_), "zegt": "" if zelfde.is_empty() else str(zelfde[0]["zegt"])})
	return {"kaarten": kaarten, "doel": 0 if b["wie"] == "hij" else 1, "woord": b["woord"], "hoor": b["zegt"], "na": b["zegt"], "oefent": "hij_of_zij"}

func _teken_boven(v: Rect2) -> void:
	if not _op.has("woord"): return
	var tekst := str(Woorden.woord(str(_op["woord"]))["latijn"])
	var m := bordje_maat("", tekst)
	teken_bordje(self, Rect2(Vector2(v.get_center().x - m.x * 0.5, v.position.y + 10.0).round(), m), "", _t, false, tekst)

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void: teken_doe(v, d["beeld"])
