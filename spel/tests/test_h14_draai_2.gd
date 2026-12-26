# SPDX-License-Identifier: GPL-3.0-or-later
extends H14proef
## De tablet draait midden in hoofdstukje 14, het vervolg: met het boek open, en terwijl het kind op zijn eigen bord schrijft.

func test_met_het_boek_open() -> void:
	_met_microfoon("goed")
	var r := await _na("opgeschreven", RECHTOP)
	if await _wacht(func() -> bool: return r._wacht["wat"] == "tas:briefje" and r.boek().is_open(), "het boek ligt open"):
		await _draai("het briefje gloeit")
		waar(r.boek().is_open(), "het boek is er nog")
		await _tikt("tas:briefje")
	waar(await _tot("klaar"), "en het gaat verder")
	await _eind()

func test_terwijl_het_op_zijn_eigen_bord_schrijft() -> void:
	_met_microfoon("goed")
	var r := await _na("jij", RECHTOP)
	if await _tikt("koektrommel") and await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and r.vlak != null and r.vlak.bord != null, "zijn eigen bord"):
		await _draai("het kind op zijn eigen bord schrijft")
	waar(await _tot("konijn"), "en het gaat verder")
	await _eind()
