# SPDX-License-Identifier: GPL-3.0-or-later
class_name H27Zwerver
extends Zwerfproef
## Een kind dat in hoofdstukje 27 alles door elkaar doet. Alles speelt hier op een plek en na elkaar: ging het net zo vaak weg als in de andere hoofdstukjes, dan begon elk stuk steeds
## opnieuw, en kwam het pas verder als de grillen op waren.

const WEG := 0.2                       ## zo vaak gaat het echt weg als het lot dat zegt

func _loop_weg(h: Hoofd, r: Regie) -> void: if lot.randf() < WEG: super(h, r)

func _kinderen(van: int, tot: int) -> void:
	var weg := 0
	for z in range(van, tot):
		await _zwerf(27, z)
		weg += weg_geweest
	waar(weg > 4, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	print("%d volgordes, %d keer weg en terug" % [volgordes.size(), weg])

## Zo staat alles erbij als dit het laatste is wat af is: wat het spel dan bewaard heeft, voor een proef die halverwege begint.
const RIJ := ["begin", "vogel", "nek", "qaaf", "honing", "slok", "kaartje", "paal", "druppels", "boot", "plons", "mand", "zeil"]
static func gebleven(tot: String) -> Dictionary:
	var af := RIJ.slice(0, RIJ.find(tot) + 1)
	var zij := {"plek": "steiger", "staplek": "qamar", "plaat": "ooievaar@lus", "houding": "duizel"}
	if "qaaf" in af: zij = {"plek": "steiger", "staplek": "qamar", "plaat": "ooievaar@kriebel", "houding": ""}
	if "slok" in af: zij = {"plek": "steiger", "staplek": "qamar_honing", "plaat": "ooievaar", "houding": ""}
	if "paal" in af: zij = {"plek": "steiger", "staplek": "qamar_paal", "plaat": "ooievaar", "houding": "een_poot"}
	if "zeil" in af: zij = {"plek": "steiger", "staplek": "qamar_vooraan", "plaat": "ooievaar", "houding": ""}
	var dieren := {"nabil": {"plek": "steiger", "staplek": "nabil", "houding": "schrijft"}, "ooievaar": zij}
	if "plons" in af: dieren["hond"] = {"plek": "steiger", "staplek": "hond_mand" if "mand" in af else "hond_rolt", "plaat": "hondje", "houding": "zit" if "mand" in af else "zitkijk"}
	var beelden_ := {}
	for q: Array in [["honing", {"honingpot": "honingpot#open"}], ["slok", {"honingpot": "honingpot#kaart"}], ["kaartje", {"toeter": "toeter#0"}], ["paal", {"honingpot": "niets", "paalbord": "paalbord#licht", "nestkaart": "nestkaart"}],
			["boot", {"boot": "boot#blok_licht"}], ["plons", {"boot": "boot#water_licht", "mast": "mast#water", "zeil": "zeil#water", "mand": "mand#leeg"}], ["mand", {"mand": "mand#licht"}], ["zeil", {"kistdoek": "kistdoek#0", "nestkaart": "niets"}]]:
		if q[0] in af: for d: String in q[1]: beelden_["steiger/" + d] = [q[1][d]]
	return {"hoofdstuk": 27, "tot": tot, "af": af, "plek": "steiger", "tas": Staat.BEGIN[28 if "honing" in af else 27]["tas"], "thuis": Staat.BEGIN[28 if "qaaf" in af else 27]["thuis"], "dicht": {"zeepoort": ["wacht_eerst_een_plekje"]}, "beelden": beelden_, "dieren": dieren}
