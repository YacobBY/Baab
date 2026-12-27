# SPDX-License-Identifier: GPL-3.0-or-later
class_name ZeeSpel
extends TuinBasis
## Wat de spelletjes van verhaal 6 samen gebruiken (sleep.gd, schelpen.gd, straal.gd): iets groots in beeld dat geen tekenvlak is, zomaar spelen tot het kind klaar is, en een letter die meteen zijn
## klank zegt, ook over zijn eigen vorige heen.

var _mijn_groot: Variant = null
var _mijn := ""                        ## wat het spelletje nu zelf zegt: dat mag het volgende afbreken

## Is het spelletje nog bezig? Dan is het verhaal niet blijven steken, ook als er lang niemand praat (wachten.gd).
func leeft() -> bool: return is_instance_valid(r) and is_instance_valid(r.groot) and _mijn_groot != null and r.groot == _mijn_groot

## Een letter zegt zijn klank. Praat er iemand van het verhaal, dan klinkt hij niet: false.
func _zegt(id: String, db := 0.0) -> bool:
	if r.gestopt or r._bord_praat or r._spreekt != "" and r._spreekt != _mijn: return false
	r._spreekt = ""
	_mijn = id
	r.klank(id, true, db)
	return true

func _praat() -> bool: return r._spreekt != ""

## Blijft het stil, dan zegt Stip waar het kind kan kijken, en pas daarna helpt het spelletje zelf. `hints` in hoe: hoogstens twee zinnen, elk een keer. true = ze zegt er nu een.
const HINT_S := 5.0
var _hints: Array = []
func _hint_na(stil: float) -> bool:
	if _hints.is_empty() or stil < HINT_S or _praat(): return false
	r.zeg_nu([_hints.pop_front()])
	return true

func _zet_groot(c: Control) -> void:
	r.snuit_weg()
	r.sluit_vlak()
	r.groot = c
	_mijn_groot = c
	r._boven.add_child(c)

func _is_groot(c: Variant) -> bool: return is_instance_valid(c) and not c.is_queued_for_deletion() and r.groot == c

func _vinkje(c: Control, p: Vector2) -> void:
	var k := Paneel.Knopje.maak("toeter_klaar", "sluit")
	k.position = p
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_speelt = false)
	c.add_child(k)

## Het kind speelt, tot het op het vinkje tikt, twintig tellen niets doet, wegloopt, of het verhaal verdergaat. `doet` = func() -> bool: is het nu ergens mee bezig?
func _speelt_door(c: Control, doet: Callable) -> void:
	var hij := [c]                                           # in een rij: is hij weg, dan houdt het wachten op
	_niets_s = 0.0
	await r.tot(func() -> bool:
		if not _nog_vrij() or not _is_groot(hij[0]): return true
		r._stil = 0.0                                        # zolang het speelt komen er geen hints van het verhaal
		_niets_s = 0.0 if doet.call() or Hoofd.nu.blad() != null else _niets_s + minf(r.get_process_delta_time(), 0.5)
		return _niets_s > UITGESPEELD_S)

func _uitgespeeld() -> void:
	_speelt = false
	r._zei_bij.erase(_ding)                                  # het mag meteen nog eens
	if not _wachtte and not r.gestopt and r._wacht["wat"] == "toeter_klaar": r._zet_wacht("")
