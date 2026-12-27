# SPDX-License-Identifier: GPL-3.0-or-later
class_name H21Zwerver
extends Zwerfproef
## Een kind dat in hoofdstukje 21 alles door elkaar doet. Alles speelt hier op een plek en na elkaar: ging het net zo vaak weg als in de andere hoofdstukjes, dan begon elk stuk steeds
## opnieuw, en kwam het pas verder als de grillen op waren.

const WEG := 0.2                       ## zo vaak gaat het echt weg als het lot dat zegt

func _loop_weg(h: Hoofd, r: Regie) -> void: if lot.randf() < WEG: super(h, r)

func _kinderen(van: int, tot: int) -> void:
	var weg := 0
	for z in range(van, tot):
		await _zwerf(21, z)
		weg += weg_geweest
	waar(weg > 4, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	print("%d volgordes, %d keer weg en terug" % [volgordes.size(), weg])
