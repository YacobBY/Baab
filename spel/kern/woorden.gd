# SPDX-License-Identifier: GPL-3.0-or-later
class_name Woorden
extends RefCounted
## De letters, woorden en groeten van het spel, uit kern/woorden.json (gemaakt door gereedschap/woorden/spel.py; nooit met de hand).
##   Woorden.letter("baa")     {"ar": "ب", "naam": "baa", "hokje": "b", "puntjes": 1, "waar": "onder"}
##   Woorden.woord("baab")     {"ar", "teken" (met verbindingsstreepje, zo teken je het), "latijn", "nl", "leesbaar",
##                              "letters": [{"wie", "vorm", "van", "tot", "zegt" (de opname van wat hij hier zegt, met zijn teken)}], "hokjes": [{"tekst", "letters", "klank", "dik"}]}
##   Woorden.groet("marhaban") {"ar", "latijn", "nl"}      wat een dier in het Arabisch zegt: om te horen, niet om te lezen. Zijn opname: ar/groet_marhaban
##   Woorden.wie("naam_taa_dik")      "taa_dik": over welke letter deze opname gaat. Ook van "klank_..." en met "ar/" ervoor. Een letter kan zelf ook een streepje in zijn naam hebben
##   Woorden.zo_zeg_je("klank_baa")   "b": wat er in de ballon staat terwijl deze opname klinkt. Van een naam, een klank, een stukje (stuk_ba, stuk_sa_dik) of een woord
static var _bron := {}
static func bron() -> Dictionary:
	if _bron.is_empty():
		_bron = JSON.parse_string(FileAccess.get_file_as_string("res://kern/woorden.json"))
		for w: Dictionary in _bron["woorden"].values(): for h: Dictionary in w["hokjes"]: h["letters"] = h["letters"].map(func(n: float) -> int: return int(n))
	return _bron
static func wie(opname: String) -> String: return opname.substr(opname.find("_") + 1)
static func zo_zeg_je(opname: String) -> String:
	match opname.get_slice("_", 0):
		"naam": return str(letter(wie(opname)).get("naam", ""))
		"klank": return str(letter(wie(opname)).get("hokje", ""))
	return wie(opname).trim_suffix("_dik").replace("oeoe", "oe")      # een lange oe lees je als een korte, maar het is een andere opname: stuk_toeoe
static func letter(id: String) -> Dictionary: return bron()["letters"].get(id, {})
static func woord(id: String) -> Dictionary: return bron()["woorden"].get(id, {})
static func groet(id: String) -> Dictionary: return bron()["groeten"].get(id, {})
