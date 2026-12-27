# SPDX-License-Identifier: GPL-3.0-or-later
class_name H29Zwerver
extends Zwerfproef
## Een kind dat in hoofdstukje 29 alles door elkaar doet. Alles speelt op een plek en na elkaar: ging het net zo vaak weg als in de andere hoofdstukjes, dan begon elk stuk steeds opnieuw.

const WEG := 0.2                       ## zo vaak gaat het echt weg als het lot dat zegt
const AF := ["grijs", "varen", "oog", "gorgel", "ghajn", "wolk", "schaap", "vegen", "meeuw", "lucht", "nest", "thuis", "zeil"]

## Zoals het bewaard is als dit het laatste stuk was dat af kwam.
static func gebleven(tot: String) -> Dictionary:
	var af: Array = AF.slice(0, AF.find(tot) + 1)
	var walvis := {"plek": "zee", "staplek": "walvis", "plaat": "walvis", "houding": "bult" if "vegen" in af else "touw" if af.size() < 2 else ""}
	return {"hoofdstuk": 29, "tot": tot, "af": af, "plek": "zee", "tas": Staat.BEGIN[29]["tas"], "thuis": Staat.BEGIN[30 if "ghajn" in af else 29]["thuis"],
		"beelden": {"zee/touw": ["touw#kaal"], "zee/zeil": ["zeil#bol" if "zeil" in af else "zeil#slap"]},
		"dieren": {"ooievaar": {"plek": "zee", "staplek": "qamar_nest", "plaat": "ooievaar@nest"} if "thuis" in af else {"plek": "zee", "staplek": "qamar_rand"}, "walvis": walvis}}

func _loop_weg(h: Hoofd, r: Regie) -> void: if lot.randf() < WEG: super(h, r)

func _kinderen(van: int, tot: int) -> void:
	var weg := 0
	for z in range(van, tot):
		await _zwerf(29, z)
		weg += weg_geweest
	waar(weg > 4, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	print("%d volgordes, %d keer weg en terug" % [volgordes.size(), weg])
