# SPDX-License-Identifier: GPL-3.0-or-later
class_name H32Stand
extends RefCounted
## Hoe hoofdstukje 32 erbij staat als dit stuk aan de beurt is: voor Staat.gegevens["gebleven"].
##   H32Stand.bij("matar")            alles voor matar is af

const RIJ := ["regen", "spoor", "tik", "trommel", "duet", "dik", "druppels", "roep", "matar", "nat", "luikje", "qitt", "droog", "zon"]

static func bij(stuk: String) -> Dictionary:
	var af: Array = RIJ.slice(0, RIJ.find(stuk))
	var baba := {"plek": "trapgat", "staplek": "baba_luik" if "nat" in af else "baba"}
	if "regen" in af: baba["plaat"] = "baba@bol" if "droog" in af else "baba@dun"
	var beelden := {"trapgat/zomerdeur": ["zomerdeur#open"]}
	if "matar" in af: beelden.merge({"trapgat/raamlijst": ["raamlijst#dicht"], "trapgat/trommel": ["trommel#stil"], "trapgat/raambord": ["raambord#licht"]})
	if "qitt" in af: beelden["trapgat/luikbord"] = ["luikbord#licht"]
	return {"hoofdstuk": 32, "tot": af[-1] if not af.is_empty() else "", "af": af, "plek": "trapgat", "tas": Staat.BEGIN[32]["tas"], "thuis": Staat.BEGIN[33 if "dik" in af else 32]["thuis"], "beelden": beelden, "dieren": {"baba": baba}}
