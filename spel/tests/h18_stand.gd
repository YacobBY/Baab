# SPDX-License-Identifier: GPL-3.0-or-later
class_name H18Stand
extends RefCounted
## Hoe hoofdstukje 18 erbij staat als dit al af is: voor proeven die middenin beginnen.   Staat.gegevens["gebleven"] = H18Stand.bij("raa")      "raa" = daar wacht het verhaal nu op

const RIJ := ["begin", "thaa", "raa", "bij", "zaaj", "kathier", "kabier", "beer", "kruk", "doebb", "lik", "jij", "smaak", "kaartje", "rana"]

static func bij(stap: String) -> Dictionary:
	var af: Array = RIJ.slice(0, RIJ.find(stap)) + (["smaak_miem"] if stap in ["kaartje", "rana"] else [])
	var beelden := {}
	if "zaaj" in af: beelden.merge({"winkeltje/knikkerbaan": ["knikkerbaan#gat"], "winkeltje/knikker": ["knikker#erin"]})
	if "doebb" in af: beelden.merge({"winkeltje/kruk2": ["kruk2"], "winkeltje/krukken": ["krukken#een"], "winkeltje/winkelbord": ["winkelbord#licht"]})
	if "kabier" in af: beelden["winkeltje/grootijs"] = ["grootijs#gelikt" if "lik" in af else "grootijs#staat"]
	if "jij" in af and not "kaartje" in af: for wat: String in ["banaan", "amandel"]: beelden.merge({"winkeltje/pot_" + wat: ["niets"], "winkeltje/voor_" + wat: ["voor_" + wat]})
	var dieren := {"wasbeer": {"plek": "winkeltje", "staplek": "wasbeer"}}
	if "beer" in af: dieren["beer"] = {"plek": "winkeltje", "staplek": "beer_twee" if "doebb" in af else "beer", "plaat": "beer@krukken" if "doebb" in af else "beer@kruk"}
	return {"hoofdstuk": 18, "tot": af[-1], "af": af, "plek": "winkeltje", "tas": Staat.BEGIN[19 if "thaa" in af else 18]["tas"], "thuis": Staat.BEGIN[19 if "zaaj" in af else 18]["thuis"], "dicht": {"strand": []}, "beelden": beelden, "dieren": dieren}
