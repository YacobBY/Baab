# SPDX-License-Identifier: GPL-3.0-or-later
class_name Zinnen
extends RefCounted
## Alles wat er in het Nederlands gezegd wordt (verhaal/zinnen.json), en welke stem welk stukje zegt. De Nederlandse stemmen zeggen de Nederlandse woorden; een letter en een
## Arabisch leeswoord zegt de Arabische stem, ook midden in een zin. Zo'n plek staat in `tekst` tussen accolades: "Hij heet {Baa}.", of met de opname erbij: "{Baab|woord_baab}.
## Dat is een deur." Zonder opname erbij is het de naam van die letter (naam_baa).
##   Zinnen.van("hij_heet_baa")       {"wie": "stip", "tekst": "Hij heet {Baa}.", "gevoel": "blij"}
##   Zinnen.tekst("hij_heet_baa")     "Hij heet Baa."                                   voor in de ballon
##   Zinnen.delen("hij_heet_baa")     ["nl/hij_heet_baa-1", "ar/naam_baa"]              de opnames, na elkaar
## Zijn de Nederlandse stukjes (-1, -2) nog niet los opgenomen, dan klinkt de hele zin zoals hij er was: ["nl/hij_heet_baa"].
static var _bron := {}

static func alle() -> Dictionary:
	if _bron.is_empty(): _bron = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/zinnen.json"))["zinnen"]
	return _bron

static func van(id: String) -> Dictionary: return alle().get(id, {})

## De zin in stukken: [["nl", "Hij heet"], ["ar", "naam_baa", "Baa"], ...]. Een stuk met alleen leestekens hoort bij wat ervoor staat.
static func stukken(tekst_: String) -> Array:
	var uit := []
	for i in tekst_.split("{").size():
		var deel := tekst_.split("{")[i]
		if i > 0:
			var plek := deel.get_slice("}", 0)
			uit.append(["ar", plek.get_slice("|", 1) if "|" in plek else "naam_" + plek.to_lower(), plek.get_slice("|", 0)])
			deel = deel.get_slice("}", 1)
		if deel.strip_edges().lstrip(".,!?:… ") != "": uit.append(["nl", deel.strip_edges()])
	return uit

static func tekst(id: String) -> String:
	var t := str(van(id).get("tekst", ""))
	var uit := ""
	for i in t.split("{").size():
		var deel := t.split("{")[i]
		uit += deel if i == 0 else deel.get_slice("}", 0).get_slice("|", 0) + deel.get_slice("}", 1)
	return uit

static func delen(id: String) -> Array[String]:
	var uit: Array[String] = []
	var s := stukken(str(van(id).get("tekst", "")))
	if not s.any(func(d: Array) -> bool: return d[0] == "ar"): return ["nl/" + id]
	var nr := 0
	for d: Array in s:
		if d[0] == "nl": nr += 1
		uit.append("ar/" + str(d[1]) if d[0] == "ar" else "nl/%s-%d" % [id, nr])
	if nr > 0 and not is_er(uit.filter(func(q: String) -> bool: return q.begins_with("nl/"))[0]) and is_er("nl/" + id): return ["nl/" + id]
	return uit

static func is_er(opname: String) -> bool: return ResourceLoader.exists("res://stem/%s.ogg" % opname)

## Het Nederlandse stukje dat bij een opname hoort: "nl/hij_heet_baa-1" -> "Hij heet". Voor wie wil weten hoe lang het ongeveer duurt als hij er nog niet is.
static func woorden_van(opname: String) -> String:
	var id := opname.trim_prefix("nl/")
	if not "-" in id: return tekst(id)
	var nl := stukken(str(van(id.get_slice("-", 0)).get("tekst", ""))).filter(func(d: Array) -> bool: return d[0] == "nl")
	var nr := int(id.get_slice("-", 1))
	return str(nl[nr - 1][1]) if nr >= 1 and nr <= nl.size() else ""
