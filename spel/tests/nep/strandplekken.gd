# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er voor het nagemaakte hoofdstukje 16 nog niet is, en dan toch nodig: de strandpoort en de streken van Sjien. Is het er al, dan blijft het zoals het is.
##   Strandplekken.zet_klaar()      Strandplekken.ruim_op()
## De nagemaakte strandpoort is de markt nog eens, met andere namen: de pan is de steelpan, de kratten zijn de poort, en het bord van de haan is het bord erboven. Hij staat alleen in het geheugen.
## De nagemaakte Sjien is Sien met drie lichtjes erboven.

const PLEK := "strandpoort"
const VAN := "markt"
const ANDERS := {"pan": "steelpan", "kratten": "strandpoort", "haanbord": "poortbord", "dadelkraam": "theepot", "dadels": "emmer"}
const BORD := {"poort": "haan", "theepot": "dadelkraam"}
const STAAN := {"baba": "viskraam", "nabil": "nabil_rechts", "stip_steelpan": "stip_pan", "stip_strandpoort": "stip_kratten", "stip_poortbord": "stip_haanbord", "stip_theepot": "stip_dadelkraam", "stip_emmer": "stip_dadels"}
## De streken: van wie, en waar de lichtjes staan (twee naast elkaar, van rechts naar links, en een erop), in de maat van kern/letters.json.
const SJIEN := {"sjien_los": ["sien_los", "165,107 / 125,107 / 140,150"], "sjien_begin": ["sien_begin", "92,101 / 59,101 / 71,137"]}

static var _zelf_gemaakt := []

static func is_er() -> bool: return ResourceLoader.exists("res://plekken/%s/achter.png" % PLEK)

static func zet_klaar() -> void:
	for t: String in SJIEN: if not Schrijver.bron().has(t):
		Schrijver.bron()[t] = "%s / %s" % [Schrijver.bron()[SJIEN[t][0]], SJIEN[t][1]]
		_zelf_gemaakt.append(t)
	if is_er(): return
	var p: Dictionary = Platen._json("res://plekken/%s/plek.json" % VAN).duplicate(true)
	p.merge({"id": PLEK, "naam": "De strandpoort", "uitgangen": []}, true)
	for d: Dictionary in p["dingen"]:
		if d["id"] == "moenier": d.merge({"plaat": "moenier#rust", "beeld": ["moenier#rust"]}, true)
		d["id"] = ANDERS.get(d["id"], d["id"])
	for g: Dictionary in p["grapjes"]: for k: String in ["id", "ding"]: g[k] = ANDERS.get(g[k], g[k])
	for n: String in STAAN: p["staan"][n] = p["staan"][STAAN[n]]
	Platen._plekken[PLEK] = p
	var q: Dictionary = Platen._json("res://plekken/%s/%s.json" % [VAN, VAN]).duplicate(true)
	q["steelpan"] = q["pan"]
	for b: String in BORD: q["borden"][b] = q["borden"][BORD[b]]
	for z: Array in [["steelpan", "pan"], ["poort", "haan"], ["bord", "haan"], ["theepot", "dadelkraam"]]: q["zoom"][z[0]] = q["zoom"][z[1]]
	Platen._punten[PLEK] = q
	Platen._atlassen["res://plekken/%s/dingen" % PLEK] = Platen._json("res://plekken/%s/dingen.json" % VAN)["platen"]
	for soort: String in ["achter", "voor", "dingen", "boven"]:
		var pad := "res://plekken/%s/%s.png" % [VAN, soort]
		if ResourceLoader.exists(pad): Platen._texturen["res://plekken/%s/%s.png" % [PLEK, soort]] = load(pad)
	load("res://schermen/wereld/wereld.gd")._alle = Platen.plekken().merged({PLEK: Platen.plekken()[VAN]})

## Weer zoals het was.
static func ruim_op() -> void:
	for t: String in _zelf_gemaakt: Schrijver.bron().erase(t)
	_zelf_gemaakt.clear()
	if is_er(): return
	Platen._plekken.erase(PLEK)
	Platen._punten.erase(PLEK)
	Platen._atlassen.erase("res://plekken/%s/dingen" % PLEK)
	for soort: String in ["achter", "voor", "dingen", "boven"]: Platen._texturen.erase("res://plekken/%s/%s.png" % [PLEK, soort])
	load("res://schermen/wereld/wereld.gd")._alle = {}
