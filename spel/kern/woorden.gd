# SPDX-License-Identifier: GPL-3.0-or-later
class_name Woorden
extends RefCounted
## De letters, woorden en groeten van het spel, uit kern/woorden.json (gemaakt door gereedschap/woorden/spel.py; nooit met de hand).
##   Woorden.letter("baa")     {"ar": "ب", "naam": "baa", "hokje": "b", "puntjes": 1, "waar": "onder"}
##   Woorden.woord("baab")     {"ar", "teken" (met verbindingsstreepje, zo teken je het), "latijn", "nl", "leesbaar",
##                              "letters": [{"wie", "vorm", "van", "tot", "zegt" (de opname van wat hij hier zegt, met zijn teken)}], "hokjes": [{"tekst", "letters", "klank", "dik"}]}
##   Woorden.woord("man_anta") twee woorden op een bord: hetzelfde, met een spatie in "teken" en "latijn", en "woorden": [{"woord": "man", "letters": [0, 1], "hokjes": [0, 1]}, {"woord": "anta", ...}]
##   Woorden.groet("marhaban") {"ar", "latijn", "nl"}      wat een dier in het Arabisch zegt: om te horen, niet om te lezen. Zijn opname: ar/groet_marhaban
##   Woorden.wie("naam_taa_dik")      "taa_dik": over welke letter deze opname gaat. Ook van "klank_..." en met "ar/" ervoor. Een letter kan zelf ook een streepje in zijn naam hebben
##   Woorden.zo_zeg_je("klank_baa")   "b": wat er in de ballon staat terwijl deze opname klinkt. Van een naam, een klank, een stukje (stuk_ba, stuk_sa_dik, stuk_a_ajn) of een woord
##   Woorden.dik("naam_saad")         true: in de ballon staat hij dan dik, zoals in de hokjes
##   Woorden.mag_naast("zaaj", "alif")      mag alif achter zaaj komen, als het kind zelf twee letters naast elkaar zet (de knikkerbaan)? false = samen lees je dan iets anders: maak de plank
##                              weer leeg, en laat het kind de tweede opnieuw kiezen. Nooit fout, en niemand zegt er iets van. Vraag het zodra je weet welke letter het wordt
##   Woorden.deeg("kop")       {"letters": {"boven1": "chaa", "onder1": "djiem"}, "naast": ["boot", ...]}      een letter van deeg zonder lichtjes (strooien, verhaal 5): wie het met welke lichtjes
##                              wordt ("0" = zonder; staat het er niet, dan slaapt hij nog of wordt het een grappig broodje), en welke vormen er LINKS van mogen liggen. De vormen: Woorden.bron()["deeg"]
static var _bron := {}
static func bron() -> Dictionary:
	if _bron.is_empty():
		_bron = JSON.parse_string(FileAccess.get_file_as_string("res://kern/woorden.json"))
		for w: Dictionary in _bron["woorden"].values():
			for h: Dictionary in w["hokjes"]: h["letters"] = h["letters"].map(func(n: float) -> int: return int(n))
			_knuffelt(w["letters"])
			for q: Dictionary in w.get("woorden", []): for wat: String in ["letters", "hokjes"]: q[wat] = q[wat].map(func(n: float) -> int: return int(n))
	return _bron
## Staat Alif achter een Laam die vooraan staat, dan vallen ze elkaar in de armen: لا. Dat is een eigen vorm, voor allebei: "knuffel" (Schrijver: laam_knuffel, alif_knuffel).
static func _knuffelt(ls: Array) -> void:
	for i in range(1, ls.size()): if ls[i]["wie"] == "alif" and ls[i - 1]["wie"] == "laam" and ls[i - 1]["vorm"] == "begin": for k: int in [i - 1, i]: ls[k]["vorm"] = "knuffel"
static func wie(opname: String) -> String: return opname.substr(opname.find("_") + 1)
static func zo_zeg_je(opname: String) -> String:
	match opname.get_slice("_", 0):
		"naam": return str(letter(wie(opname)).get("naam", ""))
		"klank": return str(letter(wie(opname)).get("hokje", ""))
		"woord": return str(woord(wie(opname)).get("latijn", wie(opname)))
	var zeg := wie(opname)
	for haakje: String in ["_ajn", "_hamza"]: if zeg.ends_with(haakje): zeg = "'" + zeg.trim_suffix(haakje)      # stuk_a_ajn: in een hokje staat voor Ajn en voor het hikje een haakje
	return zeg.trim_suffix("_dik").replace("oeoe", "oe")      # een lange oe lees je als een korte, maar het is een andere opname: stuk_toeoe
## De opname van zijn naam: "naam_baa". Het vogeltje alleen heeft geen naam: dat hikt. En Jaa zonder lichtjes (verhaal 7) heeft geen eigen opnames: hij heet Jaa, en zegt aa, net als Alif.
const HEET_ALS := {"naam_hamza": "klank_hamza", "naam_jaa_kaal": "naam_jaa", "klank_jaa_kaal": "klank_alif"}
static func naam_van(wat: String) -> String: return HEET_ALS.get(wat, wat)
## Staat deze klank dik in de ballon? Dat zijn de letters die in het hokje ook dik staan (Schrift.DIKKE). De naam van Ajn staat gewoon: dan klinkt er geen haakje.
static func dik(opname: String) -> bool:
	if opname.begins_with("stuk_"): return opname.ends_with("_dik") or opname.ends_with("_ajn")
	return (opname.begins_with("klank_") or opname.begins_with("naam_")) and wie(opname) in Schrift.DIKKE and opname != "naam_ajn"
static func letter(id: String) -> Dictionary: return bron()["letters"].get(id, {})
## Hoe een woord heet, en zijn opname (woord_<id>). Dat is zijn latijn, maar zonder haakjes: van "ma'a" is het ma_a. Alleen als het anders is staat er "id" bij.
static func id(w: Dictionary) -> String: return str(w.get("id", w["latijn"]))
static func woord(id: String) -> Dictionary: return bron()["woorden"].get(id, {})
static func groet(id: String) -> Dictionary: return bron()["groeten"].get(id, {})
static func deeg(vorm: String) -> Dictionary: return bron()["deeg"].get(vorm, {})
static func mag_naast(eerste: String, tweede: String) -> bool: return tweede in bron()["paren"].get(eerste, [])
