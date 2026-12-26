# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Mag het kind in hoofdstukje 12 roepen of lezen, dan staat in de ballon wat er van hem gevraagd wordt, met en zonder microfoon; zie test_vraag_in_de_ballon.gd voor verhaal 1.

const VRAGEN := {"boek": "nu_jij", "licht": "roep_je_letters_wakker", "laars": "roep_zijn_naam", "trommel": "nu_jij", "bord": "nu_jij"}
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
	oor = "goed"
	await _volgt_de_hints(12)
	gelijk(stond.keys(), VRAGEN.keys(), "hier is het kind aan de beurt")
	for stap: String in stond: gelijk(stond[stap], [Zinnen.tekst(VRAGEN.get(stap, ""))], "bij %s" % stap)

## Zonder microfoon gaat het lezen in de rust-stand te vlug om te zien; bij de letters staat de vraag er.
func test_zonder_microfoon() -> void:
	oor = "geen"
	await _volgt_de_hints(12)
	for stap: String in ["licht", "laars"]: gelijk(stond.get(stap, []), [Zinnen.tekst(VRAGEN[stap])], "bij %s" % stap)
