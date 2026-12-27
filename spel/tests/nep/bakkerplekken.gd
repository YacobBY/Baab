# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er voor het nagemaakte hoofdstukje 21 nog niet is, en dan toch nodig: het pleintje voor de bakker en de streken van Chaa en van Zaaj achteraan. Is het er al, dan blijft het zoals het is.
##   Bakkerplekken.zet_klaar()      Bakkerplekken.ruim_op()
## De nagemaakte plek is het plein nog eens, met andere namen. Hij staat alleen in het geheugen. De nagemaakte Chaa is een schuine kop met een ronde buik eronder: niet mooi, wel te schrijven.

const PLEK := "bakker"
const VAN := "plein"
const ANDERS := {"bakkerluik": "luik", "fontein": "toonbank", "fonteinbord": "brood", "was": "meelzak", "raambord": "schoorsteen", "deurbord": "haak"}
const BORD := {"vlaggetje": "fontein"}
const ZOOM := {"luik": "plein", "bakkerbord": "plein", "brood": "plein"}
const STAAN := {"bakker": "fontein", "nabil": "nabil_opzij", "stip_luik": "stip_fontein", "stip_brood": "stip_fontein", "stip_bakkerbord": "stip_fontein"}
## De streken, in de maat van kern/letters.json.
const STREKEN := {"chaa_los": "12,62 22,72 62,66 100,68 60,50 28,18 24,-18 48,-44 92,-40 / 58,100", "chaa_begin": "104,62 88,74 60,62 36,40 60,14 30,4 0,2 / 66,104", "zaaj_eind": "101,14 78,12 65,-33 26,-59 -14,-55 / 66,78"}

static var _zelf_gemaakt := []

static func is_er() -> bool: return ResourceLoader.exists("res://plekken/%s/achter.png" % PLEK)

static func zet_klaar() -> void:
	for t: String in STREKEN: if not Schrijver.bron().has(t):
		Schrijver.bron()[t] = STREKEN[t]
		_zelf_gemaakt.append(t)
	if is_er(): return
	var p: Dictionary = Platen._json("res://plekken/%s/plek.json" % VAN).duplicate(true)
	p.merge({"id": PLEK, "naam": "Voor de bakker", "uitgangen": []}, true)
	for d: Dictionary in p["dingen"]: d["id"] = ANDERS.get(d["id"], d["id"])
	for g: Dictionary in p["grapjes"]: for k: String in ["id", "ding"]: g[k] = ANDERS.get(g[k], g[k])
	for n: String in STAAN: p["staan"][n] = p["staan"][STAAN[n]]
	Platen._plekken[PLEK] = p
	var q: Dictionary = Platen._json("res://plekken/%s/%s.json" % [VAN, VAN]).duplicate(true)
	for b: String in BORD: q["borden"][b] = q["borden"][BORD[b]].duplicate()
	for z: String in ZOOM: q["zoom"][z] = q["zoom"][ZOOM[z]]
	q["gans"] = q["nest"].duplicate()                        # waar Chaa verschijnt: over de slapende bakker heen (`r.verschijn("chaa", "gans")`)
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
