# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er voor het nagemaakte hoofdstukje 26 nog niet is, en dan toch nodig: de zeepoort. Is de plek er al, dan blijft hij zoals hij is.
##   Zeeplekken.zet_klaar()      Zeeplekken.ruim_op()
## De nagemaakte plek is het plein nog eens, met de namen van de zeepoort. Hij staat alleen in het geheugen.

const PLEK := "zeepoort"
const VAN := "plein"
const ANDERS := {"bakkerluik": "zeepoort", "bakkerbord": "poortbord", "fontein": "honingpot", "fonteinbord": "kar", "was": "boot", "raambord": "haak", "deurbord": "schelpen", "bankje": "theeglas"}
const BORD := {"poort": "bakker", "pot": "fontein", "zeil": "deur"}
const ZOOM := {"bord": "plein", "haak": "plein", "poort": "plein", "pot": "plein", "kar": "plein", "zeil": "plein", "toren": "plein", "water": "plein"}
const STAAN := {"baba": "baba_deur", "baba_haak": "baba_deur", "nabil": "nabil_opzij", "rana": "nabil_deur", "stip_haak": "stip_fontein", "stip_zeepoort": "stip_fontein", "stip_honingpot": "stip_fontein", "stip_schelpen": "stip_fontein"}

static func is_er() -> bool: return ResourceLoader.exists("res://plekken/%s/achter.png" % PLEK)

static func zet_klaar() -> void:
	if is_er(): return
	var p: Dictionary = Platen._json("res://plekken/%s/plek.json" % VAN).duplicate(true)
	p.merge({"id": PLEK, "naam": "De zeepoort", "uitgangen": []}, true)
	for d: Dictionary in p["dingen"]: d["id"] = ANDERS.get(d["id"], d["id"])
	for g: Dictionary in p["grapjes"]: for k: String in ["id", "ding"]: g[k] = ANDERS.get(g[k], g[k])
	for n: String in STAAN: p["staan"][n] = p["staan"][STAAN[n]]
	Platen._plekken[PLEK] = p
	var q: Dictionary = Platen._json("res://plekken/%s/%s.json" % [VAN, VAN]).duplicate(true)
	for b: String in BORD: q["borden"][b] = q["borden"][BORD[b]].duplicate()
	for z: String in ZOOM: q["zoom"][z] = q["zoom"][ZOOM[z]]
	q["haak"] = q["nest"].duplicate()                        # waar de diepe Haa verschijnt: over de haak heen (`r.verschijn("haa_dik", "haak")`)
	Platen._punten[PLEK] = q
	Platen._atlassen["res://plekken/%s/dingen" % PLEK] = Platen._json("res://plekken/%s/dingen.json" % VAN)["platen"]
	for soort: String in ["achter", "voor", "dingen", "boven"]:
		var pad := "res://plekken/%s/%s.png" % [VAN, soort]
		if ResourceLoader.exists(pad): Platen._texturen["res://plekken/%s/%s.png" % [PLEK, soort]] = load(pad)
	load("res://schermen/wereld/wereld.gd")._alle = Platen.plekken().merged({PLEK: Platen.plekken()[VAN]})

## Weer zoals het was.
static func ruim_op() -> void:
	if is_er(): return
	Platen._plekken.erase(PLEK)
	Platen._punten.erase(PLEK)
	Platen._atlassen.erase("res://plekken/%s/dingen" % PLEK)
	for soort: String in ["achter", "voor", "dingen", "boven"]: Platen._texturen.erase("res://plekken/%s/%s.png" % [PLEK, soort])
	load("res://schermen/wereld/wereld.gd")._alle = {}
