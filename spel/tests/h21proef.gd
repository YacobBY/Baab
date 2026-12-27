# SPDX-License-Identifier: GPL-3.0-or-later
class_name H21Stand
extends RefCounted
## Hoe het voor de bakker staat als het kind in hoofdstukje 21 tot en met dit stuk kwam, voor Staat.gegevens["gebleven"]:   H21Stand.na("zaaj")

const VOLGORDE := ["begin", "luik", "vinger", "opbord", "inkt", "baa", "zaaj", "slaap", "gans", "chaa", "bord", "brood", "deur", "prik", "vlaggetje", "goed", "stuk", "dag"]
const BEELDEN := {"luik": {"luik": ["luik#open"], "streep": ["niets"], "bolletje": ["bolletje"], "zwartbrood": ["zwartbrood#hap"], "likstreep": ["likstreep"]}, "vinger": {"zwartbrood": ["zwartbrood#vinger"]}, "opbord": {"zwartbrood": ["niets"], "bakkerbord": ["bakkerbord"]}, "slaap": {"bolletje": ["niets"]},
	"brood": {"bakkerbord": ["niets"], "haakbord": ["haakbord#licht"]}, "deur": {"deur": ["deur#open"], "binnenplank": ["binnenplank#goud"], "likstreep": ["niets"], "rook": ["rook#wit", true], "brood": ["brood#kaal", true]},
	"prik": {"brood": ["brood#vlag", true]}, "goed": {"brood": ["brood#hap"]}, "dag": {"toonbankbrood": ["toonbankbrood"], "mand": ["mand"]}}

static func na(stuk: String) -> Dictionary:
	var af: Array = VOLGORDE.slice(0, VOLGORDE.find(stuk) + 1)
	var beelden := {}
	for s: String in af: for d: String in BEELDEN.get(s, {}): beelden["bakker/" + d] = BEELDEN[s][d]
	var dieren := {"nabil": {"plek": "bakker", "staplek": "nabil", "plaat": "nabil@zwart" if "luik" in af else "nabil"}}
	if "slaap" in af and not "chaa" in af: dieren["bakker"] = {"plek": "bakker", "staplek": "bakker_slaapt", "plaat": "bakker@slaap", "houding": "bol"}
	elif "luik" in af: dieren["bakker"] = {"plek": "bakker", "staplek": "bakker", "plaat": "bakker"}
	return {"hoofdstuk": 21, "tot": stuk, "af": af, "plek": "bakker", "tas": Staat.BEGIN[21]["tas"], "thuis": Staat.BEGIN[22 if "chaa" in af else 21]["thuis"], "dicht": {"brug": ["nog_niet_klaar"], "bakkerij": ["nog_niet_klaar" if "deur" in af else "dicht_eerst_het_bord"]},
		"beelden": beelden, "dieren": dieren}
