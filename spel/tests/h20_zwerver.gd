# SPDX-License-Identifier: GPL-3.0-or-later
class_name H20zwerver
extends Zwerfproef
## Een kind dat in hoofdstukje 20 alles door elkaar doet. Onder je eigen bord zit het langste stuk zonder stop. Een kind dat daar steeds weer wegloopt begint het elke keer opnieuw, en dan duurt
## een proef minuten in plaats van tellen. Daar gaat het dus hoogstens twee keer weg; overal elders een op de twee keer dat het lot het zegt: alles gaat hier na elkaar.

const BIJ_JE_BORD := 2
const WEG := 0.5
var _bord_weg := 0

func _begin(zaad: int) -> Hoofd:
	_bord_weg = 0
	var h := await super(zaad)
	OS.low_processor_usage_mode_sleep_usec = 3000            # zonder scherm slaapt de motor 7 ms per beeld
	return h

func _eind(h: Hoofd) -> void:
	OS.low_processor_usage_mode_sleep_usec = 6900
	await super(h)

func _loop_weg(h: Hoofd, r: Regie) -> void:
	if r._stap in ["bord", "bord_lezen"]:
		_bord_weg += 1
		if _bord_weg > BIJ_JE_BORD: return
	if lot.randf() < WEG: super(h, r)

func _kinderen(van: int, tot: int) -> void:
	var weg := 0
	for z in range(van, tot):
		await _zwerf(20, z)
		weg += weg_geweest
	waar(weg > 3, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
