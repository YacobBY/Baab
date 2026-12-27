# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## Een tik op een bord dat licht geeft: het leest zichzelf voor (r.lees_bord). Een woord van vijf letters duurt langer dan het geduld van Stip, en dan praatte haar hint door het bord heen. Zolang het leest is
## het kind niet stil.

func test_geen_hint_door_een_lang_bord() -> void:
	var r := await _na("nabil")
	if await _wacht(func() -> bool: return r.wachten.wacht_nu and r._spreekt == "" and r._tussendoor.is_empty() and r._wacht["wat"] == "stadsbord" and "nu_is_het_later" in zinnen, "het verhaal wacht op het grote bord"):
		var was := zinnen.size()
		var begon := tijd
		var klaar := [false]
		var leest := func() -> void:
			await r.lees_bord("manaara")
			klaar[0] = true
		leest.call()
		await _wacht(func() -> bool: return klaar[0], "het bord is uitgelezen")
		waar(tijd - begon > 10.0, "het duurt langer dan haar geduld: %.1f" % (tijd - begon))
		gelijk(zinnen.slice(was), [], "en Stip praat er niet doorheen")
	await _eind()
