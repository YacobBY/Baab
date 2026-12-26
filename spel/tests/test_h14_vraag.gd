# SPDX-License-Identifier: GPL-3.0-or-later
extends H14zwerf
## Mag het kind in hoofdstukje 14 iets zeggen, dan staat in de ballon wat er van hem gevraagd wordt, met en zonder microfoon; en is het oor open, dan staat Stip ernaast.

const VRAGEN := {"ism": ["roep_ze_wakker", "nu_jij"], "man": ["nu_jij"], "diek": ["haan_maak_mij_wakker"], "vogeltje": ["nu_jij"], "nabil": ["roep_ze_wakker"], "konijn": ["nu_jij", "nu_met_je_eigen_naam"], "leeuw": ["nu_vraag_jij_het"]}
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
	if oor != "geen" and r.paneel.hoofd.wie != "stip" and r._wacht["wat"] != "antwoord": fout("bij %s is het oor open, en naast de ballon staat %s" % [r._stap, r.paneel.hoofd.wie])

func _kijk_na(r: Regie) -> void:
	super(r)
	if r._wacht["soort"] == "zelf": _kijk()

func test_wat_er_gevraagd_wordt() -> void:
	for q: Array in [["goed", "boven"], ["geen", "onder"], ["goed", "onder"]]:
		oor = q[0]
		kiest = q[1]
		await _volgt_de_hints(14)
		for stap: String in stond:
			if stap == "jij": gelijk(stond[stap], ["man anta?" if kiest == "boven" else "man anti?"], "de vraag van de leeuw")
			elif stap == "leeuw" and kiest == "onder": gelijk(stond[stap], [Zinnen.tekst("nu_jij")], "na het huppen van het streepje")
			else:
				var hoort: Array = VRAGEN.get(stap, []).map(func(id: String) -> String: return Zinnen.tekst(id))
				if oor == "goed": gelijk(stond[stap], hoort, "bij %s" % stap)
				else: waar(stond[stap].all(func(t: String) -> bool: return t in hoort), "zonder microfoon, bij %s: %s" % [stap, stond[stap]])      # dan duurt het te kort om elk beeld te zien
		waar(stond.size() >= (8 if oor == "goed" else 5), "%s: het kind is genoeg aan de beurt: %s" % [oor, stond.keys()])
