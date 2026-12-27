# SPDX-License-Identifier: GPL-3.0-or-later
class_name H28Stand
extends RefCounted
## Hoe het er in hoofdstukje 28 bij staat als dit stuk (en alles ervoor) af is, voor de proeven die midden in het verhaal beginnen.

const TAKEN := ["begin", "kist", "letters", "berg", "luister", "haa", "habl", "sleutel", "fataha", "touw", "boot", "zwaai", "bult", "oog", "ajn", "woord", "slap", "bordje", "met", "sleep", "spelen", "grijs"]

static func af(tot: String) -> Array: return TAKEN.slice(0, TAKEN.find(tot) + 1)

## Zoals `gebleven` in Staat (docs/BOUW.md, "Bewaren").
static func van(tot: String) -> Dictionary:
	var klaar := af(tot)
	var op_zee := "boot" in klaar
	var vest := "touw" in klaar
	var zee := "zee" if op_zee else "steiger"
	var dieren := {"nabil": {"plek": "steiger", "staplek": "nabil28", "houding": "" if "habl" in klaar else "bang"}, "hond": {"plek": "steiger", "staplek": "hond_mand28", "plaat": "hondje", "houding": "slaapt"}}
	for id: String in Reis.SPELERS: dieren[id] = {"plek": zee, "staplek": id + ("" if op_zee else "28"), "plaat": id.replace("speler", "konijn").replace("maatje", "stip") + "@zwemvest" if vest else Reis.SPELERS[id], "houding": "zit" if op_zee else ""}
	dieren["ooievaar"] = {"plek": zee, "staplek": "qamar_rand" if op_zee else "qamar_kist" if "haa" in klaar else "qamar_paal", "houding": "" if "haa" in klaar else "een_poot"}
	var beelden := {}
	for ding: String in Steiger.VAN_28: beelden["steiger/" + ding] = [Steiger.VAN_28[ding], false]
	if "sleutel" in klaar: beelden.merge({"steiger/kist": ["kist#muis", false], "steiger/sleutel": ["sleutel#licht", false]}, true)
	if "fataha" in klaar: beelden.merge({"steiger/kist": ["kist#muis_kauwt", true], "steiger/petkaart": ["petkaart#licht", false], "steiger/touw": ["touw#rol", false]}, true)
	if vest: beelden["steiger/touw"] = ["touw#boeg", false]
	if op_zee: beelden["zee/haven"] = ["haven#ver" if "zwaai" in klaar else "haven#zwaait", not "zwaai" in klaar]
	if "bult" in klaar: dieren["walvis"] = {"plek": "zee", "staplek": "walvis", "houding": "trekt" if "met" in klaar else "kijk" if "slap" in klaar else "bult" if "woord" in klaar else "rust" if "oog" in klaar else "bult"}
	if "woord" in klaar: beelden["zee/oogbord"] = ["oogbord#licht", false]
	if "slap" in klaar: beelden["zee/touw"] = ["touw#strak", true] if "met" in klaar else ["touw#slap", false]
	return {"af": klaar, "plek": zee, "thuis": Staat.BEGIN[29 if "ajn" in klaar else 28]["thuis"], "dicht": {"zeepoort": ["nog_niet_klaar"]}, "dieren": dieren, "beelden": beelden}

static func leg_klaar(tot: String) -> void:
	Staat.begin_van(28)
	Staat.gegevens["gebleven"] = {"hoofdstuk": 28, "tot": tot, "tas": Staat.BEGIN[28]["tas"]}.merged(van(tot))
