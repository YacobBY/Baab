# SPDX-License-Identifier: GPL-3.0-or-later
class_name Woorden
extends RefCounted
## De letters, woorden en groeten van het spel, uit kern/woorden.json (gemaakt door gereedschap/woorden/spel.py; nooit met de hand).
##   Woorden.letter("baa")     {"ar": "ب", "naam": "baa", "hokje": "b", "puntjes": 1, "waar": "onder"}
##   Woorden.woord("baab")     {"ar", "teken" (met verbindingsstreepje, zo teken je het), "latijn", "nl", "leesbaar",
##                              "letters": [{"wie", "vorm", "van", "tot", "zegt" (de opname van wat hij hier zegt, met zijn teken)}], "hokjes": [{"tekst", "letters", "klank", "dik"}]}
##   Woorden.groet("marhaban") {"ar", "latijn", "nl"}      wat een dier in het Arabisch zegt: om te horen, niet om te lezen. Zijn opname: ar/groet_marhaban
static var _bron := {}
static func bron() -> Dictionary:
	if _bron.is_empty():
		_bron = JSON.parse_string(FileAccess.get_file_as_string("res://kern/woorden.json"))
		for w: Dictionary in _bron["woorden"].values(): for h: Dictionary in w["hokjes"]: h["letters"] = h["letters"].map(func(n: float) -> int: return int(n))
	return _bron
static func letter(id: String) -> Dictionary: return bron()["letters"].get(id, {})
static func woord(id: String) -> Dictionary: return bron()["woorden"].get(id, {})
static func groet(id: String) -> Dictionary: return bron()["groeten"].get(id, {})
