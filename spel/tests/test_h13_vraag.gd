# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Mag het kind in hoofdstukje 13 roepen of lezen, dan staat in de ballon wat er van hem gevraagd wordt, met en zonder microfoon; zie test_vraag_in_de_ballon.gd voor verhaal 1.

const VRAGEN := {"boten": ["twee_letters_van_zijn_bord"], "masker": ["roep_zijn_naam", "miem_is_thuis"], "jawm": ["nu_jij"], "nee": ["zeg_maar_nee"], "lichtjes": ["nu_jij"], "pan": ["roep_zijn_naam", "sien_is_thuis"], "samak": ["nu_jij"]}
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

func test_wat_er_gevraagd_wordt() -> void:
	oor = "goed"
	await _volgt_de_hints(13)
	gelijk(stond.keys(), VRAGEN.keys(), "hier is het kind aan de beurt")
	for stap: String in stond: gelijk(stond[stap], VRAGEN.get(stap, []).map(func(z: String) -> String: return Zinnen.tekst(z)), "bij %s" % stap)
