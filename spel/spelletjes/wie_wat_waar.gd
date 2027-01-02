# SPDX-License-Identifier: GPL-3.0-or-later
extends WortelSpel
## Wie, wat of waar? (de vijfde deur): er hangt een woord. Staat er een Alif na de eerste letter, dan is het wie het doet. Met Miem ervoor en Waaw voor de laatste: wat gedaan is.
## Alleen Miem ervoor: waar het gebeurt. Het kind kijkt naar de vorm en tikt op het plaatje: iemand, een pakje of een huis. Pas daarna zegt de stem het woord.

const KAART := [["wie", "hij"], ["wat", "pakje"], ["waar", "huis"]]
var _was := ""

func _opgave() -> Dictionary:
	var kan := woorden().filter(func(x: Dictionary) -> bool: return x["vorm"] in ["wie", "wat", "waar"] and x["woord"] != _was)
	if kan.is_empty(): return {}
	var vormen_ := {}
	for x: Dictionary in kan: vormen_[x["vorm"]] = true
	var vorm: String = vormen_.keys().pick_random()                 # elke vorm even vaak, ook als er van de ene meer woorden zijn
	var b: Dictionary = kan.filter(func(x: Dictionary) -> bool: return x["vorm"] == vorm).pick_random()
	_was = b["woord"]
	var doel_ := 0
	for i in KAART.size(): if KAART[i][0] == vorm: doel_ = i
	return {"kaarten": KAART.map(func(k: Array) -> Dictionary: return {"vorm": k[0], "plaatje": k[1]}), "doel": doel_, "woord": b["woord"], "na": b["zegt"], "oefent": "wie_wat_waar"}

func _kol() -> int: return 3
func _boven_hoog() -> float: return minf(240.0, vrij.size.y * 0.42)
func _teken_boven(v: Rect2) -> void:
	if not _op.has("woord"): return
	teken_woordbord(Rect2(vrij.position.x + 16.0, v.position.y + 62.0, vrij.size.x - 32.0, v.size.y - 62.0), str(_op["woord"]))

func _teken_kaart(_i: int, v: Rect2, d: Dictionary) -> void:
	var m := minf(v.size.x, v.size.y)
	teken_plaatje(Rect2(v.get_center() - Vector2(m, m) * 0.5, Vector2(m, m)), str(d["plaatje"]))
