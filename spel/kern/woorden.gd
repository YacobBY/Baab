# SPDX-License-Identifier: GPL-3.0-or-later
class_name Woorden
extends RefCounted
## De letters en woorden van het spel, uit kern/woorden.json (gemaakt door gereedschap/woorden/spel.py; nooit met de hand).
##   Woorden.letter("baa")     {"ar": "ب", "naam": "baa", "hokje": "b", "puntjes": 1, "waar": "onder"}
##   Woorden.woord("baab")     {"ar", "teken" (met verbindingsstreepje, zo teken je het), "latijn", "nl", "letters": [...], "hokjes": [...]}
static var _bron := {}
static func bron() -> Dictionary:
	if _bron.is_empty(): _bron = JSON.parse_string(FileAccess.get_file_as_string("res://kern/woorden.json"))
	return _bron
static func letter(id: String) -> Dictionary: return bron()["letters"].get(id, {})
static func woord(id: String) -> Dictionary: return bron()["woorden"].get(id, {})
