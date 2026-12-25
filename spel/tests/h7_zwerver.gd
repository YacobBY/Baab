# SPDX-License-Identifier: GPL-3.0-or-later
class_name H7Zwerver
extends Zwerfproef
## Een kind dat in hoofdstukje 7 alles door elkaar doet, en ook echt speelt met wat er vrij is: het schrijft op het losse stokje, het ruilt de lichtjes van het bloembed nog eens (naar
## planten of naar meisjes), en soms tikt het op het vinkje.

var speelde := 0                       ## zo vaak was het bezig met iets wat vrij is

func _begin(zaad: int) -> Hoofd:
	var h := await super(zaad)
	OS.low_processor_usage_mode_sleep_usec = 3000            # zonder scherm slaapt de motor 7 ms per beeld. Veel vlugger kan hier niet: op een paar plekken telt het spel op de klok hoe lang het stil is
	return h

func _eind(h: Hoofd) -> void:
	OS.low_processor_usage_mode_sleep_usec = 6900
	await super(h)

func _doe_iets(h: Hoofd, r: Regie, gril: float) -> void:
	if not is_instance_valid(r.vlak) or not r.vlak.has_node("toeter_klaar") or lot.randf() < 0.05: return super(h, r, gril)
	var v := r.vlak
	if v._fase != "schrijft": return
	speelde += 1
	var kans := lot.randf()
	if kans < 0.15: v.get_node("toeter_klaar").pressed.emit()
	elif kans < 0.6 and v is TuinRuilen.Ruilvlak and v._lichtjes.is_empty():
		_pen_neer(v, v.bord.past(0) * Schrijver.puntjes("baa_begin")[0])
		_pen_op(v)
	else: _schrijf(v)

func _kinderen(van: int, tot: int) -> void:
	var weg := 0
	for z in range(van, tot):
		await _zwerf(7, z)
		weg += weg_geweest
	waar(weg > 0 and speelde > 0, "ze gingen soms midden in het verhaal weg (%d keer), en speelden met wat er vrij is (%d keer)" % [weg, speelde])
