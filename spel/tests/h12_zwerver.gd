# SPDX-License-Identifier: GPL-3.0-or-later
class_name H12Zwerver
extends Zwerfproef
## Een kind dat in hoofdstukje 12 alles door elkaar doet, en ook echt speelt met wat er vrij is: het toetert, het bladert in het grote boek (ook als de leeuw erop slaapt), trekt aan de sok,
## en tikt steeds weer op de trommel.

var speelde := 0                       ## zo vaak was het bezig met iets wat vrij is

func _begin(zaad: int) -> Hoofd:
	var h := await super(zaad)
	OS.low_processor_usage_mode_sleep_usec = 3000
	return h

func _eind(h: Hoofd) -> void:
	OS.low_processor_usage_mode_sleep_usec = 6900
	await super(h)

func _doe_iets(h: Hoofd, r: Regie, gril: float) -> void:
	if not r.wachten.wacht_nu and lot.randf() < 0.95:        # een letter schrijven duurt hier honderden beelden: deed het bij elk beeld even vaak iets anders, dan kwam er nooit een af
		if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)
		return
	if r.boek().is_open() and r.boek()._speelt:              # het bladert
		speelde += 1
		var kans := lot.randf()
		if kans < 0.2: r.boek().ui.getikt.emit("klaar")
		elif kans < 0.4: r.boek().ui.getikt.emit("bord")
		elif kans < 0.6: r.boek().ui.slaapt_nog.emit(1)
		elif kans < 0.7: super(h, r, gril)
		return
	if r.toeter_in_beeld() != null and r.toeter_in_beeld().has_node("toeter_klaar") and is_instance_valid(r.vlak):
		speelde += 1
		if lot.randf() < 0.15: r.toeter_in_beeld().klaar.emit()
		elif lot.randf() < 0.1: super(h, r, gril)
		else: _schrijf(r.vlak)
		return
	super(h, r, gril)

func _kinderen(van: int, tot: int) -> void:
	var weg := 0
	for z in range(van, tot):
		await _zwerf(12, z)
		weg += weg_geweest
	for z in range(tot + 100, tot + 104):                    # wat vijf kinderen doen is toeval: ging er geen weg, of speelde er geen, dan nog een paar anderen
		if weg > 0 and speelde > 0: break
		await _zwerf(12, z)
		weg += weg_geweest
	waar(weg > 0 and speelde > 0, "ze gingen soms midden in het verhaal weg (%d keer), en speelden met wat er vrij is (%d keer)" % [weg, speelde])
