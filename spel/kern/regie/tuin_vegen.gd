# SPDX-License-Identifier: GPL-3.0-or-later
class_name TuinVegen
extends TuinBasis
## Vegen op een beslagen ruit (docs/VERHAAL-2.md). Een spelstuk van verhaal 2: zie tuin_basis.gd.

## `hoe`:  beeld    wat er achter het glas staat, uit beeld/spul: "ruit/theeblad"
##         zinnen   wat Stip zegt terwijl het kind al mag beginnen
##         romp     wat ze zegt als het spoor open is
##         af       en als zijn lichtjes er zijn
## Daarna staat de letter er met ogen (r.figuur), en blijft het raam open tot r.weg_met_figuur() of r.thuis(letter). false = gestopt.
func veeg(letter: String, hoe := {}) -> bool:
	if r.gestopt: return false
	var v := Damp.new()
	v.beeld = str(hoe.get("beeld", v.beeld))
	_hang(v)
	v.vraag(letter, "los", "gleuf")
	v.romp_af.connect(func() -> void: r.zeg_nu(hoe.get("romp", [])))
	r._kom_op(v)
	await r.get_tree().process_frame                         # de zin begint een beeld later: samen is het voor een trage telefoon te veel
	if r.gestopt or not is_instance_valid(v): return false
	r.zeg(hoe.get("zinnen", []))
	var u: Dictionary = await r.bordwerk()._tot_klaar(v, letter, r.herhaal)      # blijft het stil, dan zegt Stip haar zin nog eens: hoe hij heet weet nog niemand
	if u.is_empty(): return false
	Staat.schreef(letter, str(u["hulp"]))
	r.eigen_geluid(letter)
	await r.zeg_nu(hoe.get("af", []))
	if r.gestopt or not is_instance_valid(v): return false
	var hij := await v.word_wakker()
	if r.gestopt or hij == null: return false
	r.weg_met_figuur()
	r.figuur = hij
	hij.tree_exiting.connect(func() -> void: if is_instance_valid(r) and r.vlak == v: r.sluit_vlak())      # gaat hij weg, dan gaat het raam ook dicht
	v.figuur_getikt.connect(func() -> void: if r.figuur == hij: r._zeg_wie(letter, hij.doe.bind("stuiter")))
	await r.pauze(0.5)
	return not r.gestopt

## Achter het glas pakt een poot een glas thee weg, en schuift het andere naar voren.
func ruit_poot() -> void: if not r.gestopt and is_instance_valid(r.vlak) and r.vlak is Damp: await (r.vlak as Damp).poot()

## Het kind tekent op het raam, zo lang het wil.
func veeg_vrij() -> void:
	if not _mag_spelen(): return
	var v := Damp.new()
	_hang(v)
	v.begin_vrij()
	r._kom_op(v)
	await _speelt_tot(v, func() -> bool: return false)
	_speelt_niet_meer(v)

# ------------------------------------------------------------------ vast klaarzetten

## "veeg:taa"
static func klaar(hoe: Array) -> Array[Callable]:
	return [func(bij: Control) -> void:
		var v := Damp.new()
		v.size = Regie.maten(bij.size)["vlak"].size.round()
		bij.add_child(v)
		v.vraag(str(hoe[0]), "los", "gleuf"),
	func(bij: Control) -> void: bij.add_child(LetterFiguur.maak(str(hoe[0]), Damp.FIGUUR))]
