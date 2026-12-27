# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er voor het nagemaakte hoofdstukje 31 nog niet is, en dan toch nodig: de rots en het trapgat. Is een plek er al, dan blijft hij zoals hij is.
##   Rotsplekken.zet_klaar()      Rotsplekken.ruim_op()
## De nagemaakte plekken zijn allebei het plein nog eens, met hun eigen namen. Ze staan alleen in het geheugen. Welke namen dat zijn (dingen, borden, standpunten) staat hier: zo vraagt
## hoofdstuk31.gd ze ook aan de echte plek.

const VAN := "plein"
const PLEKKEN := {
	"rots": {"naam": "De rots", "ding": {"bakkerluik": "torendeur", "bakkerbord": "torenbord", "fontein": "mand", "was": "boot", "raambord": "zeewier", "bankje": "plas"}, "bord": {"deur": "bakker"},
		"zoom": ["bord", "deur", "mist", "mand"], "staan": {"baba": "baba_deur", "nabil": "nabil_opzij", "wachter": "nabil_deur", "stip_torendeur": "stip_fontein", "stip_mand": "stip_fontein"}, "figuur": "", "naar": "trapgat"},
	"trapgat": {"naam": "Het trapgat", "ding": {"fontein": "slak", "fonteinbord": "richel", "bakkerluik": "zomerdeur", "bakkerbord": "zomerbord", "was": "trapgat", "raambord": "raam_toren"}, "bord": {"zomer": "bakker"},
		"zoom": ["gat", "slak", "zomer"], "staan": {"baba": "baba_deur", "stip_slak": "stip_fontein", "stip_zomerdeur": "stip_fontein", "stip_trapgat": "stip_fontein"}, "figuur": "slak"}}

## Vanuit het echte trapgat kan het kind terug naar de rots, en dan moet het daar ook weer weg kunnen: een van de deuren van het plein gaat naar het trapgat.
static func _uitgang(p: Dictionary, naar: String) -> Array: return [] if naar == "" or not is_er(naar) else [(p["uitgangen"][0] as Dictionary).merged({"id": naar, "naar": naar}, true)]

static func is_er(plek: String) -> bool: return ResourceLoader.exists("res://plekken/%s/achter.png" % plek)

static func zet_klaar() -> void:
	var nep := {}
	for plek: String in PLEKKEN:
		if is_er(plek): continue
		var z: Dictionary = PLEKKEN[plek]
		var p: Dictionary = Platen._json("res://plekken/%s/plek.json" % VAN).duplicate(true)
		p.merge({"id": plek, "naam": z["naam"], "uitgangen": _uitgang(p, z.get("naar", ""))}, true)
		for d: Dictionary in p["dingen"]: d["id"] = z["ding"].get(d["id"], d["id"])
		for g: Dictionary in p["grapjes"]: for k: String in ["id", "ding"]: g[k] = z["ding"].get(g[k], g[k])
		for n: String in z["staan"]: p["staan"][n] = p["staan"][z["staan"][n]]
		Platen._plekken[plek] = p
		var q: Dictionary = Platen._json("res://plekken/%s/%s.json" % [VAN, VAN]).duplicate(true)
		for b: String in z["bord"]: q["borden"][b] = q["borden"][z["bord"][b]].duplicate()
		for s: String in z["zoom"]: q["zoom"][s] = q["zoom"]["plein"]
		if z["figuur"] != "": q[z["figuur"]] = q["nest"].duplicate()      # waar de letter verschijnt: over het ding heen (`r.verschijn("saad", "slak")`)
		Platen._punten[plek] = q
		Platen._atlassen["res://plekken/%s/dingen" % plek] = Platen._json("res://plekken/%s/dingen.json" % VAN)["platen"]
		for soort: String in ["achter", "voor", "dingen", "boven"]:
			var pad := "res://plekken/%s/%s.png" % [VAN, soort]
			if ResourceLoader.exists(pad): Platen._texturen["res://plekken/%s/%s.png" % [plek, soort]] = load(pad)
		nep[plek] = Platen.plekken()[VAN]
	if not nep.is_empty(): load("res://schermen/wereld/wereld.gd")._alle = Platen.plekken().merged(nep)

## Weer zoals het was.
static func ruim_op() -> void:
	for plek: String in PLEKKEN:
		if is_er(plek): continue
		Platen._plekken.erase(plek)
		Platen._punten.erase(plek)
		Platen._atlassen.erase("res://plekken/%s/dingen" % plek)
		for soort: String in ["achter", "voor", "dingen", "boven"]: Platen._texturen.erase("res://plekken/%s/%s.png" % [plek, soort])
	load("res://schermen/wereld/wereld.gd")._alle = {}
