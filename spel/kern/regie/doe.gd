# SPDX-License-Identifier: GPL-3.0-or-later
class_name Doe
extends RefCounted
## Het kunstje van de vierde deur (docs/REEKS.md): wat je leest, gebeurt. Op het bord staat een doe-woord (فَتَحَ, hij deed open), soms met erachter waar het mee gebeurt (فَتَحَ الْبَابَ).
## Eronder hangt een bordje met het ding en met wie het doet: Nabil als het een hij is, Rana als er een Taa met een rondje achter het doe-woord staat (فَتَحَتْ). Leest het kind het, dan doet die het.
##   var d := Doe.new(r)
##   await d.lees("fataha_l_baaba")                  het bord komt, het kind leest, en Nabil doet de deur open. `voorgedaan`: het bord leest eerst voor
##   await d.lees("fatahat", false, "kist")          een doe-woord alleen: dan zeg je erbij welk ding er staat
##   await d.schrijf_a("fataha_s_soendoeqa", true)   het a-streepje op de laatste letter: het kind zet het (of het zakt vanzelf, met `uitleg`)
##   await d.schrijf_staart("fatahat", "kist")       het kind schrijft de Taa erachter: eerst stond Nabil er, nu Rana
## Elke functie geeft false als het verhaal gestopt is. Het bord blijft hangen tot `r.sluit_bord()`.

const DOET := {"fataha": "opent", "dachala": "in", "charadja": "uit", "achadha": "pakt", "akala": "eet"}
const DING := {"al_baaba": "deur", "as_soendoeqa": "kist", "al_bajta": "huis", "al_choebza": "brood", "as_samaka": "vis"}
const GEWOON := {"opent": "deur", "in": "huis", "uit": "huis", "pakt": "brood", "eet": "brood"}      ## het ding als het er niet bij staat
const NAAM := {"ranaa": "rana", "baabaa": "baba", "nabieloen": "nabil"}      ## staat er een naam in de zin (de zesde deur), dan doet die het
const GELUID := {"opent:deur": "deur_kraakt", "opent:kist": "deksel_op", "in": "stap_hout_1", "uit": "stap_hout_2", "pakt": "plop", "eet": "hap_korst"}
const EVEN_S := 0.5

var r: Regie
var beeld := DoeBeeld.new()

func _init(regie: Regie) -> void: r = regie

## [wie ("hij", "zij", of wie er met zijn naam in staat: "baba"), wat die doet, het ding] van een bord; ["", "", ""] als er geen doe-woord op staat.
## Het doe-woord hoeft niet vooraan te staan (ثُمَّ خَرَجَ, en toen ging hij naar buiten).
static func van(zin: String, ding_ := "") -> Array:
	var w: Dictionary = Woorden.woord(zin)
	var delen: Array = w["woorden"].map(func(q: Dictionary) -> String: return str(q["woord"])) if w.has("woorden") else [zin]
	var wie_ := ""
	var doet_ := ""
	var d := ding_
	for deel: String in delen:
		var x: Dictionary = Woorden.woord(deel)
		var zij := str(x.get("regel", "")) == "zij_deed"
		var doe_woord := str(DOET.get(str(x.get("grond", "")) if zij else deel, ""))
		if doe_woord != "" and doet_ == "":
			doet_ = doe_woord
			if wie_ == "": wie_ = "zij" if zij else "hij"
		elif NAAM.has(deel): wie_ = str(NAAM[deel])
		elif DING.has(deel): d = str(DING[deel])
	if doet_ == "": return ["", "", ""]
	return [wie_, doet_, d if d != "" else str(GEWOON[doet_])]

func _standen(woord: String, f: Callable) -> Array: return range(Woorden.woord(woord)["letters"].size()).map(f)

## Het bord komt, met eronder wie het gaat doen en het ding. Er is nog niets gedaan. `al`: "binnen" = hij zit al in het huis, "heeft" = hij heeft het brood al.
func toon(zin: String, standen: Array, ding_ := "", al := "", wie_ := "") -> void:
	var q := van(zin, ding_)
	if q[1] != "":
		beeld.zet(wie_ if wie_ != "" else q[0], q[2])
		beeld.binnen = al == "binnen" or (al == "" and q[1] == "uit")
		beeld.heeft = al == "heeft"
	r.toon_bord(zin, standen)
	if is_instance_valid(r.bord): r.bord.geen_plaatje = true      # het bord hangt er zelf geen plaatje boven: wat er gebeurt staat eronder
	if q[1] != "": _hang()

var _hangers: Array = []
func _hang() -> void:
	if not _hangers.is_empty() and is_instance_valid(_hangers[0]) and _hangers[0].bord == r.bord: return
	for h: Variant in _hangers: if is_instance_valid(h): h.queue_free()
	_hangers = []
	for laag: int in [1, 2]:
		var h := HangBeeld.new()
		h.laag = laag
		h.bord = r.bord
		h.beeld = beeld
		h.onder = func() -> float: return r.paneel.global_position.y if is_instance_valid(r.paneel) else 0.0
		r._boven.add_child(h)
		if laag == 1: r._boven.move_child(h, 0)
		_hangers.append(h)

## Nu gebeurt het.
func gebeurt(zin: String, ding_ := "") -> void:
	var q := van(zin, ding_)
	if q[1] == "" or r.gestopt: return
	beeld.doe(q[1])
	r.hoor(str(GELUID.get("%s:%s" % [q[1], beeld.ding], GELUID.get(q[1], "plop"))))
	await r.pauze(DoeBeeld.DUUR_S + 0.3)

func lees(zin: String, voorgedaan := false, ding_ := "", al := "", wie_ := "") -> bool:
	if r.gestopt: return false
	if r.bord == null or not is_instance_valid(r.bord) or r.bord.woord != zin:
		toon(zin, _standen(zin, func(_i: int) -> String: return "goud"), ding_, al, wie_)
		await r.pauze(EVEN_S)
		if r.gestopt: return false
	var delen: Array = Woorden.woord(zin).get("woorden", [])
	if delen.size() > 2: await load("res://kern/regie/zinlezen.gd").new(r).lees(zin, voorgedaan)
	elif delen.size() == 2: await r.lees_twee(zin, 1 if voorgedaan else -1)
	else: await r.lees(zin, voorgedaan)
	if r.gestopt: return false
	await gebeurt(zin, ding_)
	return not r.gestopt

## Het a-streepje op de laatste letter. `zelf`: het kind zet het; anders zakt het vanzelf, en zegt Stip wat het is.
func schrijf_a(zin: String, zelf: bool, uitleg := "") -> bool:
	if r.gestopt: return false
	var n: int = Woorden.woord(zin)["letters"].size()
	toon(zin, _standen(zin, func(i: int) -> String: return "kaal" if i == n - 1 else "goud"))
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

## De staart van het doe-woord: het kind schrijft de laatste letter (Taa, met zijn rondje). Eerst staat hij eronder; staat de staart er, dan is het een zij.
func schrijf_staart(zin: String, ding_ := "", zinnen: Array = [], al := "") -> bool:
	if r.gestopt: return false
	var w: Dictionary = Woorden.woord(zin)
	var n: int = w["letters"].size()
	toon(zin, _standen(zin, func(i: int) -> String: return "gat" if i == n - 1 else "goud"), ding_, al, "hij")
	await r.pauze(EVEN_S)
	if r.gestopt: return false
	var hulp: Array = _standen(zin, func(i: int) -> String: return "hoofd" if Staat.trede(str(w["letters"][i]["wie"])) >= 2 else "pijlen")
	if not await r.schrijf_bord(zin, {"wie": _standen(zin, func(i: int) -> String: return "kind" if i == n - 1 else "er"), "hulp": hulp, "zinnen": zinnen}): return false
	if is_instance_valid(r.bord): _hang()
	var binnen_ := beeld.binnen
	var heeft_ := beeld.heeft
	beeld.zet("zij", beeld.ding)
	beeld.binnen = binnen_
	beeld.heeft = heeft_
	r.hoor("plop")
	await r.pauze(0.4)
	return not r.gestopt
