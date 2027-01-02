# SPDX-License-Identifier: GPL-3.0-or-later
class_name Wortel
extends RefCounted
## Het kunstje van de vijfde deur (docs/REEKS.md): drie letters zijn een familie. Staan ze in een andere vorm, dan is het een ander woord, en toch weet je waar het over gaat:
## كَتَبَ hij schreef, كَاتِب wie schrijft, مَكْتُوب wat geschreven is, مَكْتَب waar je schrijft. De drie letters van de familie staan er al; het kind schrijft wat eromheen hoort.
##   var w := Wortel.new(r)
##   await w.lees("kataba", true)            het bord komt en het kind leest (`voorgedaan`: het bord leest eerst voor)
##   await w.familie("kitaab")               de drie letters lichten een voor een op en zeggen hun naam
##   await w.schrijf_vorm("maktoeb")         de familie staat er; het kind schrijft Miem ervoor en Waaw voor de laatste
## Elke functie geeft false als het verhaal gestopt is. Het bord blijft hangen tot `r.sluit_bord()`.

## Per familie: het doe-woord (`deed`), wie het doet, wat gedaan is, waar het gebeurt, en wat er ook nog bij hoort. Elk woord staat in kern/woorden.json. Is er geen doe-woord,
## dan staan de drie letters er zelf (`drie`).
const FAMILIES := {
	"schrijven": {"deed": "kataba", "wie": "kaatib", "wat": "maktoeb", "waar": "maktab", "ook": ["kitaab"]},
	"spelen": {"deed": "la_iba", "wie": "laa_ib", "waar": "mal_ab"},
	"opendoen": {"deed": "fataha", "wat": "maftoeh", "ook": ["miftaah"]},
	"binnengaan": {"deed": "dachala", "waar": "madchal", "ook": ["daachil"]},
	"buitengaan": {"deed": "charadja", "waar": "machradj", "ook": ["chaaridj"]},
	"wonen": {"deed": "sakana", "wie": "saakin", "waar": "maskan"},
	"koken": {"drie": ["taa_dik", "baa", "chaa"], "wat": "matboech", "waar": "matbach"},      # het doe-woord (tabacha) heeft nog geen goede opname
	"maken": {"deed": "sana_a", "wie": "saani", "wat": "masnoe", "waar": "masna"},
	"tekenen": {"deed": "rasama", "wat": "marsoem", "waar": "marsam"},
	"weten": {"deed": "alima", "wie": "aalim", "wat": "ma_loem"}}
## Waar de drie letters in elke vorm staan.
const PLEK := {"deed": [0, 1, 2], "wie": [0, 2, 3], "wat": [1, 2, 4], "waar": [1, 2, 3]}
const NAAM_S := 0.85

var r: Regie

func _init(regie: Regie) -> void: r = regie

## [de familie, de vorm ("deed", "wie", "wat", "waar" of "ook")] van een woord; ["", ""] als het bij geen familie hoort.
static func van(woord: String) -> Array:
	for f: String in FAMILIES: for vorm: String in FAMILIES[f]:
		if vorm == "drie": continue
		if vorm == "ook" and woord in FAMILIES[f]["ook"] or vorm != "ook" and FAMILIES[f][vorm] == woord: return [f, vorm]
	return ["", ""]

## De drie letters van een familie: hoe ze heten (["kaaf", "taa", "baa"]).
static func drie(familie_: String) -> Array:
	if FAMILIES[familie_].has("drie"): return FAMILIES[familie_]["drie"]
	return Woorden.woord(str(FAMILIES[familie_]["deed"]))["letters"].map(func(l: Dictionary) -> String: return str(l["wie"]))

## Op welke plekken in dit woord de drie letters van zijn familie staan.
static func letters(woord: String) -> Array:
	var q := van(woord)
	if q[0] == "": return []
	if PLEK.has(q[1]): return PLEK[q[1]]
	var uit: Array = []
	var zoek := drie(q[0])
	var ls: Array = Woorden.woord(woord)["letters"]
	for i in ls.size(): if uit.size() < zoek.size() and str(ls[i]["wie"]) == zoek[uit.size()]: uit.append(i)
	return uit

func _standen(woord: String, f: Callable) -> Array: return range(Woorden.woord(woord)["letters"].size()).map(f)

## De drie letters lichten een voor een op, en zeggen hun naam.
func familie(woord: String) -> bool:
	var ls: Array = Woorden.woord(woord)["letters"]
	for i: int in letters(woord):
		if r.gestopt or not is_instance_valid(r.bord): return false
		r.bord.wijs_letter(i, false)
		Geluid.stem("ar/naam_" + str(ls[i]["wie"]))
		await r.pauze(NAAM_S)
	if is_instance_valid(r.bord): r.bord.wijs_niets()
	return not r.gestopt

func lees(woord: String, voorgedaan := false) -> bool:
	if r.gestopt: return false
	if r.bord == null or not is_instance_valid(r.bord) or r.bord.woord != woord:
		r.toon_bord(woord, _standen(woord, func(_i: int) -> String: return "goud"))
		await r.pauze(0.5)
		if r.gestopt: return false
	await r.lees(woord, voorgedaan)
	return not r.gestopt

## De familie staat er al. Het kind schrijft de letters eromheen: de vorm.
func schrijf_vorm(woord: String, zinnen: Array = []) -> bool:
	if r.gestopt: return false
	var w: Dictionary = Woorden.woord(woord)
	var vast := letters(woord)
	r.toon_bord(woord, _standen(woord, func(i: int) -> String: return "goud" if i in vast else "gat"))
	await r.pauze(0.5)
	if r.gestopt: return false
	var hulp: Array = _standen(woord, func(i: int) -> String: return "hoofd" if Staat.trede(str(w["letters"][i]["wie"])) >= 2 else "pijlen")
	if not await r.schrijf_bord(woord, {"wie": _standen(woord, func(i: int) -> String: return "er" if i in vast else "kind"), "hulp": hulp, "zinnen": zinnen}): return false
	return not r.gestopt
