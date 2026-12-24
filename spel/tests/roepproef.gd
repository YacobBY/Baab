# SPDX-License-Identifier: GPL-3.0-or-later
class_name Roepproef
extends Echtproef
## Praten en roepen in echte tijd (echtproef.gd), op de plek van roepplek.gd en met een kind dat even nadenkt (kind_oor.gd).
##   await _plek(["stil", "goed"])            wat het oor hoort, en daarna altijd "goed"; _plek([], "stil"); _plek([], "", false) = er is geen microfoon
##   var hoe: Variant = await _doe(r.roepen.bind("baa"), elke)      speelt door tot het klaar is en schrijft wat er gevraagd wordt; `elke` = wat het kind nog meer doet

var r: Regie
var schrijft := true
var zei := {}                          ## stem -> [wanneer hij het eerst klonk, hoe hard]
var _klonk := ""

func _plek(antwoorden: Array, daarna := "goed", mag := true, maat := Vector2i(360, 640)) -> void:
	Oor.set_script(load("res://kern/oor.gd"))
	Oor.set_script(load("res://tests/kind_oor.gd"))
	Oor.antwoorden = antwoorden
	Oor.daarna = daarna
	Oor.mag = mag
	_oor = load("res://kern/oor.gd")
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = await RoepPlek.begin(h)
	schrijft = true
	if not Geluid.begint.is_connected(_begint): Geluid.begint.connect(_begint)
	zei.clear()
	_klonk = ""
	_us = Time.get_ticks_usec()
	await _s(0.4)

## Een klank van een kwart tel duurt hier maar een paar beelden, en op een drukke computer zit hij ertussenin. Daarom zegt Geluid het zelf; _beeld() vangt alleen op waar geen opname van is.
func _begint(naam: String, db: float) -> void:
	var id := naam.trim_prefix("stem/")
	if naam.begins_with("stem/") and not zei.has(id): zei[id] = [tijd, db]

func _beeld() -> void:
	await super()
	var nu: String = Geluid._id
	if nu != _klonk and nu != "" and not zei.has(nu): zei[nu] = [tijd, Geluid._stem.volume_db]
	_klonk = nu

func _doe(f: Callable, elke := Callable()) -> Variant:
	var uit := []
	(func() -> void: uit.append(await f.call())).call()
	var tot := Time.get_ticks_msec() + GENOEG
	while uit.is_empty():
		if Time.get_ticks_msec() > tot:
			_komt_niet("het einde")
			return null
		await _beeld()
		if elke.is_valid(): elke.call()
		if schrijft and uit.is_empty() and is_instance_valid(r) and r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
	return uit[0]

## Zet het verhaal in gang zonder erop te wachten.
func _los(f: Callable) -> void: (func() -> void: await f.call()).call()

func _niet_afgekapt(wat: String) -> void: gelijk(stemmen.filter(func(s: String) -> bool: return s.ends_with("afgekapt")), [], "%s: niemand wordt afgekapt in %s" % [wat, stemmen])
func _zeil(i: int) -> Vector2: return r.wereld.get_global_transform() * r.wereld.op_scherm(r.bootjes[i].zeil())
