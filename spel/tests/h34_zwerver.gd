# SPDX-License-Identifier: GPL-3.0-or-later
class_name H34Zwerver
extends Zwerfproef
## Een kind dat in hoofdstukje 34 alles door elkaar doet. Alles speelt op een plek en na elkaar: ging het net zo vaak weg als in de andere hoofdstukjes, dan begon elk stuk steeds opnieuw.

const WEG := 0.2                       ## zo vaak gaat het echt weg als het lot dat zegt
const AF := ["donker", "lijn", "pijl", "trap", "boven", "muur", "briefje", "haken", "haakje", "aai", "wie", "geschilderd", "noeqta", "deur", "daad", "goud"]

## Zoals het bewaard is als dit het laatste stuk was dat af kwam.
static func gebleven(tot: String) -> Dictionary:
	var af: Array = AF.slice(0, AF.find(tot) + 1)
	var beelden := {"lampdeur/laatstetrap": ["laatstetrap"], "lampdeur/treden": ["treden"], "lampdeur/lijnbord": ["lijnbord#licht"], "lampdeur/lijn": ["lijn#4" if "lijn" in af else "lijn#0"], "lampdeur/pijl": ["pijl#licht" if "lijn" in af else "pijl"], "lampdeur/beeld": ["deur" if "trap" in af else "trap"]}
	if "haakje" in af: beelden.merge({"lampdeur/haak_0": ["haak_0#licht"], "lampdeur/haak_1": ["haak_1#licht"]})
	for k: String in beelden: beelden[k].append(false)
	var dieren := {"baba": {"plek": "lampdeur", "staplek": "baba_trap", "plaat": "baba@wachter"}}
	if "trap" in af: dieren = {"baba": {"plek": "lampdeur", "staplek": "baba", "plaat": "baba"}, "wachter": {"plek": "lampdeur", "staplek": "wachter", "plaat": "wachter@bril"}}
	return {"hoofdstuk": 34, "tot": tot, "af": af, "plek": "lampdeur", "tas": Staat.BEGIN[34]["tas"], "thuis": Staat.BEGIN[35 if "daad" in af else 34]["thuis"], "beelden": beelden, "dieren": dieren}

func _loop_weg(h: Hoofd, r: Regie) -> void: if lot.randf() < WEG: super(h, r)

func _kinderen(van: int, tot: int) -> void:
	var weg := 0
	for z in range(van, tot):
		await _zwerf(34, z)
		weg += weg_geweest
	waar(weg > 2, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	print("%d volgordes, %d keer weg en terug" % [volgordes.size(), weg])
