# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Mag het kind roepen of lezen, dan staat in de ballon wat er van hem gevraagd wordt: in elk hoofdstukje, met en zonder microfoon. Niet niets, niet "Stip!", en ook niet de klank die een letter
## net zei. Is het oor open, dan staat de kop van Stip ernaast, ook als een ander het vroeg.

const VRAGEN := ["zeg_het_maar_ba", "roep_zijn_naam", "het_wacht_tot", "daar_wacht_er_nog_een", "nu_jij", "roep_eerst_de_bootjes", "roep_ze_wakker", "roep_je_letters_wakker", "nabil_roep_jij_ze", "wie_staat_erop",
	"die_ken_je_allemaal", "daar_komen_ze", "lees_jij_hem_nog"]
const KEREN := [6, 7, 8, 7, 6]         ## zo vaak roept of leest een kind met een microfoon, per hoofdstukje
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
	for nr in range(1, 6): for hoort: String in ["goed", "geen"]:
		oor = hoort
		if nr > 1: await _volgt_de_hints(nr)
		elif hoort == "goed":
			var h := await _begin(2)
			Oor.daarna = "goed"
			h.speel(1)
			await _speel(h)
			await _eind(h)
		else: continue
		waar(stond.size() >= (KEREN[nr - 1] if hoort == "goed" else 3), "hoofdstukje %d, %s: het kind is aan de beurt: %s" % [nr, hoort, stond])
		for q: Array in stond:
			if not q[3] in goed: fout("hoofdstukje %d, %s: bij %s wacht het verhaal op %s, en in de ballon staat '%s'" % [nr, hoort, q[0], q[1], q[3]])
			if hoort == "goed" and q[2] != "stip": fout("hoofdstukje %d: bij %s is het oor open, en naast de ballon staat %s" % [nr, q[0], q[2]])
