# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Mag het kind in hoofdstukje 7 roepen of lezen, dan staat in de ballon wat er van hem gevraagd wordt, met en zonder microfoon; zie test_vraag_in_de_ballon.gd voor verhaal 1.

const VRAGEN := {"noen": "roep_zijn_naam", "baa": "wie_staat_erop", "taa": "roep_zijn_naam", "waaw": "wie_staat_erop", "banaat": "nu_jij", "ruilen": "nu_jij", "boom": "nu_jij"}
var stond := {}                        ## stap -> wat er stond
var _h: Hoofd

func _begin(zaad: int) -> Hoofd:
	stond.clear()
	_h = await super(zaad)
	if oor != "geen": Oor.tijdens = _kijk
	return _h

func _kijk() -> void:
	var r: Regie = _h.regie
	if not r.paneel.tekst() in stond.get_or_add(r._stap, []): stond[r._stap].append(r.paneel.tekst())
	if oor != "geen" and r.paneel.hoofd.wie != "stip": fout("bij %s is het oor open, en naast de ballon staat %s" % [r._stap, r.paneel.hoofd.wie])

## Zonder microfoon krijgt het even tijd om het zelf te zeggen.
func _kijk_na(r: Regie) -> void:
	super(r)
	if r._wacht["soort"] == "zelf": _kijk()

func test_wat_er_gevraagd_wordt() -> void:
	for hoort: String in ["goed", "geen"]:
		oor = hoort
		await _volgt_de_hints(7)
		gelijk(stond.keys(), VRAGEN.keys().slice(0, 7 if hoort == "goed" else 4), "%s: hier is het kind aan de beurt" % hoort)      # zonder microfoon gaat het lezen in de rust-stand te vlug om te zien
		for stap: String in stond: gelijk(stond[stap], [Zinnen.tekst(VRAGEN.get(stap, ""))], "%s: bij %s" % [hoort, stap])
