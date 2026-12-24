# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Twee nagemaakte plekken voor de proeven: `nepplein` en `nephuis`. Het is de kade nog eens, met andere uitgangen en andere namen; ze staan alleen in het geheugen.
##   kade  --poort-->  nepplein  --poort-->  nephuis          en terug: rechts voorin
## In nepplein heet de paal `fontein`; in nephuis is de kruk het `fornuis`, en de pet erop de `ketel`.

const ANDERS := {
	"nepplein": {"paal": "fontein", "kruk": "bankje", "pet": "hoed", "poort": "deur", "poortbord": "deurbord"},
	"nephuis": {"kruk": "fornuis", "pet": "ketel", "poort": "trap", "poortbord": "trapbord", "stadsbord": "wand"}}
const RECHTS := {"vlak": [224, 226, 46, 84], "loop": [106, 50], "richting": "rechts"}
const ERBIJ := {"nabil_deur": [30, 42, 1], "nabil_kruk": [46, 86, 0], "baba": [58, 62, 0], "stip_plein": [27, 29, 3], "stip_kade": [88, 48, 0], "stip_nephuis": [27, 29, 3], "stip_nepplein": [88, 48, 0]}
const DEUR := {"vlak": [58, 128, 50, 66], "loop": [7, 19], "richting": "deur"}
const UITGANGEN := {
	"kade": [{"id": "plein", "naar": "nepplein"}],
	"nepplein": [{"id": "kade", "naar": "kade"}, {"id": "nephuis", "naar": "nephuis"}],
	"nephuis": [{"id": "nepplein", "naar": "nepplein"}]}
const TAS: Array[String] = ["bananen", "kwast", "ketel", "ketel_vol", "lucifers", "briefje"]      # zolang er geen plaatje van is: een ander

static func zet_klaar() -> void:
	var kade := Platen._json("res://plekken/kade/plek.json")
	for id: String in UITGANGEN:
		var p: Dictionary = kade.duplicate(true)
		var om: Dictionary = ANDERS.get(id, {})
		p["id"] = id
		for d: Dictionary in p["dingen"]: d["id"] = om.get(d["id"], d["id"])
		for g: Dictionary in p["grapjes"]: for k: String in ["id", "ding"]: g[k] = om.get(g[k], g[k])
		p["staan"].merge(ERBIJ, true)
		p["uitgangen"] = UITGANGEN[id].map(func(u: Dictionary) -> Dictionary: return u.merged(RECHTS if u["naar"] == ("kade" if id == "nepplein" else "nepplein" if id == "nephuis" else "") else DEUR))
		Platen._plekken[id] = p
		if id == "kade": continue
		var van := "res://plekken/kade/"
		var naar := "res://plekken/%s/" % id
		Platen._punten[id] = Platen.punten("kade")
		Platen._atlassen[naar + "dingen"] = Platen._json(van + "dingen.json")["platen"]
		if ResourceLoader.exists(naar + "achter.png"): continue      # in een bouw van nepbouw.sh hebben ze hun eigen beeld
		for q: Array in [["achter", "avond" if id == "nephuis" else "achter"], ["voor", "voor"], ["avond", "avond"], ["dingen", "dingen"]]: Platen._texturen[naar + "%s.png" % q[0]] = load(van + "%s.png" % q[1])
	var wereld: GDScript = load("res://schermen/wereld/wereld.gd")
	wereld._alle = Platen.plekken().merged({"nepplein": {"naam": "nepplein"}, "nephuis": {"naam": "nephuis"}})
	for n in TAS.size(): if not Platen.heeft("spul", "tas/" + TAS[n]): Platen._atlas("res://beeld/spul")["tas/" + TAS[n]] = Platen.plaat("spul", ["tas/verf", "tas/thee", "tas/pet"][n % 3])

## Weer zoals het was.
static func ruim_op() -> void:
	Platen._blijft.clear()
	for id: String in UITGANGEN: Platen._plekken.erase(id)
	load("res://schermen/wereld/wereld.gd")._alle = {}
