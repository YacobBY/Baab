# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## Het bord op de balie van de leeuw (man anta). Noen wordt er al wakker in stap 2, en het rondje leert het kind pas in stap 4.

## Tot het kind zelf een rondje schreef staan er op dat bord geen rondjes. Daarna wel, en meteen: niet pas als je terugkomt.
func test_het_rondje_komt_pas_als_je_het_kent() -> void:
	var r := await _na("licht")
	gelijk(r._opschriften["balie"].standen, ["dof", "kaal", "dof", "kaal", "dof"] as Array[String], "Noen is wakker, en zonder zijn rondje")
	await _eind()
	r = await _na("toeter")
	var schrijft := func() -> bool:
		if r.vlak != null and is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
		return r.is_af("rondje")
	await _wacht(schrijft, "het kind schrijft een rondje")
	await beelden(2)
	gelijk(r._opschriften["balie"].standen, ["dof", "goud", "dof", "goud", "dof"] as Array[String], "nu hebben ze het allebei")
	await _eind()
