# SPDX-License-Identifier: GPL-3.0-or-later
class_name H2Zwerver
extends Zwerfproef
## Kinderen die in hoofdstukje 2 alles door elkaar doen: tikken op wat ze zien, heen en weer lopen, om hulp vragen, niets of iets anders zeggen, en midden in het verhaal
## weggaan en terugkomen. De proeven staan in test_h2_door_elkaar.gd, _2 en _3.
var weg := 0

func _begin(zaad: int) -> Hoofd:
	var h := await super(zaad)
	OS.low_processor_usage_mode_sleep_usec = 500             # zonder scherm slaapt de motor 7 ms per beeld, en hier hoeft er niets te rusten
	return h

func _eind(h: Hoofd) -> void:
	OS.low_processor_usage_mode_sleep_usec = 6900
	weg += weg_geweest
	await super(h)

## Hier praten ze langer dan in het nagemaakte hoofdstukje: wie om de haverklap weggaat hoort nooit een gesprek uit. Een keer op de twee dus.
func _loop_weg(h: Hoofd, r: Regie) -> void: if lot.randf() < 0.5: super(h, r)
