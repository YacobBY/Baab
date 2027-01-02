# SPDX-License-Identifier: GPL-3.0-or-later
class_name Waar
extends RefCounted
## Het kunstje van de derde deur (docs/REEKS.md): het kleine woord zegt waar. Op het bord staan twee woorden, een klein woord en een ding met een i aan het eind (فِي الْبَيْتِ), en erboven
## hangt het ding van licht. Leest het kind het, dan springt Rana (of de maan) naar die plek.
##   var w := Waar.new(r)
##   await w.lees("fie_l_bajti")                  het bord komt, het kind leest, en Rana zit in het huis. Met `van`: waar ze eerst zat ("op"), zodat je haar ziet springen
##   await w.schrijf_streepje("fie_s_soendoeqi", true)      de i onder de laatste letter: het kind zet hem (of hij zakt vanzelf, met `uitleg`)
##   await w.schrijf_woord("tahta_s_sarieri")     het kind schrijft het kleine woord, letter voor letter
## Elke functie geeft false als het verhaal gestopt is. Het bord blijft hangen tot `r.sluit_bord()`.

const REL := {"fie": "in", "alaa": "op", "tahta": "onder", "chalfa": "achter", "amaama": "voor", "fawqa": "boven"}
const DING := {"al_bajti": "huis", "as_soendoeqi": "kist", "as_sarieri": "bed", "al_baabi": "deur"}
const EVEN_S := 0.5

var r: Regie
var beeld := WaarBeeld.new()

func _init(regie: Regie) -> void: r = regie

## [het kleine woord in het Nederlands, het ding] van een bord met twee woorden; ["", ""] als het er geen is.
static func van(zin: String) -> Array:
	var w: Dictionary = Woorden.woord(zin)
	if not w.has("woorden") or w["woorden"].size() != 2: return ["", ""]
	return [str(REL.get(str(w["woorden"][0]["woord"]), "")), str(DING.get(str(w["woorden"][1]["woord"]), ""))]

func _standen(woord: String, f: Callable) -> Array: return range(Woorden.woord(woord)["letters"].size()).map(f)

## Het bord komt, met het ding erboven. `van`: daar zit ze nu ("" = nog nergens te zien).
func toon(zin: String, standen: Array, van_ := "") -> void:
	var q := van(zin)
	if q[1] != "": beeld.zet(q[1], van_, true)
	r.toon_bord(zin, standen)
	if q[1] != "": _hang()

## Het plaatje hangt onder het bord, naast de plank van Stip: boven het bord is op een telefoon te weinig plaats. Het gaat vanzelf weg met het bord.
var _hangers: Array = []
func _hang() -> void:
	if not _hangers.is_empty() and is_instance_valid(_hangers[0]) and _hangers[0].bord == r.bord: return
	for h: Variant in _hangers: if is_instance_valid(h): h.queue_free()
	_hangers = []
	for laag: int in [1, 2]:                                 # het bordje en het ding achter de plank; Rana ervoor, ook voor Stip: zij is waar het om gaat
		var h := HangBeeld.new()
		h.laag = laag
		h.bord = r.bord
		h.beeld = beeld
		h.onder = func() -> float: return r.paneel.global_position.y if is_instance_valid(r.paneel) else 0.0
		r._boven.add_child(h)
		if laag == 1: r._boven.move_child(h, 0)
		_hangers.append(h)

## Ze springt naar waar het bord zegt.
func spring(zin: String) -> void:
	var q := van(zin)
	if q[1] == "" or r.gestopt: return
	beeld.zet(q[1], q[0])
	r.hoor("plop")
	await r.pauze(WaarBeeld.HUP_S + 0.2)

func lees(zin: String, voorgedaan := false, van_ := "") -> bool:
	if r.gestopt: return false
	if r.bord == null or not is_instance_valid(r.bord) or r.bord.woord != zin:
		toon(zin, _standen(zin, func(_i: int) -> String: return "goud"), van_)
		await r.pauze(EVEN_S)
		if r.gestopt: return false
	await r.lees_twee(zin, 1 if voorgedaan else -1)
	if r.gestopt: return false
	await spring(zin)
	return not r.gestopt

## De i onder de laatste letter. `zelf`: het kind zet hem; anders zakt hij vanzelf, en zegt Stip wat hij is.
func schrijf_streepje(zin: String, zelf: bool, uitleg := "", van_ := "") -> bool:
	if r.gestopt: return false
	var n: int = Woorden.woord(zin)["letters"].size()
	toon(zin, _standen(zin, func(i: int) -> String: return "kaal" if i == n - 1 else "goud"), van_)
	await r.pauze(EVEN_S)
	if r.gestopt: return false
	if zelf:
		if not await r.schrijf_bord(zin, {"wie": _standen(zin, func(i: int) -> String: return "teken" if i == n - 1 else "er"), "streepje": "pijlen"}): return false
		if is_instance_valid(r.bord): _hang()
	else:
		await r.teken_landt(n - 1)
		if r.gestopt: return false
		if uitleg != "": await r.zeg_met_licht(uitleg, r.bord, n - 1)
	return not r.gestopt

## Het kleine woord: het kind schrijft zijn letters. De rest staat er al.
func schrijf_woord(zin: String, zinnen: Array = [], van_ := "") -> bool:
	if r.gestopt: return false
	var w: Dictionary = Woorden.woord(zin)
	var klein: Array = w["woorden"][0]["letters"]
	toon(zin, _standen(zin, func(i: int) -> String: return "gat" if i in klein else "goud"), van_)
	await r.pauze(EVEN_S)
	if r.gestopt: return false
	var hulp: Array = _standen(zin, func(i: int) -> String: return "hoofd" if Staat.trede(str(w["letters"][i]["wie"])) >= 2 else "pijlen")
	if not await r.schrijf_bord(zin, {"wie": _standen(zin, func(i: int) -> String: return "kind" if i in klein else "er"), "hulp": hulp, "zinnen": zinnen}): return false
	if is_instance_valid(r.bord): _hang()
	return not r.gestopt
