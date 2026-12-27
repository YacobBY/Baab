# SPDX-License-Identifier: GPL-3.0-or-later
class_name H22Stand
extends RefCounted
## Hoe hoofdstukje 22 erbij staat als het verhaal op deze taak wacht, voor `gebleven` (docs/BOUW.md, "Bewaren"): H22Stand.bij("brug"). `af` erbij = tot en met welke taak, `plek` = waar.

const TAKEN := ["begin", "mand", "letters", "chaa", "bel", "djiem", "brug", "djisr", "zakt", "over", "hoop", "pad", "boven", "djaras", "touw", "mol", "spoor"]
const ERBIJ := {"letters": ["sien", "raa"], "djisr": ["djisr_0"], "djaras": ["djaras_0", "djaras_2"]}

static func bij(taak: String) -> Dictionary:
	var af := []
	for t: String in TAKEN:
		if t == taak: break
		af.append_array(ERBIJ.get(t, []) + [t])
	var beelden := {"brug/broodmand": ["broodmand#dicht"]}
	var dieren := {}
	var dicht := {"bakker": ["nog_niet_klaar"], "berg": ["die_staat_nog_omhoog"]}
	if "mand" in af:
		beelden["brug/broodmand"] = ["niets"]
		dieren["rana"] = {"plek": "brug", "staplek": "rana_mand", "plaat": "rana@broodmand"}
	if "letters" in af: beelden["brug/brugbord"] = ["brugbord#licht"]
	if "zakt" in af:
		beelden.merge({"brug/broodmand": ["broodmand#leeg"], "brug/brug": ["brug#neer"], "brug/kloof": [""]}, true)
		dieren["rana"] = {"plek": "brug", "staplek": "rana", "plaat": "rana"}
	if "over" in af: dieren["rana"]["staplek"] = "rana_brug"
	if "hoop" in af:
		beelden["brug/hoopbord"] = ["hoopbord"]
		dieren["rana"] = {"plek": "brug", "staplek": "rana_hoop", "plaat": "rana@hoopje", "houding": "trots"}
	if "pad" in af:
		beelden.merge({"brug/hoopbord": ["niets"], "brug/padbord": ["padbord#licht"], "brug/hoopje_0": ["hoopje_0#opzij"], "brug/hoopje_1": ["hoopje_1#0"], "brug/hoopje_2": ["hoopje_2#0"]}, true)
		dieren["rana"] = {"plek": "berg", "staplek": "rana", "plaat": "rana"}
		dicht.erase("berg")
	if "djaras" in af: beelden["berg/belbord"] = ["belbord#licht"]
	if "touw" in af:
		beelden.merge({"berg/rook": ["rook", true], "berg/volk": ["volk", true], "berg/hoopje": ["hoopje#0"]})
		dieren["rana"] = {"plaat": "rana"}
	if "mol" in af: beelden["berg/hoopje"] = ["hoopje#gat"]
	return {"hoofdstuk": 22, "tot": af[-1], "af": af, "plek": "berg" if "boven" in af else "brug", "tas": Staat.BEGIN[23]["tas"].duplicate(), "thuis": Staat.BEGIN[23 if "djiem" in af else 22]["thuis"].duplicate(),
		"dicht": dicht, "beelden": beelden, "dieren": dieren}
