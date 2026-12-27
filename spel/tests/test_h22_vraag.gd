# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Mag het kind in hoofdstukje 22 iets zeggen, dan staat in de ballon wat er van hem gevraagd wordt, met en zonder microfoon; en is het oor open, dan staat Stip ernaast.

const VRAGEN := {"letters": ["de_berg_roept_mee"], "chaa": ["roep_zijn_naam"], "bel": ["roep_zijn_naam"], "djisr": ["nu_jij"], "hoop": ["rana_het_staat_er"], "djaras": ["nu_jij"]}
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

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._wacht["soort"] == "zelf": _kijk()

func test_wat_er_gevraagd_wordt() -> void:
	for hoort: String in ["goed", "geen"]:
		oor = hoort
		await _volgt_de_hints(22)
		for stap: String in stond: gelijk(stond[stap], VRAGEN.get(stap, []).map(func(id: String) -> String: return Zinnen.tekst(id)), "%s: bij %s" % [hoort, stap])
		waar(stond.size() >= 3, "%s: het kind is genoeg aan de beurt: %s" % [hoort, stond.keys()])
