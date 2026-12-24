# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Mag het kind in hoofdstukje 8 roepen of lezen, dan staat in de ballon wat er van hem gevraagd wordt, en staat de kop van Stip ernaast. Ook als het kind geen microfoon heeft. (Voor
## hoofdstukje 1 tot en met 5 doet test_vraag_in_de_ballon.gd dat.)

const VRAGEN := ["roep_je_planten_wakker", "roep_zijn_naam", "nu_jij"]
var stond: Array = []                  ## [stap, waar het verhaal op wacht, wiens kop, wat er staat]
var _h: Hoofd

func _begin(zaad: int) -> Hoofd:
	stond.clear()
	_h = await super(zaad)
	if oor != "geen": Oor.tijdens = _kijk
	return _h

func _kijk() -> void:
	var r: Regie = _h.regie
	var nu := [r._stap, r._wacht["wat"], r.paneel.hoofd.wie, r.paneel.tekst()]
	if stond.is_empty() or stond[-1] != nu: stond.append(nu)

## Zonder microfoon krijgt het even tijd om het zelf te zeggen.
func _kijk_na(r: Regie) -> void:
	super(r)
	if r._wacht["soort"] == "zelf": _kijk()

func test_wat_er_gevraagd_wordt() -> void:
	var goed := VRAGEN.map(func(id: String) -> String: return Zinnen.tekst(id))
	for hoort: String in ["goed", "geen"]:
		oor = hoort
		await _volgt_de_hints(8)
		waar(stond.size() >= (8 if hoort == "goed" else 4), "%s: het kind is aan de beurt: %s" % [hoort, stond])
		for q: Array in stond:
			if not q[3] in goed: fout("%s: bij %s wacht het verhaal op %s, en in de ballon staat '%s'" % [hoort, q[0], q[1], q[3]])
			if hoort == "goed" and q[2] != "stip": fout("bij %s is het oor open, en naast de ballon staat %s" % [q[0], q[2]])
