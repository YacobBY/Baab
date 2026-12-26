# SPDX-License-Identifier: GPL-3.0-or-later
class_name H13Zwerver
extends Zwerfproef
## Een kind dat in hoofdstukje 13 alles door elkaar doet, en soms een lichtje te weinig zet: dan roept de haan weer luipaard. Ook bij het bord van de dadelkraam als dat vrij is. En intussen mag er
## op geen enkel bord iets in goud staan dat er niet hoort (H13proef.gevaar).

var noen := 0                          ## zo vaak werd het een luipaard

func _begin(zaad: int) -> Hoofd:
	var h := await super(zaad)
	OS.low_processor_usage_mode_sleep_usec = 3000
	return h

func _eind(h: Hoofd) -> void:
	OS.low_processor_usage_mode_sleep_usec = 6900
	await super(h)

func _kijk_na(r: Regie) -> void:
	super(r)
	for g: String in H13proef.gevaar(r): fout(g)

## Wie op elk beeld weg kan gaan komt nooit voorbij de twee tellen dat de klinkertekens op hun plek springen. Een op de vier keer is nog vaak genoeg: een paar keer per kind.
func _loop_weg(h: Hoofd, r: Regie) -> void: if lot.randf() < 0.25: super(h, r)

func _doe_iets(h: Hoofd, r: Regie, gril: float) -> void:
	var v := r.vlak
	if v == null or not is_instance_valid(v) or v.bord == null or not v.ook == ["noen_begin"]: return super(h, r, gril)
	if v._fase != "schrijft" or not v._romp or not v._lichtjes.is_empty() or gril == 0.0 and r._wacht["soort"] == "schrijf" and lot.randf() < 0.5: return super(h, r, gril)
	if lot.randf() < 0.6: return _schrijf(v)
	noen += 1
	_pen_neer(v, v.bord.past(0) * Schrijver.puntjes("noen_begin")[0])
	_pen_op(v)

func _kinderen(van: int, tot: int) -> void:
	var weg := 0
	var eerst := {}
	for z in range(van, tot):
		var t := Time.get_ticks_msec()
		await _zwerf(13, z)
		print("+ zaad %d: %d ms, %d keer weg" % [z, Time.get_ticks_msec() - t, weg_geweest])
		weg += weg_geweest
	for q: String in volgordes: eerst["dadels" if q.find("dadels") < q.find("samak") else "vis"] = true
	print("+ %d keer weg en terug, %d keer een luipaard, eerst: %s" % [weg, noen, eerst.keys()])
	waar(weg > 0 and noen > 0, "ze gingen soms midden in het verhaal weg (%d keer), en zetten soms een lichtje te weinig (%d keer)" % [weg, noen])
	waar(eerst.has("vis") or eerst.has("dadels"), "ze begonnen ergens")
