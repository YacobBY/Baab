# SPDX-License-Identifier: GPL-3.0-or-later
class_name KopStaart
extends RefCounted
## Het kunstje van de tweede deur (docs/REEKS.md): wat je voor of achter een woord schrijft, verandert het ding.
##   var ks := KopStaart.new(r)
##   await ks.een("baaboen", false)       het bord met بَاب komt, en de twee krullen zakken erop: "een". Met true schrijft het kind ze zelf
##   await ks.de("al_baaboe")             het bord met een gat vooraan: het kind schrijft Alif en Laam ervoor. Voor een zonletter staat er geen rondje op Laam, en klinkt de letter erna twee keer
##   await ks.lees("baaboen", 0.5)        het kind leest het hardop, en het plaatje van licht komt erbij: zo groot (zomaar een is elke keer een andere), en `n` keer
## Elke functie geeft false als het verhaal gestopt is. Het bord blijft hangen tot `r.sluit_bord()`.

const EVEN_S := 0.5                    ## s: het bord hangt er, en dan pas gebeurt er iets

var r: Regie

func _init(regie: Regie) -> void: r = regie

## Hoeveel hulp het kind krijgt bij letters die het al lang kent: uit het hoofd als het ze alle al eens zo schreef, anders met de pijlen.
func _hulp(vorm: String, welke: Array) -> String:
	var ls: Array = Woorden.woord(vorm)["letters"]
	return "hoofd" if welke.all(func(i: int) -> bool: return Staat.trede(str(ls[i]["wie"])) >= 2) else "pijlen"

func _standen(woord: String, f: Callable) -> Array: return range(Woorden.woord(woord)["letters"].size()).map(f)

## De twee krullen op de laatste letter. `zelf`: het kind schrijft ze; anders zakken ze vanzelf, en zegt Stip wat ze zijn (`uitleg`, een zin met {oen|stuk_oen} erin).
func een(vorm: String, zelf: bool, hulp := "pijlen", uitleg := "") -> bool:
	if r.gestopt: return false
	var n: int = Woorden.woord(vorm)["letters"].size()
	r.toon_bord(vorm, _standen(vorm, func(i: int) -> String: return "kaal" if i == n - 1 else "goud"))
	await r.pauze(EVEN_S)
	if r.gestopt: return false
	if zelf:
		if not await r.schrijf_bord(vorm, {"wie": _standen(vorm, func(i: int) -> String: return "teken" if i == n - 1 else "er"), "streepje": hulp}): return false
	else:
		await r.teken_landt(n - 1)
		if r.gestopt: return false
		if uitleg != "": await r.zeg_met_licht(uitleg, r.bord, n - 1)
	return not r.gestopt

## Alif en Laam ervoor. `al` = zoveel letters staan er al (wie halverwege wegging).
func de(vorm: String, hulp := "", zinnen: Array = []) -> bool:
	if r.gestopt: return false
	if hulp == "": hulp = _hulp(vorm, [0, 1])
	r.toon_bord(vorm, _standen(vorm, func(i: int) -> String: return "gat" if i < 2 else "goud"))
	await r.pauze(EVEN_S)
	if r.gestopt: return false
	return await r.schrijf_bord(vorm, {"wie": _standen(vorm, func(i: int) -> String: return "kind" if i < 2 else "er"), "hulp": hulp, "zinnen": zinnen})

## Een letter ervoor (Waaw: en). De rest staat er al.
func ervoor(vorm: String, hulp := "", zinnen: Array = []) -> bool:
	if r.gestopt: return false
	if hulp == "": hulp = _hulp(vorm, [0])
	r.toon_bord(vorm, _standen(vorm, func(i: int) -> String: return "gat" if i < 1 else "goud"))
	await r.pauze(EVEN_S)
	if r.gestopt: return false
	return await r.schrijf_bord(vorm, {"wie": _standen(vorm, func(i: int) -> String: return "kind" if i < 1 else "er"), "hulp": hulp, "zinnen": zinnen})

## Het kind leest wat er nu staat. Het plaatje van licht komt zo groot als `keer` zegt, `n` keer naast elkaar, in die tint. Hangt het bord er nog niet, dan komt het, helemaal goud.
func lees(vorm: String, keer := 1.0, n := 1, tint := Color.WHITE, voorgedaan := false) -> bool:
	if r.gestopt: return false
	if r.bord == null or not is_instance_valid(r.bord) or r.bord.woord != vorm:
		r.toon_bord(vorm, _standen(vorm, func(_i: int) -> String: return "goud"))
		await r.pauze(EVEN_S)
		if r.gestopt: return false
	r.bord.plaatje_keer = keer
	r.bord.plaatje_n = n
	r.bord.plaatje_tint = tint
	if "woorden" in Woorden.woord(vorm): await r.lees_twee(vorm, -1 if not voorgedaan else 1)
	else: await r.lees(vorm, voorgedaan)
	return not r.gestopt
